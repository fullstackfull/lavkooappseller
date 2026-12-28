import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearnace_sale_product_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/services/clearance_sale_service_interface.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/screens/clearance_search_product_screen.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_add_list_item.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_distount_text_field_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_update_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_search_suggestion_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'support/money_store.dart';

/// The two keys a server that knows the money of a product puts beside its amounts.
typedef _Unit = Map<String, dynamic>;

const _Unit _dinars = <String, dynamic>{
  'currency': 'KWD',
  'currency_decimals': 3
};

/// What the same server says of a product the platform's own settings price.
const _Unit _platformMoney = <String, dynamic>{
  'currency': null,
  'currency_decimals': null
};

/// What a server that has not learnt the two keys says.
const _Unit _nothing = <String, dynamic>{};

/// A product sold at [price], or in the sizes of [sizes] at the price each has.
Map<String, dynamic> _product(int id, String name, num price,
        {_Unit unit = _nothing,
        List<num> sizes = const <num>[],
        num? takenOff}) =>
    <String, dynamic>{
      'id': id,
      'name': name,
      'product_type': 'physical',
      'unit_price': price,
      'purchase_price': 1,
      'discount': 0,
      'discount_type': 'flat',
      'current_stock': 9,
      'variation': <Map<String, dynamic>>[
        for (final num size in sizes)
          <String, dynamic>{
            'type': 'S$size',
            'price': size,
            'sku': 's',
            'qty': 3
          },
      ],
      if (takenOff != null)
        'clearance_sale': <String, dynamic>{
          'product_id': id,
          'discount_type': 'flat',
          'discount_amount': takenOff,
          'is_active': 1,
        },
      ...unit,
    };

/// A row of the clearance list: [takenOff] off the price of a product.
Map<String, dynamic> _row(int id, String name, num price, num takenOff,
        {_Unit unit = _nothing, List<num> sizes = const <num>[]}) =>
    <String, dynamic>{
      'id': id,
      'added_by': 'vendor',
      'product_id': id,
      'is_active': 1,
      'discount_type': 'flat',
      'discount_amount': takenOff,
      ...unit,
      'product': _product(id, name, price,
          unit: unit, sizes: sizes, takenOff: takenOff),
    };

/// The clearance pages of the API: what they answer, and what the app asked them to store.
class _ClearanceApi implements ClearanceSaleServiceInterface {
  _ClearanceApi(
      {this.rows = const <Map<String, dynamic>>[],
      this.shelf = const <Map<String, dynamic>>[]});

  final List<Map<String, dynamic>> rows;
  final List<Map<String, dynamic>> shelf;
  final List<Map<String, dynamic>> changed = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> added = <Map<String, dynamic>>[];

  static ApiResponse _answer(Object data) =>
      ApiResponse.withSuccess(Response<dynamic>(
          requestOptions: RequestOptions(path: '/clearance'),
          statusCode: 200,
          data: data));

  static Map<String, dynamic> _page(List<Map<String, dynamic>> products) =>
      <String, dynamic>{
        'total_size': products.length,
        'limit': 10,
        'offset': 1,
        'products': products
      };

  @override
  Future<dynamic> getClearanceSaleProductList(int offset) async =>
      _answer(_page(rows));

  @override
  Future<dynamic> getSellerProductList(String sellerId, int offset,
          String languageCode, String search) async =>
      _answer(_page(<Map<String, dynamic>>[
        for (final Map<String, dynamic> product in shelf)
          if ('${product['name']}'.contains(search)) product,
      ]));

  @override
  Future<dynamic> getConfigData() async => _answer(<String, dynamic>{
        'id': 1,
        'is_active': 1,
        'discount_type': 'product_wise',
        'discount_amount': 0,
        'offer_active_time': 'always'
      });

  @override
  Future<dynamic> updateClearanceSaleProductDiscount(
      Map<String, dynamic> data) async {
    changed.add(data);
    return _answer(<String, dynamic>{'message': 'changed'});
  }

