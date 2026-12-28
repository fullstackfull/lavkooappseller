import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/coupon_list_screen.dart';
import 'package:syriacosmeticsmanger/features/menu/screens/more_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/services/order_details_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_earning_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_history_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/agree_beforehand_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import '../flows/support/scripted_adapter.dart';
import '../market_money/support/money_store.dart';
import '../market_selector/support/harness.dart';
import '../served_world/a_phone_of_the_tests.dart';
import 'support/marketplace.dart';

class _UnusedProfileService extends Fake implements ProfileServiceInterface {}

class _CouponsOfTheShop extends Fake implements CouponServiceInterface {
  @override
  Future<dynamic> getCouponList(int offset) async =>
      _answered(<String, Object?>{
        'total_size': 0,
        'limit': '10',
        'offset': '1',
        'coupons': <Object>[],
        'platform_coupons': <Object>[
          _coupon('WINTER10', bearer: 'shared'),
          _coupon('AGREED5', bearer: 'seller'),
          _coupon('GIFT', bearer: 'inhouse'),
        ],
      });

  static Map<String, Object?> _coupon(String code, {required String bearer}) =>
      <String, Object?>{
        'id': code.hashCode,
        'added_by': 'admin',
        'coupon_type': 'free_delivery',
        'coupon_bearer': bearer,
        'seller_id': 0,
        'customer_id': 0,
        'title': 'Coupon $code',
        'code': code,
        'start_date': '2026-12-01T00:00:00.000000Z',
        'expire_date': '2027-12-01T00:00:00.000000Z',
        'min_purchase': 10,
        'max_discount': 0,
        'discount': 0,
        'discount_type': 'amount',
        'status': 1,
        'limit': 1,
        'may_change': false,
      };
}

class _AnOrderWithTwoDiscounts extends Fake
    implements OrderDetailsServiceInterface {
  @override
  Future<dynamic> getOrderBreakdown(String orderID) async =>
      _answered(<String, Object?>{
        'order_id': 5001,
        'fees': <String, Object?>{
          'source': 'commission_ledger',
          'currency': 'SAR',
          'is_settled': true,
          'items': <String, Object?>{
            'count': 1,
            'quantity': 2,
            'price': 200,
            'discount': 20,
            'tax': 0
          },
          'commission_amount': 18,
          'seller_receives': 176,
          'commission_rules': <Object>[],
          'discounts': <Object>[
            <String, Object?>{
              'source': 'set',
              'discount': 20,
              'paid_by_the_platform': 12,
              'paid_by_the_shop': 8
            },
            <String, Object?>{
              'source': 'coupon',
              'discount': 15,
              'paid_by_the_platform': 15,
              'paid_by_the_shop': 0
            },
          ],
          'shipping': <String, Object?>{'cost': 0, 'is_free': false},
          'ledger': <Object>[
            <String, Object?>{
              'entry_type': 'discount_share',
              'credit': 27,
              'debit': 0,
              'status': 'available'
            }
          ],
        },
        'timeline': <Object>[],
        'sla': null,
      });
}

