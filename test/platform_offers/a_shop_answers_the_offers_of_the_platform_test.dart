import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_card_widget.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';

import '../flows/support/flow_harness.dart';
import '../flows/support/scripted_adapter.dart';
import '../market_selector/support/harness.dart';
import 'support/marketplace.dart';

/// A discount of the platform is the platform's to pay until the shop says it pays a part (F-046). The whole way is driven here: the tap, the request that
/// leaves the phone, the answer, and what the page says after it.
void main() {
  Future<void> open(WidgetTester tester, Marketplace marketplace,
      {SellerPermissionController? role,
      Locale locale = MarketHarness.english}) async {
    MarketHarness.useScreen(tester, const Size(500, 2600));
    await tester.pumpWidget(await MarketHarness.app(
      tester,
      locale: locale,
      home: PlatformOffersScreen(
        controller: marketplace.controller,
        permissionController: role ?? SellerPermissionController(enabled: true),
      ),
    ));
    await letItAnswer(tester);
  }

  Finder card(String title) => find.ancestor(
      of: find.text(title), matching: find.byType(PlatformOfferCardWidget));
  Finder on(String title, String words) =>
      find.descendant(of: card(title), matching: find.text(words));

  testWidgets(
      'an offer says in plain words what it is, what the shop is asked for, and who pays now',
      (WidgetTester tester) async {
    final Marketplace marketplace =
        await Marketplace(offers: <Map<String, Object?>>[anOffer(), aSet()])
            .open();
    await open(tester, marketplace);

    for (final String words in <String>[
      'Coupon',
      'WINTER10',
      'Waiting',
      '10%',
      '3.500KD',
      '20.000KD',
      'Kuwait',
      'Your shop’s part: 40% of the discount',
      'That is 4 of every 100 you sell',
      'The platform pays all of it now',
      'Agree to pay this part',
      'Refuse',
    ]) {
      expect(on('Winter ten', words), findsOneWidget, reason: words);
    }

    const String set = 'A complete routine for the morning and the evening';
    for (final String words in <String>[
      'Set of products',
      'Agreed',
      '12.5%',
      'Your shop’s part: 100% of the discount',
      'Your shop pays its part now',
      'Stop paying for it',
      'Gentle face wash 200 ml\nDay cream with sun protection 50 ml',
    ]) {
      expect(on(set, words), findsOneWidget, reason: words);
    }
    expect(
        find.descendant(
            of: card(set),
            matching: find.textContaining('Hala (Staff member)')),
        findsOneWidget);
    expect(
        find.descendant(
            of: card(set),
            matching: find.textContaining('in the vendor panel')),
        findsOneWidget);
    expect(on(set, 'Agree to pay this part'), findsNothing);
    FlowHarness.expectSignedIn(marketplace.wire.only);
  });

  testWidgets(
      'agreeing says once more what it comes to, and only the second tap sends it',
      (WidgetTester tester) async {
    final Marketplace marketplace = await Marketplace().open();
    await open(tester, marketplace);

    await tapOn(tester, find.text('Agree to pay this part'));
    expect(
        find.textContaining(
            'That is 4 of every 100 you sell\nIt holds for orders from now on'),
        findsOneWidget);
    await tapOn(tester, find.text('Cancel'));
    expect(marketplace.asked, <String>['GET $offersPath'],
        reason: 'a shop that thought better of it agreed to nothing');

    await tapOn(tester, find.text('Agree to pay this part'));
    await tapOn(tester, find.text('I agree'));

    expect(marketplace.sent('POST', '$offersPath/answer').fields,
        <String, Object?>{'offer': 'terms-of-ten', 'decision': 'accepted'});
    expect(on('Winter ten', 'Your shop pays its part now'), findsOneWidget);
    expect(
        find.descendant(
            of: card('Winter ten'),
            matching: find.textContaining('Sara (Owner)')),
        findsOneWidget);
    expect(find.text('Your answer is saved'), findsOneWidget);
  });

  testWidgets('a refusal is one tap, and the shop can still agree after it',
      (WidgetTester tester) async {
    final Marketplace marketplace = await Marketplace().open();
    await open(tester, marketplace);

    await tapOn(tester, find.text('Refuse'));

    expect(marketplace.sent('POST', '$offersPath/answer').fields,
        <String, Object?>{'offer': 'terms-of-ten', 'decision': 'refused'});
    expect(on('Winter ten', 'Refused'), findsOneWidget);
    expect(on('Winter ten', 'The platform pays all of it now'), findsOneWidget);
    expect(find.text('Refuse'), findsNothing);
    expect(find.text('Agree to pay this part'), findsOneWidget);
  });

  testWidgets(
      'a shop that pays can stop, and is told first what becomes of the orders it has',
      (WidgetTester tester) async {
    final Marketplace marketplace =
        await Marketplace(offers: <Map<String, Object?>>[aSet()]).open();
    await open(tester, marketplace);

    await tapOn(tester, find.text('Stop paying for it'));
    expect(
        find.textContaining(
            'Orders already placed keep the parts they were sold with'),
        findsOneWidget);
    expect(marketplace.asked, <String>['GET $offersPath']);
    await tapOn(tester, find.text('Stop paying for it').last);

    expect(marketplace.sent('POST', '$offersPath/answer').fields,
        <String, Object?>{'offer': 'terms-of-the-set', 'decision': 'refused'});
    expect(find.text('The platform pays all of it now'), findsOneWidget);
  });

  testWidgets(
      'an offer whose terms changed under the page is not agreed to, and the new terms are shown',
      (WidgetTester tester) async {
    final Marketplace marketplace = await Marketplace().open();
    await open(tester, marketplace);
    marketplace.offers = <Map<String, Object?>>[
      anOffer(key: 'terms-of-now', title: 'Winter ten, longer')
    ];

    await tapOn(tester, find.text('Agree to pay this part'));
    await tapOn(tester, find.text('I agree'));

    expect(find.text('This offer ended or its terms changed, read it again'),
        findsOneWidget);
    expect(find.text('Winter ten'), findsNothing);
    expect(on('Winter ten, longer', 'The platform pays all of it now'),
        findsOneWidget);
  });

  testWidgets(
      'without a signal nothing is agreed, and the page says so and stays',
      (WidgetTester tester) async {
    final Marketplace marketplace = await Marketplace().open();
    await open(tester, marketplace);
    marketplace.refusesWith = ScriptedAnswer.offline();

    await tapOn(tester, find.text('Refuse'));

    expect(FlowHarness.shown(tester), hasLength(1));
    expect(on('Winter ten', 'Waiting'), findsOneWidget);
    expect(
        tester
            .widget<OutlinedButton>(
                find.widgetWithText(OutlinedButton, 'Refuse'))
            .onPressed,
        isNotNull,
        reason: 'it can be tried again');
  });

  testWidgets('a page that could not be read offers to read it again',
      (WidgetTester tester) async {
    final Marketplace marketplace = await Marketplace().open();
    marketplace.refusesWith = ScriptedAnswer.offline();
    await open(tester, marketplace);
    expect(card('Winter ten'), findsNothing);

    marketplace.refusesWith = null;
    await tapOn(tester, find.byType(OutlinedButton));

    expect(card('Winter ten'), findsOneWidget);
  });

  group('what is agreed beforehand', () {
    testWidgets('needs both bounds, a last day and the word of the owner',
        (WidgetTester tester) async {
      final Marketplace marketplace =
          await Marketplace(offers: <Map<String, Object?>>[]).open();
      await open(tester, marketplace);
      await tapOn(tester, find.text('Set the bounds'));

      await tester.enterText(textField(1), '0.5');
      await tapOn(tester, find.text('Save'));

      expect(find.text('A number from 1 to 100'), findsNWidgets(2));
      expect(find.text('Choose the last day, within a year'), findsOneWidget);
      expect(find.text('Tick the box to agree'), findsOneWidget);
      expect(marketplace.asked, <String>['GET $offersPath']);
    });

    testWidgets(
        'is sent as it was typed, shown with who gave it, and can be ended',
        (WidgetTester tester) async {
      final Marketplace marketplace =
          await Marketplace(offers: <Map<String, Object?>>[]).open();
      await open(tester, marketplace);
      await tapOn(tester, find.text('Set the bounds'));

      await tester.enterText(textField(0), '50');
      await tester.enterText(textField(1), '15.5');
      await tapOn(tester, find.byIcon(Icons.calendar_today_outlined));
      await tapOn(tester, find.text('Select'));
      await tapOn(tester, find.text('Save'));
      expect(find.text('Tick the box to agree'), findsOneWidget);
      expect(marketplace.asked, <String>['GET $offersPath'],
          reason: 'everything is filled in but the word itself');
      await tapOn(tester, find.byType(Checkbox));
      await tapOn(tester, find.text('Save'));

      final DateTime today = DateTime.now();
      expect(
          marketplace.sent('PUT', '$offersPath/standing-agreement').fields,
          <String, Object?>{
            'shop_percent_up_to': 50.0,
            'discount_percent_up_to': 15.5,
            'until':
                '${today.year}-${'${today.month}'.padLeft(2, '0')}-${'${today.day}'.padLeft(2, '0')}',
          });
      expect(find.text('Save'), findsNothing);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('15.5%'), findsOneWidget);
      expect(find.textContaining('Sara (Owner)'), findsOneWidget);

      await tapOn(tester, find.text('End this agreement'));
      await tapOn(tester, find.text('End this agreement').last);

      expect(marketplace.asked.last, 'DELETE $offersPath/standing-agreement');
      expect(find.text('50%'), findsNothing);
      expect(find.text('Set the bounds'), findsOneWidget);
    });

    testWidgets('sends the day in Latin digits from a phone in Arabic',
        (WidgetTester tester) async {
      final Marketplace marketplace = await Marketplace(
              offers: <Map<String, Object?>>[], agreedBeforehand: theBounds())
          .open();
      await open(tester, marketplace, locale: MarketHarness.arabic);

      await tapOn(tester, find.text('تعديل الحدود'));
      await tapOn(tester, find.byType(Checkbox));
      await tapOn(tester, find.text('حفظ'));

      expect(
          marketplace.sent('PUT', '$offersPath/standing-agreement').fields,
          <String, Object?>{
            'shop_percent_up_to': 50.0,
            'discount_percent_up_to': 15.5,
            'until': '2027-06-30'
          });
    });

    testWidgets('keeps what was typed when the server refuses it, and says why',
        (WidgetTester tester) async {
      final Marketplace marketplace = await Marketplace(
              offers: <Map<String, Object?>>[], agreedBeforehand: theBounds())
          .open();
      await open(tester, marketplace);
      await tapOn(tester, find.text('Change the bounds'));
      await tapOn(tester, find.byType(Checkbox));
      marketplace.refusesWith = refusal('The day has to be within a year');

      await tapOn(tester, find.text('Save'));

      expect(find.text('The day has to be within a year'), findsOneWidget);
      expect(tester.widget<TextField>(textField(1)).controller!.text, '15.5');
    });

    testWidgets(
        'is read by a person of the staff, who can answer an offer and not bind the shop',
        (WidgetTester tester) async {
      final Marketplace marketplace =
          await Marketplace(agreedBeforehand: theBounds()).open();
      await open(tester, marketplace,
          role: staffWhoMay(<String>['promotions.manage']));

      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Only the account holder can do this'), findsOneWidget);
      expect(find.text('Change the bounds'), findsNothing);
      expect(find.text('End this agreement'), findsNothing);
      expect(find.text('Agree to pay this part'), findsOneWidget);
    });
  });

  testWidgets(
      'the history holds every answer, and fetches the older ones when asked',
      (WidgetTester tester) async {
    final Marketplace marketplace = await Marketplace().open();
    marketplace.decisions = <Map<String, Object?>>[
      aDecision(1, source: 'standing'),
      aDecision(2, decision: 'refused'),
      aDecision(3, source: 'set', decision: 'ended'),
      for (int number = 4; number <= 23; number++) aDecision(number),
    ];
    await open(tester, marketplace);
    MarketHarness.useScreen(tester, const Size(500, 5000));
    await tapOn(tester, find.text('History of your answers'));

    expect(marketplace.sent('GET', '$offersPath/history').query,
        <String, String>{'offset': '1', 'limit': '20'});
    expect(find.text('Agree beforehand'), findsOneWidget);
    expect(find.textContaining('The largest discount: 15.5%'), findsOneWidget);
    expect(find.text('Refused'), findsOneWidget);
    expect(find.text('Ended'), findsOneWidget);
    expect(find.text('Offer number 20'), findsOneWidget);
    expect(find.text('Offer number 21'), findsNothing);

    await tapOn(tester, find.text('Show older answers'));

    expect(marketplace.sent('GET', '$offersPath/history').query,
        <String, String>{'offset': '2', 'limit': '20'});
    expect(find.text('Offer number 20'), findsOneWidget);
    expect(find.text('Offer number 23'), findsOneWidget);
    expect(find.text('Show older answers'), findsNothing);
  });

  test('what arrives for the shop that signed out is not shown to the next one',
      () async {
    final Marketplace marketplace = await Marketplace().open();

    final Future<void> onItsWay = marketplace.controller.load();
    marketplace.controller.forget();
    await onItsWay;

    expect(marketplace.controller.offers, isNull);
    expect(marketplace.controller.isLoading, isFalse);

    await marketplace.controller.load();
    expect(marketplace.controller.isOffered, isTrue);
  });
}