  @override
  Future<dynamic> clearanceSaleProductAdd(Map<String, dynamic> data) async {
    added.add(data);
    return _answer(<String, dynamic>{'message': 'added'});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _UnreachedProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// A shop with its amounts in dollars that shows them in riyals, at 3.75 to the dollar.
final Map<String, dynamic> _shop = moneyStoreConfig(
  currencyModel: 'multi_currency',
  symbolPosition: 'left',
  decimals: 2,
  currencies: <Map<String, dynamic>>[
    moneyStoreCurrency(1, r'$', 'USD', 1),
    moneyStoreCurrency(2, 'SR', 'SAR', 3.75)
  ],
);

/// The markets a phone can work in, All Markets among them. None of them may change the money a product is sold in.
const List<MarketScope?> _markets = <MarketScope?>[
  null,
  MarketScope.saudiArabia,
  MarketScope.kuwait,
  MarketScope.bahrain
];

/// A phone that works in [market] and stands on the list of the products on clearance, with the answers of [api] read by the real controller.
Future<ClearanceSaleController> _open(WidgetTester tester, _ClearanceApi api,
    {MarketScope? market}) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  MarketMoney.lookUpWith(
      market == null ? null : () => MarketMoney.forScope(market));
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final SplashController splash =
      await loadedSplashController(config: _shop, shownCurrencyCode: 'SAR');
  final ClearanceSaleController clearance =
      ClearanceSaleController(chatServiceInterface: api);
  await clearance.getClearanceConfigData();

  await tester.pumpWidget(
    MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<SplashController>.value(value: splash),
        ChangeNotifierProvider<ClearanceSaleController>.value(value: clearance),
        ChangeNotifierProvider<ThemeController>.value(
            value: ThemeController(sharedPreferences: preferences)),
        ChangeNotifierProvider<ProfileController>.value(
            value: ProfileController(
                profileServiceInterface: _UnreachedProfileService())),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        home: Scaffold(
          body: ListView(children: <Widget>[
            for (final (int index, Products products)
                in clearance.clearanceSaleProductModel!.products!.indexed)
              ClearanceProductWidget(products: products, index: index),
          ]),
        ),
      ),
    ),
  );
  await _settle(tester);

  return clearance;
}

