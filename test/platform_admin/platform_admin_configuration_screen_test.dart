import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_configuration_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_configuration_card.dart';

import 'support/fake_service.dart';
import 'support/fixtures.dart';
import 'support/harness.dart';

/// What ONE market is configured to be, as the platform owner and a country
/// manager meet it.
///
/// The second drill-down with no rows, so the same rules as the delivery one:
/// one market by name, no page asked for, no window passed on, nothing offered
/// beyond itself, and no sentence about holding nothing.
///
/// The rest of these tests are about two distinctions the answer is built on and
/// a screen can quietly lose. The first: a block whose record this installation
/// does not keep sends NULL and not zero, and the screen must draw neither a
/// zero nor a blank -- it says which question cannot be asked. The second: an
/// activation state nobody decided is the platform's default, which reads
/// identically to a decision in the word alone, so the screen says which it is.
void main() {
  late FakePlatformAdminService service;
  late PlatformAdminController controller;

  setUp(() {
    service = FakePlatformAdminService();
    controller =
        PlatformAdminController(platformAdminServiceInterface: service);
  });

  Future<void> signIn({PlatformAdminProfile? as}) async {
    service.onRestore = () async =>
        PlatformAdminResult<PlatformAdminProfile?>.success(
            as ?? ownerProfile());
    await controller.restoreSession();
  }

  /// The configuration screen, with what it asks for already answered.
  Future<void> pumpConfiguration(
    WidgetTester tester, {
    String? market,
    Locale locale = PlatformAdminHarness.english,
    double textScale = 1.0,
    Size size = PlatformAdminHarness.tallPhone,
    bool loaded = true,
  }) async {
    if (market != null) controller.selectMarket(market);
    if (loaded) await controller.loadConfiguration();
    service.calls.clear();
    PlatformAdminHarness.useScreen(tester, size);
    await tester.pumpWidget(await PlatformAdminHarness.app(
      tester,
      home: const Scaffold(body: PlatformAdminConfigurationScreen()),
      controller: controller,
      locale: locale,
      textScale: textScale,
    ));
    await tester.pump();
  }

  Finder marketChip(String label) => find.descendant(
      of: find.byType(PlatformChipRow<String>),
      matching: find.widgetWithText(InkWell, label));

  Finder inCard(Finder what) => find.descendant(
      of: find.byType(PlatformConfigurationCard), matching: what);

  /// One market's configuration, with the parts a test asks for and the Saudi
  /// world's answer for the rest.
  PlatformConfigurationState answer({
    String market = 'SA',
    Map<String, dynamic>? lifecycle,
    Object? legalEntity = const <String, dynamic>{
      'id': 1,
      'name': 'Lavkoo Arabia',
      'trade_name': null,
    },
    Map<String, dynamic>? campaigns,
    Map<String, dynamic>? theme,
    Map<String, dynamic>? marketplace,
    Map<String, dynamic>? accounting,
  }) {
    final Map<String, dynamic> saudi =
        fixtureData('configuration_owner_sa_fully_set');
    final Map<String, dynamic> settings =
        Map<String, dynamic>.from(saudi['settings'] as Map<dynamic, dynamic>);
    final Map<String, dynamic> integrations = Map<String, dynamic>.from(
        saudi['integrations'] as Map<dynamic, dynamic>);

    return PlatformConfigurationState.fromJson(<String, dynamic>{
      ...saudi,
      'market': market,
      'settings': <String, dynamic>{
        ...settings,
        'legal_entity': legalEntity,
        if (lifecycle != null) 'lifecycle': lifecycle,
      },
      if (campaigns != null) 'campaigns': campaigns,
      if (theme != null) 'theme': theme,
      'integrations': <String, dynamic>{
        ...integrations,
        if (marketplace != null) 'marketplace': marketplace,
        if (accounting != null) 'accounting': accounting,
      },
    });
  }

  const String isTheDefault =
      "No decision is recorded for this market, so this is the platform's default.";
  const String oneSet =
      'These are not kept per market, so every market reads the one set.';
  const String notKept = 'This platform keeps no record of this kind.';
  const String noCompany = 'No selling company is recorded for this market.';
  const String oneHelpDesk =
      'This platform has one help desk: no market has support of its own.';
  const String themeNotAsked =
      'A theme is not asked of a market before it may sell on this platform.';
  const String themeReady = "A published theme serves this market's pages.";
  const String noPublishedTheme =
      "Neither this market's theme nor the default one has a published version.";

  group('before a market is chosen', () {
    setUp(signIn);

    testWidgets(
        'asks the viewer to choose one, because a configuration is of one market',
        (WidgetTester tester) async {
      await pumpConfiguration(tester);

      expect(find.text('Choose one market to see how it is configured.'),
          findsOneWidget);
      expect(find.byType(PlatformConfigurationCard), findsNothing);
    });

    testWidgets(
        'asks the server for nothing at all: there is no configuration of every market',
        (WidgetTester tester) async {
      await pumpConfiguration(tester);
      await controller.loadConfiguration(force: true);
      await tester.pump();

      expect(
          service.calls
              .where((String call) => call.startsWith('configuration')),
          isEmpty);
    });

    testWidgets(
        'still offers every market, and choosing one asks for that market alone',
        (WidgetTester tester) async {
      await pumpConfiguration(tester);

      await tester.tap(marketChip('Saudi Arabia'));
      await tester.pump();
      await tester.pump();

      expect(
          service.calls
              .where((String call) => call.startsWith('configuration')),
          <String>['configuration SA']);
    });

    testWidgets(
        'says nothing about how any market is set up until it has been told',
        (WidgetTester tester) async {
      await pumpConfiguration(tester);

      for (final String sentence in <String>[
        isTheDefault,
        oneSet,
        notKept,
        oneHelpDesk
      ]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
    });
  });

  group("one market's configuration", () {
    setUp(signIn);

    testWidgets('reads as the parts the answer has, each with its own heading',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      for (final String heading in <String>[
        'Settings',
        'Campaigns',
        'Published policies',
        'Theme',
        'Customer service',
        'Integrations',
      ]) {
        expect(inCard(find.text(heading)), findsOneWidget, reason: heading);
      }
    });

    testWidgets(
        'says when it was worked out and NAMES NO DAYS: this is a state, not a span',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(find.textContaining('Updated'), findsOneWidget);
      expect(find.textContaining('days'), findsNothing);
    });

    testWidgets('is asked for the same way whatever window the overview shows',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      controller.selectWindow(7);
      await controller.loadConfiguration();
      await tester.pump();

      expect(
          service.calls
              .where((String call) => call.startsWith('configuration')),
          isEmpty);
      expect(find.text(isTheDefault), findsOneWidget);
    });

    testWidgets('never offers more of itself: there are no pages to ask for',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(find.text('Load more'), findsNothing);
    });

    testWidgets(
        'says nothing about holding nothing, even where every block is unrecorded',
        (WidgetTester tester) async {
      // Qatar's installation keeps no campaigns, no channel accounts and no
      // books, and its answer is still COMPLETE: the sentences shown are each
      // block's own statement about the platform, and the drill-down adds no
      // "nothing here" of its own above them.
      await pumpConfiguration(tester, market: 'QA');

      expect(find.byType(PlatformConfigurationCard), findsOneWidget);
      expect(find.text(notKept), findsWidgets);
      expect(find.textContaining('No market is assigned'), findsNothing);
    });

    testWidgets("one market's configuration is not shown as another's",
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');
      expect(find.text('Lavkoo Arabia'), findsOneWidget);

      controller.selectMarket('AE');
      await controller.loadConfiguration();
      await tester.pump();
      expect(find.text('Lavkoo Emirates FZ-LLC'), findsOneWidget);
      expect(find.text('Lavkoo Arabia'), findsNothing);

      controller.selectMarket('SA');
      await controller.loadConfiguration();
      await tester.pump();
      expect(find.text('Lavkoo Arabia'), findsOneWidget);
    });
  });

  group('the activation state, and whether anybody decided it', () {
    setUp(signIn);

    testWidgets('a state nobody recorded is said to be the platform default',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(inCard(find.text('Activation state')), findsOneWidget);
      expect(find.text(isTheDefault), findsOneWidget);
    });

    testWidgets(
        'a state somebody recorded is NOT, and says when it was recorded',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'AE');

      expect(inCard(find.text('Ready to open')), findsOneWidget);
      expect(find.text(isTheDefault), findsNothing);
      expect(inCard(find.text('Recorded at')), findsOneWidget);
    });

    testWidgets(
        'a paused market says how it is stopped, which only a paused market has',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'KW');

      expect(inCard(find.text('Paused')), findsOneWidget);
      expect(inCard(find.text('What visitors get')), findsOneWidget);
      expect(inCard(find.text('Browsing only, no orders')), findsOneWidget);
    });

    testWidgets('a market that is not paused shows no stop mode at all',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(inCard(find.text('What visitors get')), findsNothing);
      expect(inCard(find.text('Recorded at')), findsNothing);
    });

    testWidgets(
        'a state or a stop mode this version has never heard of is shown as the server said it',
        (WidgetTester tester) async {
      service.onConfiguration = (String market) async =>
          PlatformAdminResult<PlatformConfigurationState>.success(answer(
            lifecycle: <String, dynamic>{
              'state': 'mothballed',
              'stop_mode': 'sent_to_the_moon',
              'changed_at': '2026-11-16T19:45:00Z',
              'implicit': false,
            },
          ));
      await pumpConfiguration(tester, market: 'SA');

      // Guessing at a word would be inventing the state it describes.
      expect(inCard(find.text('mothballed')), findsOneWidget);
      expect(inCard(find.text('sent_to_the_moon')), findsOneWidget);
    });
  });

  group('the selling company', () {
    setUp(signIn);

    testWidgets('names the company, and its trade name only where there is one',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'AE');

      expect(inCard(find.text('Lavkoo Emirates FZ-LLC')), findsOneWidget);
      expect(inCard(find.text('Trading as')), findsOneWidget);
      expect(inCard(find.text('Lavkoo')), findsOneWidget);
    });

    testWidgets(
        'a company with no trade name is not a company trading under its own',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(inCard(find.text('Lavkoo Arabia')), findsOneWidget);
      expect(inCard(find.text('Trading as')), findsNothing);
      expect(find.text(noCompany), findsNothing);
    });

    testWidgets(
        'a market with no company recorded says so, rather than showing an empty one',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'KW');

      expect(find.text(noCompany), findsOneWidget);
      expect(inCard(find.text('Selling company')), findsNothing);
    });
  });

  group('a record the installation does not keep per market', () {
    setUp(signIn);

    testWidgets(
        'a market whose coupons are its own shows how many, a real zero included',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'KW');

      expect(inCard(find.text('Coupons of this market')), findsOneWidget);
      // Kuwait has none OF ITS OWN, which is a fact about the market and is
      // shown as the zero it is.
      expect(inCard(find.text('0')), findsWidgets);
      expect(find.text(oneSet), findsNothing);
    });

    testWidgets(
        'campaigns kept for the whole platform show the sentence and NO count',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'AE');

      expect(find.text(oneSet), findsWidgets);
      expect(inCard(find.text('Coupons of this market')), findsNothing);
    });

    testWidgets(
        'a table the installation has not got says THAT, which is a different fact',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'QA');

      expect(find.text(notKept), findsWidgets);
      expect(find.text(oneSet), findsNothing);
      expect(inCard(find.text('Coupons of this market')), findsNothing);
    });

    testWidgets(
        'the sentence for the one shared set names no record type, because two blocks send it',
        (WidgetTester tester) async {
      // The server's word for it says "campaigns" and is sent for the channel
      // accounts too. Naming campaigns under the accounts would be a sentence
      // the server did not say, so the app says what the word MEANS.
      await pumpConfiguration(tester, market: 'AE');

      expect(find.text(oneSet), findsNWidgets(2));
      expect(find.textContaining('campaigns_are_not_kept'), findsNothing);
    });
  });

  group('the theme, and why it is ready or is not', () {
    setUp(signIn);

    testWidgets('a theme nobody is asking for is ready, and says that is why',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(inCard(find.text('Theme')), findsOneWidget);
      expect(
          inCard(find.text('Asked before a market may sell')), findsOneWidget);
      expect(find.text(themeNotAsked), findsOneWidget);
    });

    testWidgets(
        'a theme that is ready because one is published says THAT instead',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'KW');

      expect(find.text(themeReady), findsOneWidget);
      expect(find.text(themeNotAsked), findsNothing);
    });

    testWidgets('a market with no published theme says so',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'AE');

      expect(find.text(noPublishedTheme), findsOneWidget);
    });

    testWidgets(
        'a reason this version has never heard of is shown as the server said it',
        (WidgetTester tester) async {
      service.onConfiguration = (String market) async =>
          PlatformAdminResult<PlatformConfigurationState>.success(answer(
            theme: <String, dynamic>{
              'ready': false,
              'reason': 'a_reason_this_build_has_never_seen',
              'asked_before_a_market_may_sell': true,
            },
          ));
      await pumpConfiguration(tester, market: 'SA');

      expect(find.text('a_reason_this_build_has_never_seen'), findsOneWidget);
    });
  });

  group('support, and the policies', () {
    setUp(signIn);

    testWidgets(
        'says there is one help desk, which is a fact and not an omission',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(inCard(find.text('Customer service')), findsOneWidget);
      expect(find.text(oneHelpDesk), findsOneWidget);
    });

    testWidgets(
        'a market ready WITHOUT the texts says both, because they are ready for different reasons',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(inCard(find.text('Legal documents ready')), findsOneWidget);
      expect(inCard(find.text('Ready without them (grandfathered)')),
          findsOneWidget);
      expect(inCard(find.text('Texts this market needs')), findsOneWidget);
    });

    testWidgets(
        'a text due to take effect is named, and a market with none shows no row for it',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'AE');
      expect(inCard(find.text('Next text takes effect')), findsOneWidget);

      controller.selectMarket('SA');
      await controller.loadConfiguration();
      await tester.pump();
      expect(inCard(find.text('Next text takes effect')), findsNothing);
    });
  });

  group('the integrations', () {
    setUp(signIn);

    testWidgets('counts the accounts and the ones switched on apart',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'SA');

      expect(inCard(find.text('Marketplace accounts')), findsOneWidget);
      expect(inCard(find.text('Of those, switched on')), findsOneWidget);
    });

    testWidgets(
        "the platform's own books standing in for a company's are said to be not its own",
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'AE');

      expect(inCard(find.text('Accounting')), findsOneWidget);
      expect(inCard(find.text('Connected')), findsOneWidget);
      expect(inCard(find.text("Its own company's books")), findsOneWidget);
      expect(inCard(find.text('No')), findsWidgets);
    });

    testWidgets('no connection at all shows no row about whose books they are',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'KW');

      expect(inCard(find.text('Accounting')), findsOneWidget);
      expect(inCard(find.text('Connected')), findsNothing);
      expect(inCard(find.text("Its own company's books")), findsNothing);
    });

    testWidgets(
        'an installation with no books at all says that, and shows neither figure',
        (WidgetTester tester) async {
      await pumpConfiguration(tester, market: 'QA');

      expect(inCard(find.text('Accounting')), findsNothing);
      expect(inCard(find.text('Marketplace accounts')), findsNothing);
      expect(find.text(notKept), findsNWidgets(3));
    });
  });

  group('when it cannot be had', () {
    setUp(signIn);

    testWidgets(
        'no connection says so the way the app does elsewhere, and asking again works',
        (WidgetTester tester) async {
      service.onConfiguration =
          (String market) async => unreachable<PlatformConfigurationState>();
      await pumpConfiguration(tester, market: 'SA');

      expect(find.text('Could not reach the server'), findsOneWidget);
      expect(find.byType(PlatformConfigurationCard), findsNothing);

      service.onConfiguration = (String market) async =>
          PlatformAdminResult<PlatformConfigurationState>.success(
              FakePlatformAdminService.configurationOf(market));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(PlatformConfigurationCard), findsOneWidget);
    });

    testWidgets(
        'a market the grant does not hold says so, and the way back leaves the viewer choosing again',
        (WidgetTester tester) async {
      service.onConfiguration = (String market) async =>
          refused<PlatformConfigurationState>('error_market_not_allowed');
      await pumpConfiguration(tester, market: 'SA');

      expect(
          find.text('You do not have access to this market.'), findsOneWidget);

      await tester.tap(find.text('Back to all markets'));
      await tester.pump();
      await tester.pump();

      expect(controller.market, 'all');
      expect(find.text('Choose one market to see how it is configured.'),
          findsOneWidget);
    });

    testWidgets(
        'a grant that does not include the configuration says so, and asking again would not help',
        (WidgetTester tester) async {
      service.onConfiguration = (String market) async =>
          refused<PlatformConfigurationState>('error_capability_not_allowed');
      await pumpConfiguration(tester, market: 'SA');

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(PlatformConfigurationCard), findsNothing);
    });

    testWidgets(
        'shows that it is asking, and nothing of a verdict until it has the answer',
        (WidgetTester tester) async {
      final Gate<PlatformAdminResult<PlatformConfigurationState>> gate =
          Gate<PlatformAdminResult<PlatformConfigurationState>>();
      service.onConfiguration = (String market) => gate.future;
      controller.selectMarket('SA');
      final Future<void> loading = controller.loadConfiguration();

      await pumpConfiguration(tester, loaded: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(PlatformConfigurationCard), findsNothing);
      gate.open(PlatformAdminResult<PlatformConfigurationState>.success(
          FakePlatformAdminService.configurationOf('SA')));
      await loading;
      await tester.pump();
      expect(find.byType(PlatformConfigurationCard), findsOneWidget);
    });

    testWidgets('pulling down asks for it again', (WidgetTester tester) async {
      await pumpConfiguration(tester,
          market: 'SA', size: PlatformAdminHarness.phone);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(service.calls, <String>['configuration SA']);
    });
  });

  group('a country manager', () {
    setUp(() => signIn(as: restrictedProfile()));

    setUp(() {
      service.onMarkets = () async =>
          PlatformAdminResult<PlatformMarketDirectory>.success(
              PlatformMarketDirectory.fromJson(
                  fixtureData('markets_restricted')));
    });

    testWidgets('is offered the markets of the grant and not the others',
        (WidgetTester tester) async {
      await pumpConfiguration(tester);

      expect(marketChip('UAE'), findsOneWidget);
      expect(marketChip('Kuwait'), findsOneWidget);
      expect(marketChip('All markets'), findsNothing);
      expect(marketChip('Saudi Arabia'), findsNothing);
    });

    testWidgets('cannot ask for a market outside the grant, even by name',
        (WidgetTester tester) async {
      await pumpConfiguration(tester);

      controller.selectMarket('SA');
      await controller.loadConfiguration();
      await tester.pump();

      expect(controller.market, isNot('SA'));
      expect(
          service.calls
              .where((String call) => call.startsWith('configuration SA')),
          isEmpty);
    });
  });

  group('in Arabic', () {
    setUp(signIn);

    testWidgets('reads from the right, in Arabic, and no key shows through',
        (WidgetTester tester) async {
      await pumpConfiguration(tester,
          market: 'SA', locale: PlatformAdminHarness.arabic);

      expect(
          Directionality.of(
              tester.element(find.byType(PlatformAdminConfigurationScreen))),
          TextDirection.rtl);
      expect(inCard(find.text('الحملات')), findsOneWidget);
      expect(inCard(find.text('حالة التفعيل')), findsOneWidget);
      expect(
          find.text(
              'لا يوجد قرار مسجّل لهذا السوق، وهذه هي الحالة الافتراضية للمنصة.'),
          findsOneWidget);
      expect(
          PlatformAdminHarness.texts(tester)
              .where((String text) => text.startsWith('platform_admin_')),
          isEmpty);
    });

    testWidgets('says a paused market, and how it is stopped, in Arabic too',
        (WidgetTester tester) async {
      await pumpConfiguration(tester,
          market: 'KW', locale: PlatformAdminHarness.arabic);

      expect(inCard(find.text('موقوف مؤقتًا')), findsOneWidget);
      expect(inCard(find.text('تصفّح فقط، دون طلبات')), findsOneWidget);
      expect(
          find.text('لا توجد شركة بائعة مسجّلة لهذا السوق.'), findsOneWidget);
    });

    testWidgets('says a record the platform does not keep in Arabic too',
        (WidgetTester tester) async {
      await pumpConfiguration(tester,
          market: 'QA', locale: PlatformAdminHarness.arabic);

      expect(find.text('لا تحتفظ هذه المنصة بسجلات من هذا النوع.'),
          findsNWidgets(3));
    });
  });

  group('on a small phone with large text', () {
    setUp(signIn);

    testWidgets(
        'fits at the narrowest width with the text at twice its size, in either language, all the way down',
        (WidgetTester tester) async {
      for (final Locale locale in <Locale>[
        PlatformAdminHarness.english,
        PlatformAdminHarness.arabic
      ]) {
        await pumpConfiguration(tester,
            market: 'AE',
            locale: locale,
            textScale: 2.0,
            size: PlatformAdminHarness.narrowPhone);

        expect(tester.takeException(), isNull, reason: locale.languageCode);
        for (int step = 0; step < 10; step++) {
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pump();
          expect(tester.takeException(), isNull,
              reason: '${locale.languageCode} after scrolling $step times');
        }
      }
    });

    testWidgets(
        'and with a company name and a state word longer than any screen',
        (WidgetTester tester) async {
      service.onConfiguration = (String market) async =>
          PlatformAdminResult<PlatformConfigurationState>.success(answer(
            legalEntity: <String, dynamic>{
              'id': 9,
              'name':
                  'A Selling Company With A Name Nobody Would Ever Type Twice LLC',
              'trade_name': 'And A Trade Name Just As Long As The One Above It',
            },
            lifecycle: <String, dynamic>{
              'state': 'a_state_word_longer_than_the_narrowest_phone_is_wide',
              'stop_mode': null,
              'changed_at': null,
              'implicit': false,
            },
          ));
      await pumpConfiguration(tester,
          market: 'SA', textScale: 2.0, size: const Size(320, 4000));

      expect(tester.takeException(), isNull);
      expect(
          inCard(find
              .text('a_state_word_longer_than_the_narrowest_phone_is_wide')),
          findsOneWidget);
    });
  });
}
