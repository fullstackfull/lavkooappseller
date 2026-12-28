import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/services/order_details_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/change_amount_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_payment_info_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/invoice_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/info_item_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'market_money/support/money_store.dart';
import 'pos_scan/support/harness.dart';

/// Every amount of the app is written with the decimals of its own currency, by one writer (F-045, the owner's decision of 2026-12-26).
///
///   flutter test test/every_amount_is_written_by_the_price_converter_test.dart
///
/// The two lists below are what was looked at: each entry says what the number is, so that a new one is looked at as well.
const Map<String, Map<String, String>> _written = <String, Map<String, String>>{
  'lib/features/seller_center/screens/scorecard_screen.dart': <String, String>{
    'amount': _count,
  },
  'lib/features/seller_center/widgets/standing_stage_widget.dart':
      <String, String>{'scorecard.ordersTotal': _count},
  'lib/features/seller_center/widgets/look_to_order_widget.dart':
      <String, String>{'amount': _count},
  'lib/features/seller_center/widgets/most_viewed_widget.dart':
      <String, String>{'amount': _count},
  'lib/features/seller_center/screens/analytics_screen.dart': <String, String>{
    'amount': _count,
  },
  'lib/features/platform_admin/screens/platform_admin_support_issues_screen.dart':
      <String, String>{'controller.supportIssuesTotal': _count},
  'lib/features/platform_admin/screens/platform_admin_coupons_screen.dart':
      <String, String>{'coupon.discount': _theServersText},
  'lib/features/platform_admin/widgets/platform_product_figures_page.dart':
      <String, String>{'amount': _theServersText},
  'lib/features/platform_admin/widgets/platform_coupon_form_page.dart':
      <String, String>{'discount': _theServersText},
  'lib/features/platform_admin/widgets/platform_market_card.dart':
      <String, String>{'orders.total': _count},
  'lib/features/platform_admin/widgets/platform_report_card.dart':
      <String, String>{'orders.total': _count},
  'lib/features/automation/widgets/automation_widgets.dart': <String, String>{
    'discount == discount.roundToDouble() ? discount.toInt() : discount':
        'a percentage, not money',
  },
  'lib/features/bulk_jobs/widgets/bulk_job_widgets.dart': <String, String>{
    'job.total': _count,
  },
  'lib/features/finance_control/widgets/price_floor_part_widget.dart':
      <String, String>{'widget.policy.minPrice?': _box},
  'lib/features/statement/widgets/statement_line_widget.dart': <String, String>{
    'amount': 'written by PriceConverter, after the sign the line gives it',
  },
  'lib/features/reports/screens/order_report_screen.dart': <String, String>{
    'report.total': _count,
  },
  'lib/features/reports/screens/product_report_screen.dart': <String, String>{
    'report.listedTotal': _count,
  },
  'lib/features/reports/widgets/report_end_widget.dart': <String, String>{
    'total': _count,
  },
  'lib/features/product_details/widgets/product_details_widget.dart':
      <String, String>{'discount.amount': 'a discount in per cent'},
  'lib/features/ai/controllers/ai_controller.dart': <String, String>{
    '_pricingModel?.data?.unitPrice': _box,
    '_pricingModel?.data?.discountAmount': _box,
    '_pricingModel?.data?.shippingCost': _box,
  },
  'lib/features/shop/screens/other_setup_screen.dart': <String, String>{
    'profileController.userInfoModel?.minimumOrderAmount?': _box,
    'profileController.userInfoModel?.freeOverDeliveryAmount?': _box,
  },
  'lib/features/shop/screens/shop_screen.dart': <String, String>{
    '.userInfoModel!.minimumOrderAmount': _box,
    '.userInfoModel!.freeOverDeliveryAmount': _box,
  },
  'lib/features/addProduct/controllers/variation_controller.dart':
      <String, String>{'gVariation.price': _box},
  'lib/features/addProduct/controllers/digital_product_controller.dart':
      <String, String>{'editProduct.digitalVariation![j].price': _box},
};

const String _count = 'a count, not money';
const String _theServersText =
    'a text the server wrote with the decimals of the market it names, beside the currency it names, or the same amount as it was typed over it';
const String _box =
    'a box that posts back what it holds: the figure as it is stored, so that a save that changes nothing changes nothing';