ApiResponse _answered(Map<String, Object?> body) =>
    ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(), statusCode: 200, data: body));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences preferences;
  late SplashController money;

  setUpAll(() async {
    await readTheAppsOwnFonts();
    await initializeDateFormatting('ar');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    money = await loadedSplashController(
      config: moneyStoreConfig(
        currencyModel: 'single_currency',
        symbolPosition: 'right',
        decimals: 2,
        currencies: <Map<String, dynamic>>[
          moneyStoreCurrency(1, 'SAR', 'SAR', 1)
        ],
      ),
      shownCurrencyCode: 'SAR',
    );
  });

  Future<void> show(WidgetTester tester, Widget page,
      {Size size = const Size(900, 6000),
      Locale locale = MarketHarness.english,
      bool isDark = false}) async {
    MarketHarness.useScreen(tester, size);
    final OrderDetailsController order = OrderDetailsController(
        orderDetailsServiceInterface: _AnOrderWithTwoDiscounts());
    await order.getOrderBreakdown('5001');
    await tester.pumpWidget(await MarketHarness.app(
      tester,
      locale: locale,
      darkTheme: isDark,
      providers: [
        ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController(sharedPreferences: preferences)),
        ChangeNotifierProvider<LocalizationController>(
            create: (_) =>
                LocalizationController(sharedPreferences: preferences)),
        ChangeNotifierProvider<SplashController>.value(value: money),
        ChangeNotifierProvider<ProfileController>(
            create: (_) => ProfileController(
                profileServiceInterface: _UnusedProfileService())),
        ChangeNotifierProvider<CouponController>(
            create: (_) =>
                CouponController(couponServiceInterface: _CouponsOfTheShop())),
        ChangeNotifierProvider<OrderDetailsController>.value(value: order),
      ],
      home: page,
    ));
    await letItAnswer(tester);
  }

  const String theEntry = 'Offers of the platform';

  group('the menu leads to them', () {
    Future<void> openTheMenu(WidgetTester tester, Marketplace marketplace,
            {SellerPermissionController? role}) =>
        show(
            tester,
            MoreScreen(
                storefrontsEnabled: false,
                permissionController: role,
                platformOffers: marketplace.controller));

    testWidgets('once the platform says it offers any',
        (WidgetTester tester) async {
      await openTheMenu(tester, await Marketplace().open());

      await tapOn(tester, find.text(theEntry));

      expect(find.byType(PlatformOffersScreen), findsOneWidget);
      expect(find.text('Winter ten'), findsOneWidget);
    });

    testWidgets('and not where discounts are not shared',
        (WidgetTester tester) async {
      await openTheMenu(tester, await Marketplace(isOffered: false).open());

      expect(find.text(theEntry), findsNothing);
      expect(find.text('Coupons'), findsOneWidget);
    });

    testWidgets('nor on a server from before them, which is met without a word',
        (WidgetTester tester) async {
      final Marketplace marketplace = await Marketplace().open();
      marketplace.refusesWith =
          const ScriptedAnswer.page('<h1>Not Found</h1>', status: 404);
      await openTheMenu(tester, marketplace);

      expect(find.text(theEntry), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('and only a role that manages promotions',
        (WidgetTester tester) async {
      await openTheMenu(tester, await Marketplace().open(),
          role: staffWhoMay(<String>['orders.view']));
      expect(find.text(theEntry), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await openTheMenu(tester, await Marketplace().open(),
          role: staffWhoMay(<String>['promotions.manage']));
      expect(find.text(theEntry), findsOneWidget);
    });
  });

  group('the coupons', () {
    tearDown(GetIt.instance.reset);

    Map<String, Object?> agreed() => anOffer(
        key: 'agreed',
        title: 'Five',
        code: 'AGREED5',
        state: 'agreed',
        shopPaysNow: true);

    testWidgets(
        'lead to them with how many wait, and say who pays for each now',
        (WidgetTester tester) async {
      final Marketplace marketplace =
          await Marketplace(offers: <Map<String, Object?>>[anOffer(), agreed()])
              .open();
      await show(
          tester, CouponListScreen(platformOffers: marketplace.controller));

      expect(find.text(theEntry), findsOneWidget);
      expect(find.text('Waiting for your answer'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(
          find.text('Your shop pays its part of the discount'), findsOneWidget);
      expect(
          find.text('The discount is paid by the platform'), findsNWidgets(2));
    });

    testWidgets('are as they were where discounts are not shared',
        (WidgetTester tester) async {
      final Marketplace marketplace =
          await Marketplace(isOffered: false).open();
      await show(
          tester, CouponListScreen(platformOffers: marketplace.controller));

      expect(find.text(theEntry), findsNothing);
      expect(find.text('The discount is paid by your shop'), findsOneWidget);
      expect(
          find.text('The discount is paid by the platform'), findsNWidgets(2));
    });

    testWidgets('do not lead there for a role that may not answer',
        (WidgetTester tester) async {
      GetIt.instance.registerSingleton<SellerPermissionController>(
          staffWhoMay(<String>['orders.view']));
      final Marketplace marketplace = await Marketplace().open();
      await show(
          tester, CouponListScreen(platformOffers: marketplace.controller));

      expect(find.text(theEntry), findsNothing);
    });
  });

  testWidgets('the earning of an order says who paid for each of its discounts',
      (WidgetTester tester) async {
    await show(
        tester,
        const Scaffold(
            body: SingleChildScrollView(child: OrderEarningWidget())));

    String valueOf(String name, {int at = 0}) {
      final Finder row = find
          .ancestor(
              of: find.text(name).at(at),
              matching: find.byType(LavkooFactWidget))
          .first;

      final Text value = tester
          .widgetList<Text>(
              find.descendant(of: row, matching: find.byType(Text)))
          .last;

      return value.data ?? value.textSpan!.toPlainText();
    }

    expect(
        <String>[
          valueOf('Discount of a set'),
          valueOf('Paid by the platform'),
          valueOf('Paid by your shop'),
          valueOf('Coupon Discount'),
          valueOf('Paid by the platform', at: 1),
        ].map((String amount) => amount.replaceAll(RegExp(r'[^0-9.]'), '')),
        <String>['20.00', '12.00', '8.00', '15.00', '15.00']);
    expect(find.text('Paid by your shop'), findsOneWidget,
        reason: 'the shop paid nothing of the coupon');
    expect(find.textContaining('The platform’s part of a discount'),
        findsOneWidget);
  });

  group('every page fits', () {
    const Map<String, Size> phones = <String, Size>{
      'a narrow phone': MarketHarness.narrowPhone,
      'a common phone': MarketHarness.phone,
      'a wide one': Size(900, 1000),
    };

    for (final MapEntry<String, Size> phone in phones.entries) {
      for (final Locale locale in <Locale>[
        MarketHarness.english,
        MarketHarness.arabic
      ]) {
        for (final bool isDark in <bool>[false, true]) {
          testWidgets(
              '${phone.key}, ${locale.languageCode}, ${isDark ? 'dark' : 'light'}',
              (WidgetTester tester) async {
            final Marketplace marketplace = await Marketplace(
              offers: <Map<String, Object?>>[
                anOffer(),
                aSet(),
                anOffer(
                    key: 'c',
                    state: 'refused',
                    answered: aPerson(by: 'Hala', type: 'seller_staff'))
              ],
              agreedBeforehand: theBounds(),
            ).open();
            marketplace.decisions = <Map<String, Object?>>[
              aDecision(1, source: 'standing'),
              aDecision(2, decision: 'refused'),
              aDecision(3, source: 'set', decision: 'ended'),
            ];
            unawaited(marketplace.controller.load());
            await letItAnswer(tester);
            final Map<String, Widget> pages = <String, Widget>{
              'offers': PlatformOffersScreen(
                  controller: marketplace.controller,
                  permissionController:
                      SellerPermissionController(enabled: true)),
              'history': PlatformOffersHistoryScreen(
                  controller: marketplace.controller),
              'bounds': Scaffold(
                  body: AgreeBeforehandSheetWidget(
                      controller: marketplace.controller,
                      agreed: marketplace.controller.offers!.agreedBeforehand)),
              'coupons':
                  CouponListScreen(platformOffers: marketplace.controller),
              'earning': const Scaffold(
                  body: SingleChildScrollView(child: OrderEarningWidget())),
            };

            for (final MapEntry<String, Widget> page in pages.entries) {
              // Drawn whole first, then on the phone's own height: a part of a list that is never laid out cannot say it does not fit.
              for (final double height in <double>[4000, phone.value.height]) {
                await tester.pumpWidget(const SizedBox());
                await show(tester, page.value,
                    size: Size(phone.value.width, height),
                    locale: locale,
                    isDark: isDark);
                expect(tester.takeException(), isNull,
                    reason: '${page.key} at $height');
              }
            }
          });
        }
      }
    }
  });
}