/// The placeholder of a product's picture has a timer of its own, so the frames are pumped rather than waited out.
Future<void> _settle(WidgetTester tester) async {
  for (int frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _rowOf(String name) => find.ancestor(
    of: find.text(name), matching: find.byType(ClearanceProductWidget));

/// What [text] says; an amount is drawn in parts, its currency smaller than its figure.
String _wordsOf(Text text) => text.data ?? text.textSpan!.toPlainText();

/// Every amount of money written in [part], in the order it stands there.
List<String> _amountsIn(Finder part) => find
    .descendant(of: part, matching: find.byType(Text))
    .evaluate()
    .map((Element element) => _wordsOf(element.widget as Text))
    .where((String text) => RegExp(r'^(SR|[A-Z]{3} )[\d,.]+$').hasMatch(text))
    .toList();

/// Opens the window that changes the discount of [name], from the menu of its row.
Future<void> _openTheWindowOf(WidgetTester tester, String name) async {
  await tester.tap(find.descendant(
      of: _rowOf(name), matching: find.byIcon(Icons.more_vert)));
  await _settle(tester);
  await tester.tap(find.text('edit_discount'));
  await _settle(tester);
}

final Finder _window = find.byType(ClearanceProductUpdateWidget);

final Finder _field = find.byType(ClearanceProductDiscountTextFieldWidget);

String _typedIn(WidgetTester tester) =>
    tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text;

/// The unit beside the box of a discount: the text that shares a row with the arrow of its menu.
String _unitOf(WidgetTester tester, Finder field) {
  final Finder arrow = find.descendant(
      of: field, matching: find.byIcon(Icons.keyboard_arrow_down_sharp));
  final Finder row = find.ancestor(of: arrow, matching: find.byType(Row)).first;

  return tester
      .widget<Text>(find.descendant(of: row, matching: find.byType(Text)))
      .data!;
}

/// Types [amount] in the window and asks for the change.
Future<void> _changeTo(WidgetTester tester, String amount) async {
  await tester.enterText(find.byType(TextFormField), amount);
  await tester.tap(find.text('update'));
  await _settle(tester);
}

/// A discount of a fixed amount comes off ONE product, so its unit is the currency that product is sold in. The server names it beside the amount, and the
/// list, the window that changes a discount and the screen that adds products write, prefill and judge the amount in it, whichever market the phone works in.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel toastChannel =
      MethodChannel('PonnamKarthik/fluttertoast');
  final List<String> toasts = <String>[];

  setUp(() {
    toasts.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, (MethodCall call) async {
      if (call.method == 'showToast') {
        toasts.add((call.arguments as Map<Object?, Object?>)['msg']! as String);
      }
      return true;
    });
  });

  tearDown(() {
    MarketMoney.lookUpWith(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  group('the list of the products on clearance', () {
    for (final MarketScope? market in _markets) {
      testWidgets(
          'writes each row in the money of its own product, on a phone that works in ${market ?? 'no market'}',
          (WidgetTester tester) async {
        await _open(
          tester,
          _ClearanceApi(rows: <Map<String, dynamic>>[
            _row(1, 'Cream of Kuwait', 7.5, 2.5, unit: _dinars),
            _row(2, 'Cream of Riyadh', 20, 2, unit: _platformMoney),
          ]),
          market: market,
        );

        expect(_amountsIn(_rowOf('Cream of Kuwait')),
            <String>['KWD 5.000', 'KWD 7.500', 'KWD 2.500']);
        expect(_amountsIn(_rowOf('Cream of Riyadh')),
            <String>['SR67.50', 'SR75.00', 'SR7.50']);
      });
    }

    testWidgets(
        'writes what a server that does not name the unit answers as it always did, in the money the phone works in',
        (WidgetTester tester) async {
      _ClearanceApi older() => _ClearanceApi(rows: <Map<String, dynamic>>[
            _row(1, 'Cream of Kuwait', 7.5, 2.5),
          ]);

      await _open(tester, older(), market: MarketScope.kuwait);
      expect(_amountsIn(_rowOf('Cream of Kuwait')),
          <String>['KWD 5.000', 'KWD 7.500', 'KWD 2.500']);

      await _open(tester, older());
      expect(_amountsIn(_rowOf('Cream of Kuwait')),
          <String>['SR18.75', 'SR28.13', 'SR9.38']);
    });
  });

  group('the window that changes a discount', () {
    for (final MarketScope? market in _markets) {
      testWidgets(
          'is filled in, labelled and sent in the money of the product, on a phone that works in ${market ?? 'no market'}',
          (WidgetTester tester) async {
        final _ClearanceApi api = _ClearanceApi(rows: <Map<String, dynamic>>[
          _row(1, 'Cream of Kuwait', 7.5, 2.5, unit: _dinars),
          _row(2, 'Cream of Riyadh', 20, 2, unit: _platformMoney),
        ]);
        await _open(tester, api, market: market);

        await _openTheWindowOf(tester, 'Cream of Kuwait');
        expect(_amountsIn(_window), <String>['KWD 5.000', 'KWD 7.500']);
        expect(_unitOf(tester, _field), 'KWD');
        expect(_typedIn(tester), '2.500');
        await _changeTo(tester, '3.125');

        await _openTheWindowOf(tester, 'Cream of Riyadh');
        expect(_amountsIn(_window), <String>['SR67.50', 'SR75.00']);
        expect(_unitOf(tester, _field), 'SR');
        expect(_typedIn(tester), '7.50');
        await _changeTo(tester, '11.25');

        expect(api.changed, <Map<String, dynamic>>[
          <String, dynamic>{
            'product_id': 1,
            'discount_amount': '3.125',
            'discount_type': 'flat',
            'currency': 'KWD'
          },
          <String, dynamic>{
            'product_id': 2,
            'discount_amount': '11.25',
            'discount_type': 'flat'
          },
        ]);
        expect(toasts, isEmpty);
      });
    }

    testWidgets(
        'sends a percentage in no currency, and names the unit of the product again when it becomes an amount',
        (WidgetTester tester) async {
      final Map<String, dynamic> inPercent =
          _row(1, 'Cream of Kuwait', 7.5, 10, unit: _dinars)
            ..['discount_type'] = 'percentage';
      final _ClearanceApi api =
          _ClearanceApi(rows: <Map<String, dynamic>>[inPercent]);
      await _open(tester, api);

      await _openTheWindowOf(tester, 'Cream of Kuwait');
      expect(_unitOf(tester, _field), '%');

      await _changeTo(tester, '15');
      expect(
          api.changed.single,
          <String, dynamic>{
            'product_id': 1,
            'discount_amount': '15',
            'discount_type': 'percentage'
          },
          reason: 'a percentage is in no currency');
      await _openTheWindowOf(tester, 'Cream of Kuwait');

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_sharp));
      await _settle(tester);
      await tester.tap(find.text('KWD').last);
      await _settle(tester);

      expect(_unitOf(tester, _field), 'KWD');
    });

    testWidgets(
        'takes a discount up to the price of the product and refuses one above it, in the money of the product',
        (WidgetTester tester) async {
      final _ClearanceApi api = _ClearanceApi(rows: <Map<String, dynamic>>[
        _row(1, 'Cream of Kuwait', 7.5, 2.5, unit: _dinars),
        _row(2, 'Cream of Riyadh', 20, 2, unit: _platformMoney),
      ]);
      await _open(tester, api);

      for (final (String name, String tooMuch, String all) in _wholePrices) {
        api.changed.clear();
        toasts.clear();
        await _openTheWindowOf(tester, name);

        await _changeTo(tester, tooMuch);
        expect(api.changed, isEmpty, reason: '$tooMuch off $name');
        expect(toasts,
            <String>['discount_amount_cannot_grater_then_product_price'],
            reason: '$tooMuch off $name');

        await _changeTo(tester, all);
        expect(api.changed.single['discount_amount'], all, reason: name);
      }
    });

    testWidgets(
        'reads the cheapest size of a product sold in sizes, in the money of the product',
        (WidgetTester tester) async {
      final _ClearanceApi api = _ClearanceApi(rows: <Map<String, dynamic>>[
        _row(1, 'Cream of Kuwait', 7.5, 2.5,
            unit: _dinars, sizes: <num>[9, 6.25]),
        _row(2, 'Cream of Riyadh', 20, 2,
            unit: _platformMoney, sizes: <num>[24, 16]),
      ]);
      await _open(tester, api);

      for (final (String name, String tooMuch, String all, String less)
          in _cheapestSizes) {
        api.changed.clear();
        toasts.clear();
        await _openTheWindowOf(tester, name);

        await _changeTo(tester, tooMuch);
        expect(api.changed, isEmpty, reason: '$tooMuch off $name');
        expect(toasts,
            <String>['discount_amount_cannot_grater_then_product_price'],
            reason: '$tooMuch off $name');

        await _changeTo(tester, all);
        expect(api.changed.single['discount_amount'], all, reason: name);

        await _openTheWindowOf(tester, name);
        await _changeTo(tester, less);
        expect(api.changed.last['discount_amount'], less, reason: name);
      }
    });
  });

  group('the screen that adds products', () {
    for (final MarketScope? market in _markets) {
      testWidgets(
          'offers, labels, judges and sends each product in its own money, on a phone that works in ${market ?? 'no market'}',
          (WidgetTester tester) async {
        final _ClearanceApi api = _ClearanceApi(shelf: <Map<String, dynamic>>[
          _product(1, 'Cream of Kuwait', 7.5, unit: _dinars),
          _product(2, 'Cream of Riyadh', 20,
              unit: _platformMoney, sizes: <num>[24, 16]),
        ]);
        await _open(tester, api, market: market);
        navigatorKey.currentState!.push(MaterialPageRoute<void>(
            builder: (_) => const ClearanceSearchProductScreen()));
        await _settle(tester);

        for (final (String name, String price) in <(String, String)>[
          ('Cream of Kuwait', 'KWD 7.500'),
          ('Cream of Riyadh', 'SR75.00')
        ]) {
          await tester.enterText(find.byType(TextFormField).first, name);
          await _settle(tester);
          expect(_amountsIn(find.byType(SearchSuggestion)), <String>[price]);
          await tester.tap(find.descendant(
              of: find.byType(SearchSuggestion), matching: find.text(price)));
          await _settle(tester);
          expect(_amountsIn(find.byType(ClearanceAddListItem).last),
              <String>[price]);
        }

        for (final (int index, String unit, String tooMuch, String all)
            in <(int, String, String, String)>[
          (0, 'KWD', '7.501', '7.5'),
          (1, 'SR', '60.01', '60'),
        ]) {
          final Finder item = find.byType(ClearanceAddListItem).at(index);
          final Finder box = find.descendant(of: item, matching: _field);
          await tester.tap(find.descendant(
              of: box, matching: find.byIcon(Icons.keyboard_arrow_down_sharp)));
          await _settle(tester);
          await tester.tap(find.text(unit).last);
          await _settle(tester);
          expect(_unitOf(tester, box), unit);

          final Finder refused = find.descendant(
              of: item,
              matching: find
                  .text('discount_amount_cannot_grater_then_product_price'));
          await tester.enterText(
              find.descendant(of: box, matching: find.byType(TextFormField)),
              tooMuch);
          await _settle(tester);
          expect(refused, findsOneWidget, reason: '$tooMuch $unit');
          await tester.enterText(
              find.descendant(of: box, matching: find.byType(TextFormField)),
              all);
          await _settle(tester);
          expect(refused, findsNothing, reason: '$all $unit');
        }

        await tester.tap(find.text('add_products'));
        await _settle(tester);

        expect(api.added.single['products'], <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'discount_amount': '7.5',
            'discount_type': 'flat',
            'currency': 'KWD'
          },
          <String, dynamic>{
            'id': 2,
            'discount_amount': '60',
            'discount_type': 'flat'
          },
        ]);
      });
    }
  });
}

/// A product, a discount one smallest coin above its price, and its whole price.
const List<(String, String, String)> _wholePrices = <(String, String, String)>[
  ('Cream of Kuwait', '7.501', '7.5'),
  ('Cream of Riyadh', '75.01', '75'),
];

/// A product sold in sizes, a discount one smallest coin above the cheapest of them, the whole price of that one, and less than it.
const List<(String, String, String, String)> _cheapestSizes =
    <(String, String, String, String)>[
  ('Cream of Kuwait', '6.251', '6.25', '1.5'),
  ('Cream of Riyadh', '60.01', '60', '15'),
];