/// The files that give a number a count of decimals themselves, and what the number is.
const Map<String, (int, String)> _fixed = <String, (int, String)>{
  'lib/helper/price_converter.dart': (4, 'a count of reviews in short form'),
  'lib/helper/image_size_checker.dart': (4, 'the size of a file'),
  'lib/features/storefront/market_money.dart': (2, 'the writer itself'),
  'lib/common/basewidgets/product_widget.dart': (1, 'a rating'),
  'lib/common/basewidgets/media_fits/media_fits_text_widget.dart': (
    1,
    'the size of a file'
  ),
  'lib/features/control_tower/widgets/control_tower_widgets.dart': (
    1,
    'a change in per cent'
  ),
  'lib/features/seller_center/screens/scorecard_screen.dart': (
    2,
    'ratings and rates in per cent'
  ),
  'lib/features/seller_center/widgets/standing_stage_widget.dart': (
    1,
    'a rating'
  ),
  'lib/features/seller_center/screens/analytics_screen.dart': (
    1,
    'a rate in per cent'
  ),
  'lib/features/review/widgets/review_widget.dart': (1, 'a rating'),
  'lib/features/delivery_man/widgets/delivery_man_card_widget.dart': (
    2,
    'a rating and a count of orders'
  ),
  'lib/features/delivery_man/widgets/top_delivery_man_widget.dart': (
    2,
    'a rating and a count of orders'
  ),
  'lib/features/order_details/widgets/order_earning_widget.dart': (
    1,
    'a commission in per cent'
  ),
  'lib/features/order_details/widgets/order_sla_countdown_widget.dart': (
    2,
    'hours'
  ),
  'lib/features/order_details/widgets/show_on_map_dialog_widget.dart': (
    2,
    'a place on the map'
  ),
  'lib/features/order_edit/widgets/edit _product_bottomsheet.dart': (
    1,
    'a rating'
  ),
  'lib/features/home/widgets/well_rated_widget.dart': (1, 'a rating'),
  'lib/features/reports/widgets/sellers_podium_widget.dart': (
    2,
    'quantities of products'
  ),
  'lib/features/shop/widgets/shop_information_widget.dart': (
    2,
    'a rating and counts'
  ),
  'lib/features/product/widgets/top_most_product_card_widget.dart': (
    2,
    'a rating and a count of sales'
  ),
  'lib/features/reports/screens/product_report_screen.dart': (
    2,
    'quantities of products'
  ),
  'lib/features/action_center/widgets/action_center_widgets.dart': (
    4,
    'hours, a score and a stock'
  ),
  'lib/features/product_details/widgets/product_details_widget.dart': (
    1,
    'a tax in per cent'
  ),
  'lib/features/pos/widgets/product_variation_selection_dialog_widget.dart': (
    1,
    'a rating'
  ),
};

final RegExp _namesAnAmount = RegExp(
    r'(price|amount|balance|cost|discount|fee|charge|payable|refundable|earning|subtotal|total|due|paid|tax|commission)(min|max)?$',
    caseSensitive: false);

final RegExp _putIntoAText =
    RegExp(r'\$(?:\{((?:[^{}]|\{[^{}]*\})*)\}|([A-Za-z_]\w*))');

final RegExp _madeAText = RegExp(
    r'''([\w.!?\[\]]*(?:price|amount|balance|cost|discount|payable)\w*[!?]*)\.toString\(\)''',
    caseSensitive: false);

final RegExp _givenDecimals = RegExp(r'\btoStringAsFixed\b|\bNumberFormat\.');

const List<String> _writers = <String>[
  'PriceConverter.',
  'getTranslated(',
  'amountText(',
  'amountWithCurrency(',
];

/// The amounts [source] puts into a text, a box or a message without the writer of money.
Set<String> amountsWrittenAsTheyAre(String source) {
  final Set<String> found = <String>{};

  for (final String line in source.split('\n')) {
    if (line.trimLeft().startsWith('//')) {
      continue;
    }
    final Iterable<String> texts = <String>[
      for (final RegExpMatch match in _putIntoAText.allMatches(line))
        if (!line.substring(0, match.start).endsWith("tryParse('"))
          match.group(1) ?? match.group(2)!,
      if (line.contains(RegExp(r'Text\(|\.text\s*=|\btext:|SnackBar')))
        for (final RegExpMatch match in _madeAText.allMatches(line))
          match.group(1)!,
    ];
    for (final String expression in texts) {
      final String name = expression
          .split('??')
          .first
          .trim()
          .replaceAll(RegExp(r'\.(round|truncate|toInt|toString)\(\)$'), '')
          .replaceAll(RegExp(r'[!?]+$'), '');
      if (_namesAnAmount.hasMatch(name) && !_writers.any(expression.contains)) {
        found.add(expression.trim());
      }
    }
  }

  return found;
}

/// How often [source] gives a number a count of decimals itself.
int decimalsGivenBy(String source) => source
    .split('\n')
    .where((String line) => !line.trimLeft().startsWith('//'))
    .fold(
        0,
        (int total, String line) =>
            total + _givenDecimals.allMatches(line).length);

