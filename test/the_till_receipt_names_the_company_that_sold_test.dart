import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/invoice_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'market_money/support/money_store.dart';
import 'pos_scan/support/harness.dart';

const int _orderId = 100123;

/// `GET /api/v3/seller/pos/get-invoice` for a counter sale of two at 30. The two keys that name the company are added by the test that needs them, in
/// the shape `TheTillsReceiptNamesTheCompanyAndItsNumberTest` of the server holds; a shop with the switches off sends neither.
Map<String, dynamic> _sale(
        [Map<String, dynamic> alsoTold = const <String, dynamic>{}]) =>
    <String, dynamic>{
      'order_amount': 60,
      'paid_amount': 60,
      'created_at': '2026-12-24T09:30:00.000000Z',
      'discount_amount': 0,
      'extra_discount': 0,
      'extra_discount_type': 'amount',
      'payment_method': 'cash',
      'total_tax_amount': 0,
      'details': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'qty': 2,
          'price': 30,
          'tax': 0,
          'discount': 0,
          'variant': '',
          'tax_model': 'exclude',
          'product_details': <String, dynamic>{
            'name': 'Vitamin C',
            'product_type': 'physical',
            'unit_price': 30,
            'discount': 0,
            'tax_model': 'exclude'
          },
        },
      ],
      ...alsoTold,
    };

const Map<String, dynamic> _theNumber = <String, dynamic>{
  'invoice_number': 'KW-000001'
};

const Map<String, dynamic> _theCompany = <String, dynamic>{
  'invoice_issuer': <Map<String, dynamic>>[
    <String, dynamic>{'label': null, 'value': 'Company of Kuwait'},
    <String, dynamic>{'label': null, 'value': 'Head office, Kuwait City'},
    <String, dynamic>{
      'label': 'Commercial registration number',
      'value': 'CR-77'
    },
  ],
};

const List<String> _theCompanysLines = <String>[
  'Company of Kuwait',
  'Head office, Kuwait City',
  'Commercial registration number : CR-77'
];

class _Till implements CartServiceInterface {
  _Till(this.answer);

  final Map<String, dynamic> answer;

