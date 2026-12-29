import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_calendar_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/services/splash_service_interface.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/home_country.dart';

import 'market_selector/support/market_support.dart' show controllerOn;
import 'support/a_page_with_words.dart';

const List<String> _ofTheGulf = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const List<String> _ofTheLevant = <String>[
  'كانون الثاني',
  'شباط',
  'آذار',
  'نيسان',
  'أيار',
  'حزيران',
  'تموز',
  'آب',
  'أيلول',
  'تشرين الأول',
  'تشرين الثاني',
  'كانون الأول',
];

/// One order, of the 26th of December 2020.
class _Orders implements OrderServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(answered(<String, Object>{
        'total_size': 1,
        'limit': 10,
        'offset': 1,
        'orders': <Map<String, Object>>[
          <String, Object>{
            'id': 7,
            'order_status': 'delivered',
            'payment_status': 'paid',
            'payment_method': 'cash_on_delivery',
            'order_amount': 10,
            'created_at': '2020-12-26T10:00:00.000000Z',
          },
        ],
      }));
}

class _NoSettingsAsked extends Fake implements SplashServiceInterface {}

class _Settings extends SplashController {
  _Settings() : super(serviceInterface: _NoSettingsAsked());

  static final CurrencyList _money =
      CurrencyList(id: 1, code: 'IQD', symbol: 'IQD', exchangeRate: 1);

  @override
  ConfigModel? get configModel => ConfigModel();

  @override
  CurrencyList? get myCurrency => _money;

  @override
  CurrencyList? get usdCurrency => _money;
}

/// Iraq and the countries of the Levant say كانون الأول where the Gulf says ديسمبر, and one seller may work in both.
void main() {
  tearDown(() async {
    StorefrontConfig.openWith(sellsInSeveralCountries: null);
    await GetIt.instance.reset();
  });

  Future<SharedPreferences> beIn(String home, {String? market}) async {
    final HomeCountry before = HomeCountry.current;
    HomeCountry.current =
        HomeCountry(code: home, currency: 'XXX', dialCode: '+0');
    addTearDown(() => HomeCountry.current = before);
    StorefrontConfig.openWith(sellsInSeveralCountries: market != null);
    SharedPreferences.setMockInitialValues(<String, Object>{
      if (market != null) AppConstants.storefrontCountry: market,
    });
    final SharedPreferences preferences = await SharedPreferences.getInstance();

    return GetIt.instance.registerSingleton<SharedPreferences>(preferences);
  }

  Future<BuildContext> openAPage(WidgetTester tester,
      {String language = 'ar'}) async {
    const Widget page = SizedBox();
    await openWithWords(tester, const Scaffold(body: page),
        locale: Locale(language, 'SA'));

    return tester.element(find.byWidget(page));
  }

  List<String> theYear(BuildContext page) => <String>[
        for (int month = 1; month <= 12; month++)
          DayNames.month(page, DateTime(2020, month)),
      ];

  for (final (List<String> countries, List<String> names)
      in <(List<String>, List<String>)>[
    (<String>['SA', 'AE', 'KW', 'BH', 'OM', 'QA', 'EG'], _ofTheGulf),
    (<String>['IQ', 'SY', 'LB', 'JO', 'PS'], _ofTheLevant),
  ]) {
    for (final String country in countries) {
      testWidgets('a shop of $country names its months as $country does',
          (WidgetTester tester) async {
        await beIn(country);
        final BuildContext page = await openAPage(tester);

        expect(theYear(page), <Matcher>[
          for (final String name in names) startsWith(name),
        ]);
        expect(DayNames.ofTheServer(page, '7 Dec'), '7 ${names.last}');
        expect(DateConverter.formatTimeDateShort(DateTime(2020, 12, 26)),
            contains(names.last));
        expect(
            MaterialLocalizations.of(page).formatMonthYear(DateTime(2020, 12)),
            startsWith(names.last));
      });
    }
  }

  testWidgets('English has one name for a month in every country',
      (WidgetTester tester) async {
    await beIn('IQ');
    final BuildContext page = await openAPage(tester, language: 'en');

    expect(theYear(page).last, 'December 2020');
  });

  testWidgets('a seller reads the names of the market they work in',
      (WidgetTester tester) async {
    await beIn('IQ', market: 'SA');
    final BuildContext page = await openAPage(tester);
    expect(theYear(page).last, startsWith('ديسمبر'));

    StorefrontConfig.openWith(sellsInSeveralCountries: false);
    expect(theYear(page).last, startsWith('كانون الأول'));
  });

  testWidgets('the calendar of the app goes by the same names',
      (WidgetTester tester) async {
    await beIn('SY');
    await openWithWords(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: LavkooCalendarWidget(
              first: DateTime(2020),
              last: DateTime(2020, 12, 31),
              from: DateTime(2020, 12, 26),
              to: null,
              isSpan: false,
              onChosen: (_, __) {},
            ),
          ),
        ));
    expect(find.textContaining('كانون الأول'), findsOneWidget);

    await tester.tap(find.textContaining('كانون الأول'));
    await tester.pumpAndSettle();
    expect(find.text('تشرين الثاني'), findsOneWidget);
    expect(find.textContaining('نوفمبر'), findsNothing);
  });

  testWidgets('the list of the orders in Iraq says كانون الأول',
      (WidgetTester tester) async {
    final SharedPreferences preferences = await beIn('IQ');
    GetIt.instance
        .registerSingleton<SellerMarketController>(controllerOn(preferences));
    final OrderController orders =
        OrderController(orderServiceInterface: _Orders());
    await orders.getOrderList(null, 1, 'all', null);
    await openWithWords(tester, const OrderScreen(),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SplashController>(create: (_) => _Settings()),
          ChangeNotifierProvider<OrderController>.value(value: orders),
        ]);

    expect(find.text('26 كانون الأول 2020'), findsOneWidget);
    expect(find.textContaining('ديسمبر'), findsNothing);
  });

  test('the app itself takes its words from where the months are named', () {
    final String app = File('lib/main.dart').readAsStringSync();

    expect(app, contains('NamesOfTheMonths.delegate'));
    expect(app, isNot(contains('GlobalMaterialLocalizations')));
  });
}
