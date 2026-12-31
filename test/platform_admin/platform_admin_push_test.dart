import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_config.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_push.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_alerts_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_shell_screen.dart';
import 'package:syriacosmeticsmanger/notification/my_notification.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// What opening a push of the platform does on a phone that is also a shop's.
///
/// The push carries a market, the code of an alert and a count, and is sent to a
/// topic: `docs/gcc/GCC-20-PLATFORM-ADMIN-API.md` of the backend, and its
/// `tests/Feature/PlatformAdmin/AnAlertIsToldToThePhonesOnceTest.php`. The phone
/// may be in anybody's hands by the time it is opened, so the session of the
/// platform is asked for before anything is shown.
void main() {
  const Map<String, dynamic> carried = <String, dynamic>{
    'market': 'KW',
    'code': 'stock_oversold',
    'count': '3',
  };

  group('a push is the platform\'s', () {
    test('when it was sent to a topic of the platform', () {
      for (final String topic in <String>[
        '/topics/lavkoo_pa_kw',
        '/topics/lavkoo_pa_kw_health',
        '/topics/lavkoo_pa_all',
        '/topics/lavkoo_pa_level_1',
      ]) {
        expect(PlatformAdminPush.of(carried, sentTo: topic)?.market, 'KW',
            reason: topic);
      }
    });

    test(
        'and never when it was sent to a topic of the shops, whatever it carries',
        () {
      expect(PlatformAdminPush.of(carried, sentTo: '/topics/six_valley_seller'),
          isNull);
    });

    test('by what it carries where the topic is not known', () {
      expect(PlatformAdminPush.of(carried)?.market, 'KW');
      expect(
          PlatformAdminPush.of(carried, sentTo: '103953800507')?.market, 'KW',
          reason: 'a sender is not a topic');
    });

    test(
        'and not when it carries less than a push of the platform, or a type of the shop\'s',
        () {
      expect(PlatformAdminPush.of(null), isNull);
      expect(PlatformAdminPush.of('KW'), isNull);
      expect(PlatformAdminPush.of(const <String, dynamic>{}), isNull);
      expect(
          PlatformAdminPush.of(const <String, dynamic>{
            'type': 'order',
            'order_id': '12',
            'market': 'KW',
          }),
          isNull);
      expect(
          PlatformAdminPush.of(
              const <String, dynamic>{...carried, 'type': 'order'}),
          isNull);
    });

    test('and names no market when it carries none that can be read', () {
      for (final Object? market in <Object?>[null, '', ' ', 'KWT', 'K1', 12]) {
        final PlatformAdminPush? push = PlatformAdminPush.of(
          <String, dynamic>{...carried, 'market': market},
          sentTo: '/topics/lavkoo_pa_level_1',
        );

        expect(push, isNotNull, reason: 'it is still not the shop\'s: $market');
        expect(push!.market, isNull, reason: '$market');
      }
      expect(
          PlatformAdminPush.of(<String, dynamic>{...carried, 'market': 'kw'})
              ?.market,
          'KW');
    });
  });

  group('opening it', () {
    late FakePlatformAdminService service;
    late GlobalKey<NavigatorState> navigator;
    late int controllersMade;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      service = FakePlatformAdminService();
      navigator = GlobalKey<NavigatorState>();
      controllersMade = 0;
    });

    PlatformAdminController makeController() {
      controllersMade++;
      return PlatformAdminController(platformAdminServiceInterface: service);
    }

    void aSessionIsOpenFor(PlatformAdminProfile operator) {
      service.onRestore = () async =>
          PlatformAdminResult<PlatformAdminProfile?>.success(operator);
      service.onProfile = () async =>
          PlatformAdminResult<PlatformAdminProfile>.success(operator);
    }

    Future<void> openOverTheShop(
      WidgetTester tester, {
      PlatformAdminPush push = const PlatformAdminPush(market: 'KW'),
      bool enabled = true,
    }) async {
      PlatformAdminHarness.useScreen(tester, PlatformAdminHarness.tallPhone);
      await tester.pumpWidget(await PlatformAdminHarness.app(
        tester,
        navigatorKey: navigator,
        home: const Scaffold(body: Text('the shop\'s own screen')),
      ));
      await push.open(navigator.currentState!,
          enabled: enabled, createController: makeController);
      await tester.pumpAndSettle();
    }

    void expectNothingWasOpened() {
      expect(find.byType(PlatformAdminShellScreen), findsNothing);
      expect(find.text('the shop\'s own screen'), findsOneWidget);
      expect(navigator.currentState!.canPop(), isFalse);
      expect(service.calls.where((String call) => call.startsWith('alerts')),
          isEmpty,
          reason: 'no alert is read for somebody who may not see it');
    }

    testWidgets(
        'asks for the session first, and then shows the alerts of the market it is about',
        (WidgetTester tester) async {
      aSessionIsOpenFor(ownerProfile());

      await openOverTheShop(tester);

      expect(find.byType(PlatformAdminAlertsScreen), findsOneWidget);
      expect(service.calls.first, 'restore');
      expect(service.calls.where((String call) => call.startsWith('alerts')),
          <String>['alerts KW p1 null'],
          reason: 'the market of the push, and no other market before it');
      expect(service.count('overview'), 0,
          reason: 'the alerts are in front, not the first screen of the shell');
      expect(service.count('restore'), 1);

      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('the shop\'s own screen'), findsOneWidget,
          reason: 'and the shop is where it was left');
    });

    testWidgets('opens nothing where nobody is signed in to the platform',
        (WidgetTester tester) async {
      service.onRestore = () async =>
          const PlatformAdminResult<PlatformAdminProfile?>.success(null);

      await openOverTheShop(tester);

      expectNothingWasOpened();
    });

    testWidgets('opens nothing for a session that has ended',
        (WidgetTester tester) async {
      service.onRestore =
          () async => refused<PlatformAdminProfile?>('error_unauthenticated');

      await openOverTheShop(tester);

      expectNothingWasOpened();
    });

    testWidgets(
        'opens nothing while nobody can say whether the session is good',
        (WidgetTester tester) async {
      service.onRestore = () async => unreachable<PlatformAdminProfile?>();

      await openOverTheShop(tester);

      expectNothingWasOpened();
    });

    testWidgets(
        'opens nothing for an operator whose grant leaves out its market',
        (WidgetTester tester) async {
      aSessionIsOpenFor(PlatformAdminProfile.fromJson(<String, dynamic>{
        ...fixtureData('me_owner'),
        'markets': <String>['SA', 'AE'],
      }));

      await openOverTheShop(tester);

      expectNothingWasOpened();
    });

    testWidgets(
        'opens nothing for an operator whose grant leaves out the alerts',
        (WidgetTester tester) async {
      aSessionIsOpenFor(PlatformAdminProfile.fromJson(<String, dynamic>{
        ...fixtureData('me_owner'),
        'capabilities': <String>['overview', 'markets', 'orders'],
      }));

      await openOverTheShop(tester);

      expectNothingWasOpened();
    });

    testWidgets('opens nothing, and asks nothing, when it names no market',
        (WidgetTester tester) async {
      aSessionIsOpenFor(ownerProfile());

      await openOverTheShop(tester, push: const PlatformAdminPush());

      expectNothingWasOpened();
      expect(controllersMade, 0);
    });

    testWidgets(
        'opens nothing, and makes nothing, in a build without the shell',
        (WidgetTester tester) async {
      aSessionIsOpenFor(ownerProfile());

      await openOverTheShop(tester, enabled: false);

      expectNothingWasOpened();
      expect(controllersMade, 0);
    });
  });

  group('the push that started the app', () {
    late FakePlatformAdminService service;

    setUp(() {
      service = FakePlatformAdminService();
      service.onRestore = () async =>
          PlatformAdminResult<PlatformAdminProfile?>.success(ownerProfile());
      GetIt.instance.registerFactory<PlatformAdminController>(() =>
          PlatformAdminController(platformAdminServiceInterface: service));
    });

    tearDown(() => GetIt.instance.unregister<PlatformAdminController>());

    Future<void> pumpTheShop(WidgetTester tester) async {
      PlatformAdminHarness.useScreen(tester, PlatformAdminHarness.tallPhone);
      await tester.pumpWidget(await PlatformAdminHarness.app(
        tester,
        navigatorKey: navigatorKey,
        home: const Scaffold(body: Text('the shop\'s own screen')),
      ));
    }

    testWidgets(
        'is kept from the shop and opened once, over the shop\'s first screen',
        (WidgetTester tester) async {
      await pumpTheShop(tester);

      expect(
          MyNotification.keepsForThePlatform(
              const RemoteMessage(data: carried, from: '/topics/lavkoo_pa_kw')),
          isTrue);
      await tester.pumpAndSettle();
      expect(service.calls, isEmpty, reason: 'nothing opens before it is let');

      MyNotification.openWhatThePlatformSent();
      await tester.pumpAndSettle();
      expect(find.byType(PlatformAdminShellScreen),
          PlatformAdminConfig.enabled ? findsOneWidget : findsNothing);

      service.calls.clear();
      MyNotification.openWhatThePlatformSent();
      await tester.pumpAndSettle();
      expect(service.count('restore'), 0, reason: 'once');
    });

    testWidgets('is the shop\'s own when the platform did not send it',
        (WidgetTester tester) async {
      await pumpTheShop(tester);

      expect(
          MyNotification.keepsForThePlatform(const RemoteMessage(
              data: <String, dynamic>{'type': 'order', 'order_id': '12'})),
          isFalse);
      MyNotification.openWhatThePlatformSent();
      await tester.pumpAndSettle();

      expect(service.calls, isEmpty);
      expect(find.text('the shop\'s own screen'), findsOneWidget);
    });
  });

  group('the three ways a push is opened', () {
    /// A source without its comments: a sentence about a call is not the call.
    String codeOf(String path) => File(path)
        .readAsLinesSync()
        .where((String line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    void expectInOrder(String source, List<String> parts) {
      int from = 0;
      for (final String part in parts) {
        final int found = source.indexOf(part, from);
        expect(found, greaterThan(-1), reason: '$part, after what precedes it');
        from = found + part.length;
      }
    }

    test('ask whether it is the platform\'s before they read it as the shop\'s',
        () {
      final String handler = codeOf('lib/notification/my_notification.dart');

      expectInOrder(handler, <String>[
        '_openPlatformPush(PlatformAdminPush.of(jsonDecode(data.payload!)))',
        'return;',
        'open(NotificationBody.fromJson(jsonDecode(data.payload!)));',
      ]);
      expectInOrder(handler, <String>[
        '_openPlatformPush(PlatformAdminPush.of(message.data, sentTo: message.from))',
        'return;',
        'open(message.data.isNotEmpty ? NotificationBody.fromJson(message.data) : null',
      ]);
      expect(codeOf('lib/main.dart'),
          contains('!MyNotification.keepsForThePlatform(remoteMessage)'));
    });

    test(
        'and the one that started the app waits until the splash has left for the shop\'s first screen',
        () {
      final String splash =
          codeOf('lib/features/splash/screens/splash_screen.dart');

      expect('MyNotification.openWhatThePlatformSent();'.allMatches(splash),
          hasLength(1));
      expectInOrder(splash, <String>[
        'UpdateScreen(',
        'MaintenanceScreen(',
        'const AuthScreen()',
        'MyNotification.openWhatThePlatformSent();',
      ]);
    });
  });
}