/// What a person reads: a screen, its widgets, and the controllers that fill its boxes.
bool _isRead(String path) =>
    path.contains('/screens/') ||
    path.contains('/widgets/') ||
    path.contains('/controllers/') ||
    path.startsWith('lib/common/');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<String, String> sources = <String, String>{
    for (final FileSystemEntity entity
        in Directory('lib').listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart'))
        entity.path: entity.readAsStringSync(),
  };

  group('the census', () {
    test('finds no amount but the ones that were looked at', () {
      expect(<String, Set<String>>{
        for (final MapEntry<String, String> source in sources.entries)
          if (_isRead(source.key))
            if (amountsWrittenAsTheyAre(source.value)
                case final Set<String> amounts when amounts.isNotEmpty)
              source.key: amounts,
      }, <String, Set<String>>{
        for (final MapEntry<String, Map<String, String>> file
            in _written.entries)
          file.key: file.value.keys.toSet(),
      },
          reason:
              'an amount of money is written by PriceConverter, with the decimals of its currency; anything else is listed above with what it is');
    });

    test('finds no count of decimals but the ones that were looked at', () {
      expect(<String, int>{
        for (final MapEntry<String, String> source in sources.entries)
          if (decimalsGivenBy(source.value) case final int uses when uses > 0)
            source.key: uses,
      }, <String, int>{
        for (final MapEntry<String, (int, String)> file in _fixed.entries)
          file.key: file.value.$1,
      },
          reason:
              'is the number an amount of money? Then PriceConverter writes it.');
    });

    test('sees an amount however it is put into a text', () {
      for (final String offender in <String>[
        r"Text('${order.orderAmount}')",
        r"Text('${order.orderAmount ?? 0} SAR')",
        r"Text('$total')",
        r"Text('$symbol $discountAmount')",
        r"Text('${coupon.discount!}')",
        r'Text(order.shippingCost.toString())',
        r'controller.text = order.shippingCost.toString();',
        r"text: 'KD ${wallet?.balance}',",
      ]) {
        expect(amountsWrittenAsTheyAre(offender), isNotEmpty, reason: offender);
      }
      expect(decimalsGivenBy(r"Text(amount.toStringAsFixed(2))"), 1);
      expect(decimalsGivenBy(r"NumberFormat.compact().format(amount)"), 1);
    });

    test('leaves alone what the writer wrote and what is no amount', () {
      for (final String line in <String>[
        r"Text('${PriceConverter.convertPrice(context, order.orderAmount)}')",
        r"Text('${getTranslated('amount', context)}')",
        r"PriceConverter.convertPrice(context, double.tryParse('${wallet?.balance}'))",
        r"// Text('${order.orderAmount}')",
        r"Text('${product.reviewsCount ?? 0}')",
      ]) {
        expect(amountsWrittenAsTheyAre(line), isEmpty, reason: line);
      }
    });
  });

  test(
      'a currency is written with its own decimals, whatever the server says of it',
      () {
    expect(<String, int>{
      for (final String code in <String>[
        'SAR', 'AED', 'QAR', 'EGP', 'SYP', 'KWD', 'BHD', 'OMR', 'JOD', 'JPY', //
      ])
        code: MarketScope.decimalsOfCurrency(code),
    }, <String, int>{
      'SAR': 2, 'AED': 2, 'QAR': 2, 'EGP': 2, 'SYP': 2, //
      'KWD': 3, 'BHD': 3, 'OMR': 3, 'JOD': 3, 'JPY': 0,
    });
  });

  /// A shop of one currency whose operator typed [typed] decimals, the number that used to be every currency's.
  Future<List<SingleChildWidget>> shopOf(String code,
      {int? typed,
      Map<String, dynamic> alsoTold = const <String, dynamic>{}}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    return <SingleChildWidget>[
      ChangeNotifierProvider<ThemeController>.value(
          value: ThemeController(
              sharedPreferences: await SharedPreferences.getInstance())),
      ChangeNotifierProvider<SplashController>.value(
          value: await loadedSplashController(config: <String, dynamic>{
        ...moneyStoreConfig(
            currencyModel: 'single_currency',
            symbolPosition: 'left',
            decimals: typed,
            currencies: <Map<String, dynamic>>[
              moneyStoreCurrency(1, code, code, 1)
            ]),
        ...alsoTold,
      }, shownCurrencyCode: code)),
    ];
  }

  Future<List<String>> read(WidgetTester tester, Widget part,
      List<SingleChildWidget> providers) async {
    PosScanHarness.useScreen(tester, const Size(600, 1600));
    await tester.pumpWidget(await PosScanHarness.app(tester,
        home: Scaffold(body: part), providers: providers));

    return PosScanHarness.texts(tester);
  }

  group('on the screen', () {
    for (final (String code, String earned, String price)
        in <(String, String, String)>[
      ('SAR', 'SAR 13.99', '13.99'),
      ('EGP', 'EGP 13.99', '13.99'),
      ('SYP', 'SYP 13.99', '13.99'),
      ('KWD', 'KWD 13.990', '13.990'),
    ]) {
      for (final int? typed in <int?>[null, 0, 2]) {
        testWidgets(
            'what the shop earned is $earned where the operator typed ${typed ?? 'nothing'}',
            (WidgetTester tester) async {
          final List<String> texts = await read(
              tester,
              InfoItemWidget(
                  seller:
                      ProfileInfoModel(wallet: Wallet(totalEarning: 13.99))),
              await shopOf(code, typed: typed));

          expect(texts, contains(earned));
        });
      }

      testWidgets('the receipt of the till writes $price in $code',
          (WidgetTester tester) async {
        final List<String> texts = await read(
            tester,
            InvoiceDialogWidget(
                shopModel: ShopModel(name: 'The counter shop'),
                orderId: 1,
                invoice: InvoiceModel.fromJson(const <String, dynamic>{
                  'order_amount': 13.99,
                  'created_at': '2026-12-24T09:30:00.000000Z',
                  'payment_method': 'cash',
                  'details': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'id': 1,
                      'qty': 1,
                      'price': 13.99,
                      'tax': 0,
                      'discount': 0,
                      'product_details': <String, dynamic>{
                        'name': 'Vitamin C',
                        'unit_price': 13.99,
                      },
                    },
                  ],
                }),
                discountProduct: 13.99,
                couponDiscountProduct: 13.99,
                extraDiscountAmount: 13.99,
                tax: 13.99,
                subTotal: 13.99,
                total: 13.99,
                screenshotController: ScreenshotController()),
            await shopOf(code, typed: 1));

        expect(texts.where((String text) => text.contains('13.9')).toSet(),
            everyElement(contains(price)));
        expect(texts.where((String text) => text.contains(price)).length,
            greaterThanOrEqualTo(7),
            reason:
                'the line, three discounts, the tax, the subtotal and the total');
      });
    }

    testWidgets('the change a customer asked for is in the money of the order',
        (WidgetTester tester) async {
      final List<String> texts = await read(
          tester,
          const ChangeAmountWidget(amount: 12.5, currency: 'KWD'),
          await shopOf('SAR', typed: 2));

      expect(texts.join(), contains('12.500 KWD'));
    });

    testWidgets('and stands at the head of the order as an amount',
        (WidgetTester tester) async {
      final List<String> texts = await read(
          tester, const OrderPaymentInfoWidget(total: 20), <SingleChildWidget>[
        ...await shopOf('SAR', typed: 2),
        ChangeNotifierProvider<OrderDetailsController>(
            create: (_) => _AnOrderThatAskedForChange()),
      ]);

      expect(texts.join(), contains('12.500 KWD'));
    });

    testWidgets('the decimals the server names for a currency are used',
        (WidgetTester tester) async {
      final List<String> texts = await read(
          tester,
          InfoItemWidget(
              seller: ProfileInfoModel(wallet: Wallet(totalEarning: 1250))),
          await shopOf('SYP', typed: 2, alsoTold: <String, dynamic>{
            'currency_decimals': <String, dynamic>{'SYP': 0},
          }));

      expect(texts, contains('SYP 1,250'));
    });
  });

  testWidgets('an amount typed in dinars keeps its third decimal',
      (WidgetTester tester) async {
    final TextEditingController typed = TextEditingController();
    addTearDown(typed.dispose);
    await read(
        tester,
        Builder(
            builder: (BuildContext context) => TextField(
                    controller: typed,
                    inputFormatters: <MoneyInputFormatter>[
                      MoneyInputFormatter(
                          decimals: PriceConverter.decimalsToType(context))
                    ])),
        await shopOf('KWD', typed: 2));

    await tester.enterText(find.byType(TextField), '1.255');

    expect(typed.text, '1.255');
  });
}

class _AnOrderThatAskedForChange extends OrderDetailsController {
  _AnOrderThatAskedForChange()
      : super(orderDetailsServiceInterface: _NoService());

  @override
  List<OrderDetailsModel> get orderDetails => <OrderDetailsModel>[
        OrderDetailsModel(
            order: Order(
                orderStatus: 'pending',
                orderType: 'default_type',
                createdAt: '2026-12-24T09:30:00.000000Z',
                bringCashAmount: 12.5,
                bringChangeAmountCurrency: 'KWD')),
      ];
}

class _NoService implements OrderDetailsServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
