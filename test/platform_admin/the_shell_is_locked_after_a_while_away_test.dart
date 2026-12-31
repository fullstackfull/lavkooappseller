import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_token_store.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_screen_guard.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_home_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_shell_screen.dart';

import 'support/management_shell.dart';

/// The shell asks who is there after a while out of sight, and nothing of it is photographed on Android (SEL-22).
void main() {
  const FlutterSecureStorage storage = FlutterSecureStorage();
  final Finder unlock = find.widgetWithText(LavkooBusyButtonWidget, 'Unlock');

  /// The seller's app, with the shell opened over it.
  Future<ManagementShell> open(WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn();
    await shell.pump(tester,
        home: Builder(
            builder: (BuildContext context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const PlatformAdminShellScreen())),
                child: const Text('The shop of the seller'))));
    await ManagementShell.press(tester, find.text('The shop of the seller'));
    return shell;
  }

  Future<void> goAway(WidgetTester tester, Duration away) async {
    for (final AppLifecycleState state in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    ManagementShell.clock = ManagementShell.clock.add(away);
    for (final AppLifecycleState state in <AppLifecycleState>[
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await ManagementShell.settle(tester);
  }

  Future<void> prove(WidgetTester tester) async {
    await ManagementShell.press(tester, unlock);
    await tester.enterText(
        find.descendant(
            of: find.byType(Dialog), matching: find.byType(TextField)),
        '123456');
    await tester.pump();
    await ManagementShell.press(
        tester,
        find
            .descendant(
                of: find.byType(Dialog),
                matching: find.byWidgetPredicate(
                    (Widget widget) => widget is ButtonStyleButton))
            .last);
  }

  testWidgets('a short look at another app asks for nothing',
      (WidgetTester tester) async {
    await open(tester);
    await goAway(tester, const Duration(minutes: 4, seconds: 59));

    expect(find.byType(PlatformAdminHomeScreen), findsOneWidget);
    expect(unlock, findsNothing);
    expect(
        await storage.read(key: SecurePlatformAdminLeftAt.leftAtKey), isNull);
  });

  testWidgets(
      'after five minutes the pages and an open sheet are covered, and are there again once it is proved',
      (WidgetTester tester) async {
    final ManagementShell shell = await open(tester);
    await ManagementShell.press(
        tester, find.byIcon(Icons.receipt_long_outlined));
    await ManagementShell.press(
        tester, ManagementShell.button('Finish or appoint'));
    expect(find.text('Cancel the order').hitTestable(), findsOneWidget);

    await goAway(tester, const Duration(minutes: 5));

    expect(unlock.hitTestable(), findsOneWidget);
    expect(find.text('Cancel the order').hitTestable(), findsNothing);
    expect(find.text('Cancel the order'), findsNothing,
        reason: 'a page that is covered whole is not drawn');

    await prove(tester);

    expect(shell.sent('POST /auth/step-up'), hasLength(1));
    expect(unlock, findsNothing);
    expect(find.text('Cancel the order').hitTestable(), findsOneWidget);
  });

  testWidgets('a clock that was set back does not open it',
      (WidgetTester tester) async {
    await open(tester);
    await goAway(tester, const Duration(minutes: -1));

    expect(unlock, findsOneWidget);
  });

  testWidgets('a code the server does not take leaves it locked',
      (WidgetTester tester) async {
    final ManagementShell shell = await open(tester);
    shell.answer('POST /auth/step-up', <ServerAnswer>[ManagementShell.offline]);
    await goAway(tester, const Duration(minutes: 6));
    await prove(tester);

    expect(find.byType(Dialog), findsOneWidget);
    expect(unlock, findsOneWidget);
  });

  testWidgets(
      'leaving it goes back to the shop, and it is still locked when it is opened again',
      (WidgetTester tester) async {
    await open(tester);
    await goAway(tester, const Duration(minutes: 6));
    await tester.binding.handlePopRoute();
    await ManagementShell.settle(tester);

    expect(find.text('The shop of the seller').hitTestable(), findsOneWidget);

    await ManagementShell.press(tester, find.text('The shop of the seller'));

    expect(unlock, findsOneWidget);
    expect(find.byType(PlatformAdminHomeScreen), findsNothing);
  });

  testWidgets(
      'a shell the phone closed meanwhile opens locked, and one that was left a minute ago does not',
      (WidgetTester tester) async {
    for (final (int minutes, Matcher locked) in <(int, Matcher)>[
      (1, findsNothing),
      (30, findsOneWidget)
    ]) {
      final ManagementShell shell = await ManagementShell.signIn();
      await storage.write(
          key: SecurePlatformAdminLeftAt.leftAtKey,
          value: ManagementShell.clock
              .subtract(Duration(minutes: minutes))
              .toIso8601String());
      await shell.pump(tester,
          home: PlatformAdminShellScreen(key: ValueKey<int>(minutes)));

      expect(unlock, locked, reason: '$minutes minutes away');
      expect(find.byType(PlatformAdminHomeScreen),
          minutes == 1 ? findsOneWidget : findsNothing);
    }

    await prove(tester);

    expect(find.byType(PlatformAdminHomeScreen), findsOneWidget);
    expect(
        await storage.read(key: SecurePlatformAdminLeftAt.leftAtKey), isNull);
  });

  testWidgets(
      'who cannot prove it signs out, and is asked for nothing behind the lock',
      (WidgetTester tester) async {
    final ManagementShell shell = await open(tester);
    await goAway(tester, const Duration(minutes: 6));
    await ManagementShell.press(tester, ManagementShell.button('Sign out'));

    expect(shell.controller.stage, PlatformAdminStage.signedOut);
    expect(find.text('The shop of the seller').hitTestable(), findsOneWidget);
    expect(find.byType(LavkooGateWidget), findsNothing);
  });

  testWidgets(
      'the window is closed to screenshots on Android while the shell is open, and nowhere else',
      (WidgetTester tester) async {
    final List<Object?> said = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        PlatformAdminScreenGuard.channel, (MethodCall call) async {
      said.add(call.arguments);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformAdminScreenGuard.channel, null));

    for (final (TargetPlatform phone, List<Object?> expected)
        in <(TargetPlatform, List<Object?>)>[
      (TargetPlatform.android, <Object?>[true, false]),
      (TargetPlatform.iOS, <Object?>[]),
    ]) {
      said.clear();
      debugDefaultTargetPlatformOverride = phone;
      await open(tester);
      await tester.binding.handlePopRoute();
      await ManagementShell.settle(tester);
      debugDefaultTargetPlatformOverride = null;

      expect(said, expected, reason: '$phone');
    }
  });
}
