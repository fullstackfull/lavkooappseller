import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;

/// A seller holding the app: they read what it says, in its own language, and touch it. Time is real, so everything is waited for.
class ASeller {
  ASeller(this.tester);

  final WidgetTester tester;

  /// The app's own words for [key], in the language it is in.
  String words(String key) =>
      getTranslated(key, app.navigatorKey.currentContext!)!;

  Future<void> wait([int milliseconds = 300]) async {
    for (int past = 0; past < milliseconds; past += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      _letAMessageOverAnOpeningPagePass();
    }
  }

  /// The app says that a sign-in succeeded and opens the home page in the same moment. Two nested pages then carry one message for an instant,
  /// which a debug build reports and a released one does not look at. Everything else that is thrown fails the walk.
  void _letAMessageOverAnOpeningPagePass() {
    final Object? thrown = tester.takeException();
    if (thrown != null && !'$thrown'.contains('<SnackBar Hero tag')) {
      throw thrown;
    }
  }

  /// Waits until [wanted] is on screen, and [atLeast] so many of it. Says what was there instead when it never comes.
  Future<Finder> see(Finder wanted, {int atLeast = 1, int seconds = 40}) async {
    final Stopwatch watch = Stopwatch()..start();
    while (wanted.evaluate().length < atLeast) {
      if (watch.elapsed.inSeconds >= seconds) {
        fail(
            'Not on screen after $seconds seconds, $atLeast wanted: $wanted\nWhat is: ${whatIsWritten.join(' | ')}');
      }
      await wait(100);
    }
    return wanted;
  }

  /// Waits until the app has nothing more to say at the foot of the screen. A page opened over such a message is refused by a debug build.
  Future<void> hearItOut({int seconds = 40}) async {
    final Stopwatch watch = Stopwatch()..start();
    while (find.byType(SnackBar).evaluate().isNotEmpty) {
      if (watch.elapsed.inSeconds >= seconds) {
        fail('Still said after $seconds seconds: ${whatIsWritten.join(' | ')}');
      }
      await wait(100);
    }
  }

  Future<void> tap(Finder wanted) async {
    await see(wanted);
    await hearItOut();
    await wait();
    final Finder one = wanted.last;
    await tester.ensureVisible(one);
    await wait();
    await _seeItAtRest(one);
    await tester.tap(one, warnIfMissed: false);
    await wait();
  }

  /// The keyboard of a slow phone moves the page for longer than a fixed wait, and a finger then lands where the button stood before.
  Future<void> _seeItAtRest(Finder wanted) async {
    Offset before = tester.getCenter(wanted);
    int still = 0;
    for (int looks = 0; still < 5 && looks < 100; looks++) {
      await wait(100);
      final Offset now = tester.getCenter(wanted);
      still = now == before && wanted.hitTestable().evaluate().isNotEmpty
          ? still + 1
          : 0;
      before = now;
    }
  }

  /// Writes [text] into the field that stands [at] this place among [fields]. A page that is drawn anew has no field for a moment, so the
  /// place itself is waited for.
  Future<void> write(Finder fields, String text,
      {int at = 0, int seconds = 40}) async {
    await see(fields, atLeast: at + 1, seconds: seconds);
    final Finder field = fields.at(at);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await wait();
  }

  Iterable<String> get whatIsWritten => find
      .byType(Text)
      .evaluate()
      .map((Element text) => text.widget as Text)
      .map((Text text) => text.data ?? text.textSpan?.toPlainText())
      .whereType<String>();
}