  @override
  Future<dynamic> getInvoiceData(int? orderId) async =>
      ApiResponse.withSuccess(Response<dynamic>(
          requestOptions: RequestOptions(path: '/get-invoice'),
          statusCode: 200,
          data: answer));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _TheShop implements ShopServiceInterface {
  @override
  Future<dynamic> getShop() async => ApiResponse.withSuccess(Response<dynamic>(
          requestOptions: RequestOptions(path: '/shop'),
          statusCode: 200,
          data: <String, dynamic>{
            'id': 1,
            'name': 'The counter shop',
            'contact': '+96550000000',
            'rating': 0
          }));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// GCC-13 (D1-03) in the seller app: the paper a customer leaves the counter with says which legal company sold the goods and under which number,
/// as the receipt the panel prints of the same sale does.
///
/// The server tells the app both, and only when the platform records a company with its orders and numbers its invoices; both ship switched off, and the
/// receipt is then what it was. The screen and the paper are two widgets, so each is read.
///
///   flutter test test/the_till_receipt_names_the_company_that_sold_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<SingleChildWidget>> providersFor(
      Map<String, dynamic> answer) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    return <SingleChildWidget>[
      ChangeNotifierProvider<ThemeController>.value(
          value: ThemeController(
              sharedPreferences: await SharedPreferences.getInstance())),
      ChangeNotifierProvider<SplashController>.value(
          value: await loadedSplashController(
              config: moneyStoreConfig(
                  currencyModel: 'single_currency',
                  symbolPosition: 'left',
                  decimals: 2,
                  currencies: <Map<String, dynamic>>[
                    moneyStoreCurrency(1, 'KD', 'KWD', 1)
                  ]),
              shownCurrencyCode: 'KWD')),
      ChangeNotifierProvider<CartController>.value(
          value: CartController(cartServiceInterface: _Till(answer))),
      ChangeNotifierProvider<ShopController>.value(
          value: ShopController(shopServiceInterface: _TheShop())),
    ];
  }

  /// What a person reads on the receipt the app shows, from the name of the shop down.
  Future<List<String>> onTheScreen(
      WidgetTester tester, Map<String, dynamic> answer,
      {Locale locale = PosScanHarness.english}) async {
    PosScanHarness.useScreen(tester, const Size(600, 1600));
    await tester.pumpWidget(await PosScanHarness.app(tester,
        home: const InVoiceScreen(orderId: _orderId),
        providers: await providersFor(answer),
        locale: locale));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    return PosScanHarness.texts(tester)
        .skipWhile((String text) => text != 'The counter shop')
        .toList();
  }

  /// What a person reads on the paper the app prints, which is a picture of this widget.
  Future<List<String>> onThePaper(
      WidgetTester tester, Map<String, dynamic> answer) async {
    PosScanHarness.useScreen(tester, const Size(600, 1600));
    await tester.pumpWidget(await PosScanHarness.app(tester,
        home: Scaffold(
            body: InvoiceDialogWidget(
                shopModel: ShopModel(
                    name: 'The counter shop', contact: '+96550000000'),
                orderId: _orderId,
                invoice: InvoiceModel.fromJson(answer),
                discountProduct: 0,
                couponDiscountProduct: 0,
                extraDiscountAmount: 0,
                tax: 0,
                subTotal: 60,
                total: 60,
                screenshotController: ScreenshotController())),
        providers: await providersFor(answer)));

    return PosScanHarness.texts(tester);
  }

  testWidgets(
      'the screen names the company under the shop and its number under the number of the order',
      (WidgetTester tester) async {
    final List<String> read = await onTheScreen(
        tester, _sale(<String, dynamic>{..._theCompany, ..._theNumber}));

    expect(read.take(8), <String>[
      'The counter shop',
      'Phone : +96550000000',
      ..._theCompanysLines,
      'ORDER ID # 100123',
      'Payment Method',
      'Invoice number : KW-000001',
    ]);
  });

  testWidgets('and so does the paper', (WidgetTester tester) async {
    final List<String> read = await onThePaper(
        tester, _sale(<String, dynamic>{..._theCompany, ..._theNumber}));

    expect(read.take(8), <String>[
      'The counter shop',
      '+96550000000',
      ..._theCompanysLines,
      'ORDER ID#100123',
      'Payment Method',
      'Invoice number : KW-000001',
    ]);
  });

  testWidgets('a seller who reads Arabic reads the number in Arabic',
      (WidgetTester tester) async {
    expect(
        await onTheScreen(tester, _sale(_theNumber),
            locale: PosScanHarness.arabic),
        containsAll(
            <String>['رقم الطلب # 100123', 'رقم الفاتورة : KW-000001']));
  });

  testWidgets(
      'a company that numbers no invoice yet is named, and the order keeps the name it had',
      (WidgetTester tester) async {
    final List<String> read = await onTheScreen(tester, _sale(_theCompany));

    expect(read,
        containsAllInOrder(<String>[..._theCompanysLines, 'INVOICE # 100123']));
    expect(
        read.where((String text) => text.contains('Invoice number')), isEmpty);
  });

  testWidgets(
      'a shop with the switches off prints the receipt it always printed',
      (WidgetTester tester) async {
    final List<String> screen = await onTheScreen(tester, _sale());
    final List<String> paper = await onThePaper(tester, _sale());

    expect(screen.take(4), <String>[
      'The counter shop',
      'Phone : +96550000000',
      'INVOICE # 100123',
      'Payment Method',
    ]);
    expect(paper.take(4), <String>[
      'The counter shop',
      '+96550000000',
      'INVOICE#100123',
      'Payment Method',
    ]);
    expect(
        <String>[...screen, ...paper]
            .where((String text) => text.contains('Invoice number')),
        isEmpty);
  });

  testWidgets('change of less than one is written as it was given back',
      (WidgetTester tester) async {
    final List<String> read = await onTheScreen(
        tester, _sale(<String, dynamic>{'paid_amount': 60.75}));

    expect(read[read.indexOf('Change Amount') + 1], contains('0.75'));
  });
}
