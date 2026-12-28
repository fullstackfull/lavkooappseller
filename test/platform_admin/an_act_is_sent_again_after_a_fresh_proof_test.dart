import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

void main() {
  late FakePlatformAdminService service;
  late PlatformAdminController controller;
  late List<PlatformAdminFailure?> answers;
  PlatformAdminFailure? left;
  int sent = 0;

  setUp(() async {
    service = FakePlatformAdminService();
    controller =
        PlatformAdminController(platformAdminServiceInterface: service);
    final PlatformAdminProfile owner =
        PlatformAdminProfile.fromJson(fixtureData('me_with_capabilities'));
    service.onRestore =
        () async => PlatformAdminResult<PlatformAdminProfile?>.success(owner);
    service.onProfile =
        () async => PlatformAdminResult<PlatformAdminProfile>.success(owner);
    service.onStepUp = (PlatformAdminMfaMethod method, String code) async =>
        PlatformAdminResult<PlatformStepUp>.success(
            PlatformStepUp.fromJson(fixtureData('step_up_not_required')));
    await controller.restoreSession();
    sent = 0;
    left = null;
  });

  Future<void> act(WidgetTester tester) async {
    PlatformAdminHarness.useScreen(tester, PlatformAdminHarness.phone);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      controller: controller,
      locale: PlatformAdminHarness.english,
      home: Scaffold(
        body: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () async => left = await withAFreshProof(
                context, controller, () async => answers[sent++]),
            child: const Text('send'),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('send'));
    await tester.pumpAndSettle();
  }

  final PlatformAdminFailure wantsProof = PlatformAdminFailure.fromResponse(
      statusCode: 403, body: fixture('error_step_up_required'));
  const PlatformAdminFailure refused = PlatformAdminFailure.network();

  testWidgets(
      'the operator is asked for the code and the act is sent once more',
      (WidgetTester tester) async {
    answers = <PlatformAdminFailure?>[wantsProof, null];
    await act(tester);
    expect(find.byType(PlatformAdminStepUpDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(find.byType(PlatformAdminStepUpDialog), findsNothing);
    expect(sent, 2);
    expect(left, isNull);
  });

  testWidgets(
      'the act is sent once more although its own button is drawn anew by the refusal',
      (WidgetTester tester) async {
    answers = <PlatformAdminFailure?>[wantsProof, null];
    PlatformAdminHarness.useScreen(tester, PlatformAdminHarness.phone);
    final ValueNotifier<int> refusals = ValueNotifier<int>(0);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      controller: controller,
      locale: PlatformAdminHarness.english,
      home: Scaffold(
        body: ValueListenableBuilder<int>(
          valueListenable: refusals,
          builder: (_, int told, __) => Builder(
            key: ValueKey<int>(told),
            builder: (BuildContext context) => TextButton(
              onPressed: () async =>
                  left = await withAFreshProof(context, controller, () async {
                refusals.value++;
                return answers[sent++];
              }),
              child: const Text('send'),
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('send'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(sent, 2);
    expect(left, isNull);
  });

  testWidgets('a dialog closed without a code sends nothing more',
      (WidgetTester tester) async {
    answers = <PlatformAdminFailure?>[wantsProof, null];
    await act(tester);
    await tester.tap(find
        .descendant(
            of: find.byType(PlatformAdminStepUpDialog),
            matching: find.byType(TextButton))
        .last);
    await tester.pumpAndSettle();
    expect(sent, 1);
    expect(left?.kind, PlatformAdminFailureKind.stepUpRequired);
  });

  testWidgets('another refusal asks for no code', (WidgetTester tester) async {
    answers = <PlatformAdminFailure?>[refused];
    await act(tester);
    expect(find.byType(PlatformAdminStepUpDialog), findsNothing);
    expect(sent, 1);
    expect(left?.kind, refused.kind);
  });

  test('every page that acts on the session itself can ask for the proof', () {
    final RegExp acts = RegExp(
        r'(?:widget\s*\.\s*)?controller\s*\.\s*(assignSupportIssue|writeMarketNote|changeMarketSetting|acknowledgeAlert|askForAStockReview|decideSellerTask)\(');
    int found = 0;
    for (final File file in <String>['screens', 'widgets'].expand(
        (String folder) => Directory('lib/features/platform_admin/$folder')
            .listSync()
            .whereType<File>())) {
      final String source = file.readAsStringSync();
      for (final RegExpMatch act in acts.allMatches(source)) {
        found++;
        expect(source.substring(0, act.start).trimRight(), endsWith('() =>'),
            reason: file.path);
      }
    }
    expect(found, 6);
  });
}
