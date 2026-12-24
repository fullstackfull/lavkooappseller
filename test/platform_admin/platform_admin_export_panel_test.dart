import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_orders_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_export_panel.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// One market's orders taken off the platform, and the proof the server asks for
/// before it will hand them over.
///
/// Two things are pinned here above all. **The file is never held**: it reaches
/// the hand-off and nothing else, and the panel says only how many rows were in
/// it. And **a code that is refused does not end the session**: the admin stays
/// signed in, is told the code was wrong rather than that their session ended,
/// and may type the next one the authenticator shows.
///
/// The panel is handed a [PlatformExportHandOff] here, which is what a test does
/// in place of the share sheet, as a widget test is handed a build platform in
/// place of a phone. It is also wrapped in a [ListenableBuilder], which is what
/// the orders screen's own `Consumer` does where it ships; the last group pins
/// that it ships there at all.
void main() {
  late FakePlatformAdminService service;
  late PlatformAdminController controller;

  /// Every file handed on, in order, and nothing else about them.
  late List<PlatformExportFile> handedOn;

  setUp(() {
    service = FakePlatformAdminService();
    controller =
        PlatformAdminController(platformAdminServiceInterface: service);
    handedOn = <PlatformExportFile>[];
  });

  PlatformAdminProfile grantedWith(List<String> capabilities) =>
      PlatformAdminProfile.fromJson(<String, dynamic>{
        ...fixtureData('me_with_capabilities'),
        'capabilities': capabilities,
      });

  Future<void> signIn(
      {List<String> capabilities = const <String>[
        'overview',
        'markets',
        'orders',
        'export'
      ]}) async {
    service.onRestore = () async =>
        PlatformAdminResult<PlatformAdminProfile?>.success(
            grantedWith(capabilities));
    await controller.restoreSession();
  }

  Future<void> pumpPanel(
    WidgetTester tester, {
    String? market = 'SA',
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
  }) async {
    if (market != null) controller.selectMarket(market);
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, PlatformAdminHarness.tallPhone);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: Scaffold(
        body: ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, _) => PlatformAdminExportPanel(
            controller: controller,
            handOff: (PlatformExportFile file) async => handedOn.add(file),
          ),
        ),
      ),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder exportButton() =>
      find.widgetWithIcon(TextButton, Icons.file_download_outlined);

  Future<void> tapExport(WidgetTester tester) async {
    await tester.tap(exportButton());
    await tester.pumpAndSettle();
  }

  Future<void> typeTheCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
    await tester.pumpAndSettle();
  }

  group('the file one market of orders leaves on', () {
    testWidgets('is offered to a grant that holds the export, and to no other',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester);

      expect(find.text('Export orders'), findsOneWidget);
      expect(exportButton(), findsOneWidget);
      expect(
          find.text(
              'The file names the person who asked for it. No customer details are in it.'),
          findsOneWidget);
    });

    testWidgets(
        'is not offered at all to a grant that holds the orders and not the export',
        (WidgetTester tester) async {
      await signIn(capabilities: <String>['overview', 'markets', 'orders']);
      await pumpPanel(tester);

      expect(find.text('Export orders'), findsNothing);
      expect(exportButton(), findsNothing);
    });

    testWidgets(
        'is not offered while every market is in view: a file holds one named market',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester, market: 'all');

      expect(find.text('Export orders'), findsNothing);
    });

    testWidgets(
        'asks for the market in view and the window in view, and hands the file on whole',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);

      expect(service.calls, <String>['exportOrders SA d30']);
      expect(handedOn, hasLength(1));
      expect(handedOn.single.text, rawFixture('export_orders_sa'));
      expect(handedOn.single.name, fixtureFileName('export_orders_sa'));
    });

    testWidgets('says how many rows were in it, and holds the file nowhere',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);

      expect(find.text('Orders in the file: 3'), findsOneWidget);

      // Nothing of the file is on the screen a moment later: what it said was a
      // figure, and the rows themselves went to the hand-off and nowhere else.
      expect(find.textContaining('lavkoo-orders-sa'), findsNothing);
      expect(find.textContaining('order_code'), findsNothing);
    });

    testWidgets(
        'says plainly when a market sold nothing in the window, which is not a failure',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester, market: 'KW');
      await tapExport(tester);

      expect(find.text('No orders in this window, so the file holds no rows.'),
          findsOneWidget);
      expect(handedOn, hasLength(1));
      expect(handedOn.single.rowCount, 0);
    });

    testWidgets(
        'draws a refusal where the button was asked, and hands nothing on',
        (WidgetTester tester) async {
      service.onExportOrders = (String market, int windowDays) async =>
          PlatformAdminResult<PlatformExportFile>.failure(
              PlatformAdminFailure.fromResponse(
                  statusCode: fixtureStatus('error_order_market_not_recorded'),
                  body: fixture('error_order_market_not_recorded')));
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);

      expect(find.text('Orders here do not record a market'), findsOneWidget);
      expect(handedOn, isEmpty);
    });

    testWidgets('is asked once while it is being answered, and says so',
        (WidgetTester tester) async {
      final Completer<PlatformAdminResult<PlatformExportFile>> answer =
          Completer<PlatformAdminResult<PlatformExportFile>>();
      service.onExportOrders = (String market, int windowDays) => answer.future;
      await signIn();
      await pumpPanel(tester);

      await tester.tap(exportButton());
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(exportButton(), findsNothing);

      answer.complete(PlatformAdminResult<PlatformExportFile>.success(
          FakePlatformAdminService.exportOf('SA')));
      await tester.pumpAndSettle();

      expect(service.count('exportOrders'), 1);
      expect(handedOn, hasLength(1));
    });

    testWidgets('reads in Arabic as itself, with its own words',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester, locale: PlatformAdminHarness.arabic);

      expect(find.text('تصدير الطلبات'), findsOneWidget);
      expect(exportButton(), findsOneWidget);
      expect(find.text('Export orders'), findsNothing);
    });
  });

  group('proving it is you again, for the file', () {
    setUp(() {
      service.onExportOrders = (String market, int windowDays) async =>
          PlatformAdminResult<PlatformExportFile>.failure(
              PlatformAdminFailure.fromResponse(
                  statusCode: fixtureStatus('error_step_up_required'),
                  body: fixture('error_step_up_required')));
    });

    /// The server refuses the file for want of a recent proof, and then answers
    /// it once the proof is made. The one refusal of this shell that the screen
    /// it happened on can clear.
    void answerTheFileAfterTheProof() {
      service.onStepUp = (PlatformAdminMfaMethod method, String code) async {
        service.onExportOrders = (String market, int windowDays) async =>
            PlatformAdminResult<PlatformExportFile>.success(
                FakePlatformAdminService.exportOf(market));
        return PlatformAdminResult<PlatformStepUp>.success(
            PlatformStepUp.fromJson(fixtureData('step_up_fresh')));
      };
    }

    /// The server refuses the code: a wrong, replayed or malformed code is the
    /// uniform 401, the same one a token that has run out answers.
    void refuseTheCode() {
      service.onStepUp = (PlatformAdminMfaMethod method, String code) async =>
          const PlatformAdminResult<PlatformStepUp>.failure(
              PlatformAdminFailure.unauthenticated());
    }

    testWidgets(
        'a file refused for want of a recent proof asks for a code, and hands nothing on yet',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);

      expect(find.byType(PlatformAdminStepUpDialog), findsOneWidget);
      expect(find.text('Confirm it is you'), findsWidgets);
      expect(handedOn, isEmpty);
    });

    testWidgets(
        'the code proves it, the file is asked for again, and that one is handed on',
        (WidgetTester tester) async {
      answerTheFileAfterTheProof();
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);
      await typeTheCode(tester, '123456');

      expect(find.byType(PlatformAdminStepUpDialog), findsNothing);
      expect(service.calls, <String>[
        'exportOrders SA d30',
        'stepUp totp 6',
        'exportOrders SA d30'
      ]);
      expect(handedOn, hasLength(1));
    });

    testWidgets('the code itself is never in anything this app records',
        (WidgetTester tester) async {
      answerTheFileAfterTheProof();
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);
      await typeTheCode(tester, '123456');

      expect(service.calls.where((String call) => call.contains('123456')),
          isEmpty);
    });

    testWidgets(
        'a wrong code says it was wrong and NOT that the session ended, and the session is still signed in',
        (WidgetTester tester) async {
      refuseTheCode();
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);
      await typeTheCode(tester, '123456');

      expect(find.byType(PlatformAdminStepUpDialog), findsOneWidget);
      expect(find.text('That code did not work. Check it and try again.'),
          findsOneWidget);
      expect(find.text('Your session ended. Sign in again.'), findsNothing);
      expect(controller.stage, PlatformAdminStage.signedIn);
      expect(handedOn, isEmpty);
    });

    testWidgets('a wrong code is not left in the field to be sent again',
        (WidgetTester tester) async {
      refuseTheCode();
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);
      await typeTheCode(tester, '123456');

      expect(tester.widget<TextField>(find.byType(TextField)).controller?.text,
          '');
    });

    testWidgets('a code that cannot be right is not sent at all',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);
      await typeTheCode(tester, '123');

      expect(service.count('stepUp'), 0);
      expect(find.text('Enter the 6-digit code'), findsOneWidget);
      expect(find.byType(PlatformAdminStepUpDialog), findsOneWidget);
    });

    testWidgets('a recovery code is offered too, and is sent as one',
        (WidgetTester tester) async {
      answerTheFileAfterTheProof();
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);

      await tester
          .tap(find.widgetWithText(TextButton, 'Use a recovery code instead'));
      await tester.pumpAndSettle();
      await typeTheCode(tester, 'abcde-fghij');

      expect(service.calls, contains('stepUp recoveryCode 11'));
      expect(handedOn, hasLength(1));
    });

    testWidgets('leaving the dialog asks for no file and hands nothing on',
        (WidgetTester tester) async {
      await signIn();
      await pumpPanel(tester);
      await tapExport(tester);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(PlatformAdminStepUpDialog), findsNothing);
      expect(service.count('stepUp'), 0);
      expect(service.count('exportOrders'), 1);
      expect(handedOn, isEmpty);
    });
  });

  group('where it ships', () {
    /// The panel as the app builds it, with no hand-off of a test's: this is the
    /// one place the orders screen is pumped here, and nothing in it is tapped.
    Future<void> pumpOrders(WidgetTester tester) async {
      controller.selectMarket('SA');
      await controller.loadOrders();
      PlatformAdminHarness.useScreen(tester, PlatformAdminHarness.tallPhone);
      await tester.pumpWidget(await PlatformAdminHarness.app(
        tester,
        home: const Scaffold(body: PlatformAdminOrdersScreen()),
        controller: controller,
      ));
      await tester.pump();
    }

    testWidgets('is under the orders of the market it exports',
        (WidgetTester tester) async {
      await signIn();
      await pumpOrders(tester);

      expect(find.byType(PlatformAdminExportPanel), findsOneWidget);
      expect(find.text('Export orders'), findsOneWidget);
    });

    testWidgets(
        'and draws nothing there for a grant that does not hold the export',
        (WidgetTester tester) async {
      await signIn(capabilities: <String>['overview', 'markets', 'orders']);
      await pumpOrders(tester);

      expect(find.byType(PlatformAdminExportPanel), findsOneWidget);
      expect(find.text('Export orders'), findsNothing);
    });
  });
}
