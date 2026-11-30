import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// K-15.6: the analyzer's recorded state, and the guard that keeps it from climbing.
///
/// `flutter analyze --no-fatal-infos` -- the step inside `analyze-and-test` -- fails on a warning and on an
/// error and says nothing at all about an INFO. So the number of infos could climb one finding at a time
/// with every run still green, which is how "this branch stays at the main baseline, 39 infos" stayed an
/// unverifiable sentence in a pull-request body for a fortnight.
///
/// The number is now recorded in `tool/analyze_baseline.txt` and read by the `analyze-whole-project` job,
/// which fails when the analyzer finds more. This file guards the guard: a baseline that is deleted, emptied
/// or turned into a sentence, and a job that stops reading it, are the three ways the mechanism could go
/// away without a run going red.
void main() {
  group('the recorded analyzer state', () {
    test('is a single positive whole number', () {
      final File baseline = File('tool/analyze_baseline.txt');

      expect(baseline.existsSync(), isTrue,
          reason:
              'tool/analyze_baseline.txt is the recorded state; it is gone');

      final String text = baseline.readAsStringSync().trim();

      expect(RegExp(r'^\d+$').hasMatch(text), isTrue,
          reason: 'the baseline must be a number alone, not "$text"');
      expect(int.parse(text), greaterThan(0),
          reason: 'a baseline of zero would be a claim nobody has measured');
    });

    test(
        'is read by a job of the workflow, which fails when the analyzer finds more',
        () {
      final String workflow =
          File('.github/workflows/ci.yml').readAsStringSync();

      expect(workflow, contains('analyze-whole-project:'),
          reason: 'the job that reads the baseline is gone');
      expect(workflow, contains('tool/analyze_baseline.txt'),
          reason:
              'no job reads the recorded state, so nothing would notice a finding being added');
      expect(workflow, contains(r'if [ "$found" -gt "$recorded" ]'),
          reason:
              'the job must compare what the analyzer found against what is recorded');
      expect(workflow, contains(r'if [ "$errors" -gt 0 ]'),
          reason: 'an analyzer error must fail the job whatever the count');
    });

    /// The job analyzes the WHOLE project. `flutter analyze <path>` would answer about one folder and the
    /// number recorded here is of all of it, so a path added to that command would quietly lower the bar.
    test('is measured over the whole project', () {
      final String workflow =
          File('.github/workflows/ci.yml').readAsStringSync();
      final RegExpMatch? command = RegExp(
              r'flutter analyze --no-fatal-infos --no-fatal-warnings > analyze\.txt')
          .firstMatch(workflow);

      expect(command, isNotNull,
          reason: 'the job must analyze with no path after the command');
    });
  });
}
