import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_alerts_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_device_panel.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// Which phones of this session the alerts are pushed to, and the two writes
/// that add and remove one.
///
/// This panel is the first part of the Super Admin shell that is not a read, so
/// most of what is pinned here is about what it does NOT do. **It never names a
/// topic to subscribe to**: the topics drawn beside a phone are the ones the
/// server sent back, and a phone cannot ask for a market its grant does not
/// allow, because it cannot ask at all. **It never shows a push token**, which
/// the API does not answer and the panel never holds. And a build the API would
/// refuse is not offered the button at all, rather than sent to a 422 it could
/// have predicted.
///
/// The panel sits on the alerts screen, and is pumped here as it ships: the part
/// of the API a device belongs to is `alerts`, so a grant with `alerts` and no
/// `sessions` must still reach it.
void main() {
  late FakePlatformAdminService service;
  late PlatformAdminController controller;

  /// A phone of the build given, with a token to register it by. Both are what
  /// the shell hands in from outside the feature: nothing under
  /// `features/platform_admin` may name the push service.
  void buildFor(TargetPlatform platform,
      {String? pushToken = 'a-push-token-from-the-shell'}) {
    service = FakePlatformAdminService();
    controller = PlatformAdminController(
      platformAdminServiceInterface: service,
      buildPlatform: platform,
      readPushToken: () async => pushToken,
    );
  }

  setUp(() => buildFor(TargetPlatform.android));

  Future<void> signIn() async {
    service.onRestore = () async =>
        PlatformAdminResult<PlatformAdminProfile?>.success(ownerProfile());
    await controller.restoreSession();
  }

  /// The alerts screen, with the alerts and the phones already answered.
  Future<void> pumpPanel(
    WidgetTester tester, {
    String? world = 'one',
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (world != null) {
      service.onDevices = () async =>
          PlatformAdminResult<PlatformDeviceList>.success(
              FakePlatformAdminService.devicesOf(world));
    }
    await controller.loadAlerts();
    if (loaded) await controller.loadDevices();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: Scaffold(body: PlatformAdminAlertsScreen(onOpen: (_) {})),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  /// By its icon and not its words: one of these tests reads the panel in
  /// Arabic, where every word of it is a different word.
  Finder registerButton() =>
      find.widgetWithIcon(TextButton, Icons.notifications_active_outlined);

  Finder forgetButtons() =>
      find.widgetWithIcon(IconButton, Icons.notifications_off_outlined);

  setUp(signIn);

  group('the phones of this session', () {
    testWidgets('are not a box above the alerts until the first answer',
        (WidgetTester tester) async {
      await pumpPanel(tester, loaded: false);

      // The alerts are what the screen is for. An empty panel over them while a
      // second call is on its way would push them down for nothing.
      expect(find.byType(PlatformDevicePanel), findsOneWidget);
      expect(find.text('Phones these alerts reach'), findsNothing);
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('are each named with what they were subscribed to and when',
        (WidgetTester tester) async {
      await pumpPanel(tester);

      expect(find.text('Phones these alerts reach'), findsOneWidget);
      expect(find.text('Android'), findsOneWidget);
      expect(
          find.text(
              'Told about: what concerns access level 1, Saudi Arabia, UAE'),
          findsOneWidget);
      expect(find.textContaining('Registered'), findsOneWidget);
      expect(
          find.text(
              'The platform chooses which markets each phone is told about.'),
          findsOneWidget);
    });

    testWidgets(
        'a platform this app has never heard of is still a phone it can stop',
        (WidgetTester tester) async {
      await pumpPanel(tester, world: 'two');

      // The server's word for the platform is drawn as it came, so a build added
      // after this app shipped is a row an owner can act on rather than a blank.
      expect(find.text('iPhone'), findsOneWidget);
      expect(find.text('Harmony'), findsOneWidget);
      expect(find.textContaining('what concerns access level 1, Saudi Arabia'),
          findsOneWidget);
      expect(forgetButtons(), findsNWidgets(2));
    });

    testWidgets('a phone with no moment of registration says nothing of when',
        (WidgetTester tester) async {
      await pumpPanel(tester, world: 'two');

      // One line for the iPhone's own moment, and none invented for the other.
      expect(find.textContaining('Registered'), findsOneWidget);
    });

    testWidgets('none of them is this one until this run registered it',
        (WidgetTester tester) async {
      await pumpPanel(tester, world: 'two');

      // The server answers no push token, so which row is this phone cannot be
      // worked out from the answer. Nothing is claimed instead of guessing.
      expect(find.text('This device'), findsNothing);
    });

    testWidgets(
        'a session with no phone says so, and offers the button all the same',
        (WidgetTester tester) async {
      await pumpPanel(tester, world: 'none');

      expect(find.text('No phone of this session is being sent these alerts.'),
          findsOneWidget);
      expect(registerButton(), findsOneWidget);
      expect(forgetButtons(), findsNothing);
    });

    testWidgets('a refusal of the list is drawn over the panel, not swallowed',
        (WidgetTester tester) async {
      service.onDevices = () async => unreachable<PlatformDeviceList>();
      await pumpPanel(tester, world: null);

      expect(find.text('Could not reach the server'), findsOneWidget);
    });
  });

  group('registering this phone', () {
    testWidgets('sends the build and the token, and reads the list again',
        (WidgetTester tester) async {
      await pumpPanel(tester, world: 'none');

      await tester.tap(registerButton());
      await tester.pumpAndSettle();

      expect(service.calls, <String>[
        'registerDevice android ${'a-push-token-from-the-shell'.length}',
        'devices',
      ]);
      expect(find.text('Alerts will now reach this phone.'), findsOneWidget);
    });

    testWidgets('marks the row the server answered as this phone',
        (WidgetTester tester) async {
      await pumpPanel(tester, world: 'none');
      service.onDevices = () async =>
          PlatformAdminResult<PlatformDeviceList>.success(
              FakePlatformAdminService.devicesOf('two'));

      await tester.tap(registerButton());
      await tester.pumpAndSettle();

      // `devices_registered` answers id 9, which is the iPhone of the list that
      // follows it: the one row of the two that this run put there.
      expect(find.text('This device'), findsOneWidget);
      expect(
          find.descendant(
              of: find.ancestor(
                  of: find.text('iPhone'), matching: find.byType(Row)),
              matching: find.text('This device')),
          findsOneWidget);
    });

    testWidgets(
        'a build the API does not push to is not offered the button at all',
        (WidgetTester tester) async {
      buildFor(TargetPlatform.macOS);
      await signIn();
      await pumpPanel(tester, world: 'none');

      // The contract takes `android` or `ios` and refuses the rest with a 422.
      // A button that can only be refused is not a button.
      expect(registerButton(), findsNothing);
      expect(controller.canRegisterThisDevice, isFalse);
    });

    testWidgets(
        'a build with no way to receive a push says so and sends nothing',
        (WidgetTester tester) async {
      buildFor(TargetPlatform.android, pushToken: null);
      await signIn();
      await pumpPanel(tester, world: 'none');

      await tester.tap(registerButton());
      await tester.pumpAndSettle();

      expect(find.text('This build has no way to receive push notifications.'),
          findsOneWidget);
      expect(service.calls, isEmpty);
      // The obstacle is drawn in the panel, where it stays. Saying it a second
      // time as a message that goes away would read as a call having failed.
      expect(find.text('Alerts will now reach this phone.'), findsNothing);
    });

    testWidgets('an empty token is no token', (WidgetTester tester) async {
      buildFor(TargetPlatform.iOS, pushToken: '   ');
      await signIn();
      await pumpPanel(tester, world: 'none');

      await tester.tap(registerButton());
      await tester.pumpAndSettle();

      expect(find.text('This build has no way to receive push notifications.'),
          findsOneWidget);
      expect(service.calls, isEmpty);
    });

    testWidgets('a refusal is said once, and the list is left as it was',
        (WidgetTester tester) async {
      service.onRegisterDevice =
          (PlatformDevicePlatform platform, String pushToken) async =>
              unreachable<PlatformDeviceRegistration>();
      await pumpPanel(tester);

      await tester.tap(registerButton());
      await tester.pumpAndSettle();

      expect(find.text('Could not reach the server'), findsWidgets);
      expect(find.text('Android'), findsOneWidget);
      expect(service.calls, <String>['registerDevice android 27']);
    });

    testWidgets(
        'shows it is working and stops a phone being forgotten while it waits',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformDeviceRegistration>> gate =
          Gate<PlatformAdminResult<PlatformDeviceRegistration>>();
      service.onRegisterDevice =
          (PlatformDevicePlatform platform, String pushToken) => gate.future;
      await pumpPanel(tester);

      await tester.tap(registerButton());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(registerButton(), findsNothing);
      expect(tester.widget<IconButton>(forgetButtons().first).onPressed, isNull,
          reason: 'one write at a time, as the sessions screen does');
      gate.open(PlatformAdminResult<PlatformDeviceRegistration>.success(
          PlatformDeviceRegistration.fromJson(
              fixtureData('devices_registered'))));
      await tester.pumpAndSettle();
      expect(registerButton(), findsOneWidget);
    });
  });

  group('forgetting a phone', () {
    testWidgets('asks first, and sends nothing when it is declined',
        (WidgetTester tester) async {
      await pumpPanel(tester);

      await tester.tap(forgetButtons().first);
      await tester.pumpAndSettle();

      expect(find.text('Stop sending alerts to this phone?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(service.calls, isEmpty);
    });

    testWidgets('sends its own id when confirmed, and reads the list again',
        (WidgetTester tester) async {
      await pumpPanel(tester);

      await tester.tap(forgetButtons().first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(service.calls, <String>['forgetDevice 4', 'devices']);
    });

    testWidgets(
        'one that was already forgotten says that, and the list is read again',
        (WidgetTester tester) async {
      service.onForgetDevice =
          (int id) async => refused<int>('error_device_not_found');
      await pumpPanel(tester);

      await tester.tap(forgetButtons().first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('That phone is no longer registered.'), findsOneWidget);
      expect(service.calls, contains('devices'));
    });

    testWidgets('one that could not be reached says so, and the row stays',
        (WidgetTester tester) async {
      service.onForgetDevice = (int id) async => unreachable<int>();
      await pumpPanel(tester);

      await tester.tap(forgetButtons().first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('Could not reach the server'), findsWidgets);
      expect(find.text('Android'), findsOneWidget);
      expect(service.calls, <String>['forgetDevice 4']);
    });

    testWidgets(
        'shows which one is going, and lets no second go while it waits',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<int>> gate =
          Gate<PlatformAdminResult<int>>();
      service.onForgetDevice = (int id) => gate.future;
      await pumpPanel(tester, world: 'two');

      await tester.tap(forgetButtons().first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(forgetButtons(), findsOneWidget);
      expect(tester.widget<IconButton>(forgetButtons()).onPressed, isNull);
      expect(tester.widget<TextButton>(registerButton()).onPressed, isNull,
          reason: 'nothing is registered while a phone is being forgotten');
      gate.open(const PlatformAdminResult<int>.success(9));
      await tester.pumpAndSettle();
      expect(forgetButtons(), findsNWidgets(2));
    });
  });

  group('whatever is drawn', () {
    testWidgets('holds no push token, in Arabic or in English',
        (WidgetTester tester) async {
      await pumpPanel(tester, locale: PlatformAdminHarness.arabic);

      await tester.tap(registerButton());
      await tester.pumpAndSettle();

      final Iterable<String> drawn = tester
          .widgetList<Text>(find.byType(Text))
          .map((Text text) => text.data ?? '')
          .toList();
      expect(
          drawn.any((String text) => text.contains('a-push-token')), isFalse);
    });

    testWidgets('fits a small phone at the largest text',
        (WidgetTester tester) async {
      await pumpPanel(tester,
          world: 'two',
          size: PlatformAdminHarness.narrowPhone,
          textScale: 2.0,
          locale: PlatformAdminHarness.arabic);

      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.byType(PlatformDevicePanel), 300,
          scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
      expect(find.byType(PlatformDevicePanel), findsOneWidget);
    });
  });
}
