import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/receipt_printer.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_print_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

import '../support/a_page_of_the_shop.dart';
import '../support/a_page_with_words.dart';

Map<String, dynamic> _aSale(
        [Map<String, Object?> more = const <String, Object?>{}]) =>
    <String, dynamic>{
      'order_amount': 104,
      'total_tax_amount': 15,
      'paid_amount': 150,
      'discount_amount': 5,
      'extra_discount': 5,
      'extra_discount_type': 'percent',
      'payment_method': 'cash',
      'currency_code': 'SAR',
      'created_at': '2026-12-27T14:46:19.000000Z',
      'details': <Object>[
        <String, Object?>{
          'qty': 2,
          'price': 60,
          'discount': 15,
          'variant': 'Rosewood',
          'product_details': <String, Object?>{'name': 'Velvet lipstick'},
        },
      ],
      ...more,
    };

/// The answer to a number no sale of the shop has.
final ApiResponse _nothing = ApiResponse.withSuccess(Response<dynamic>(
    requestOptions: RequestOptions(path: '/get-invoice'), statusCode: 200));

class _Till implements CartServiceInterface {
  _Till(this.answer);

  final ApiResponse answer;
  String? address = '';

  @override
  Future<dynamic> getInvoiceData(int? orderId) async => answer;

  @override
  String? getBluetoothAddress() => address;

  @override
  Future<void> setBluetoothAddress(String? address) async =>
      this.address = address;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _TheShop implements ShopServiceInterface {
  @override
  Future<dynamic> getShop() async => answered(
      <String, Object>{'id': 1, 'name': 'The counter shop', 'rating': 0});

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// The first printer answers, the second is out of reach.
class _Printers extends ReceiptPrinter {
  _Printers({this.isPaperThere = true});

  final bool isPaperThere;
  final List<(int, ReceiptPaper)> printed = <(int, ReceiptPaper)>[];
  bool _isConnected = false;

  @override
  Future<bool> askForLeave() async => true;

  @override
  Future<List<BluetoothInfo>> get paired async => <BluetoothInfo>[
        BluetoothInfo(name: 'Counter', macAdress: '01'),
        BluetoothInfo(name: 'Store room', macAdress: '02'),
      ];

  @override
  Future<bool> get isConnected async => _isConnected;

  @override
  Future<bool> connect(String address) async => _isConnected = address == '01';

  @override
  Future<bool> print(Uint8List picture, ReceiptPaper paper) async {
    printed.add((picture.length, paper));
    return isPaperThere;
  }
}

/// A sale of the counter on its receipt, and the receipt on its way to the printer.
///
///   flutter test test/till/the_receipt_is_the_paper_that_comes_out_test.dart
void main() {
  Future<_Till> open(WidgetTester tester, ApiResponse answer) async {
    final _Till till = _Till(answer);
    await openInTheShop(
      tester,
      (_) => const InVoiceScreen(orderId: 100123),
      height: 1800,
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<CartController>(
            create: (_) => CartController(cartServiceInterface: till)),
        ChangeNotifierProvider<ShopController>(
            create: (_) => ShopController(shopServiceInterface: _TheShop())),
      ],
    );
    await tester.pumpAndSettle();
    return till;
  }

  List<String> read(WidgetTester tester) => <String>[
        for (final Text text in tester.widgetList<Text>(find.byType(Text)))
          text.data ?? text.textSpan!.toPlainText(),
      ];

  testWidgets('it says what to hand back before anything else',
      (WidgetTester tester) async {
    await open(tester, answered(_aSale()));

    final List<String> words = read(tester);
    expect(words, contains('Give back to the customer'));
    expect(words[words.indexOf('Give back to the customer') + 1],
        contains('46.00'));
  });

  testWidgets(
      'its sums are those the server recorded, down to the total it charged',
      (WidgetTester tester) async {
    await open(tester, answered(_aSale()));

    final List<String> words = read(tester);
    String after(String word) => words[words.indexOf(word) + 1];
    expect(after('Rosewood'), '2 × 60.00');
    expect(after('Sub Total'), '120.00');
    expect(after('Product Discount'), '- 15.00');
    expect(after('Coupon Discount'), '- 5.00');
    expect(after('Extra Discount'), '- 5.00',
        reason: 'five percent of the hundred that is left');
    expect(after('Tax'), '15.00');
    expect(after('Total'), contains('104.00'));
    expect(after('Paid'), '150.00');
    expect(after('Change'), '46.00');
  });

  testWidgets('a sale that was paid to the coin says so and hands nothing back',
      (WidgetTester tester) async {
    await open(tester,
        answered(_aSale(<String, Object?>{'paid_amount': 104.0000001})));

    final List<String> words = read(tester);
    expect(words, contains('Paid in full'));
    expect(words[words.indexOf('Change') + 1], '0.00');
  });

  testWidgets('a receipt that lacks nearly everything is still a receipt',
      (WidgetTester tester) async {
    await open(
        tester,
        answered(<String, dynamic>{
          'order_amount': '40.5',
          'details': <Object>[
            <String, Object?>{'qty': '1', 'product_details': null},
          ],
        }));

    expect(tester.takeException(), isNull);
    expect(read(tester), contains('Product'));
    expect(read(tester).where((String text) => text.contains('40.50')),
        isNotEmpty);
  });

  testWidgets(
      'a sale the server does not know is told, with a way to ask again',
      (WidgetTester tester) async {
    await open(tester, _nothing);

    expect(find.text('This sale was not found. Open it from the orders.'),
        findsWidgets);
    expect(find.widgetWithText(OutlinedButton, 'Retry'), findsOneWidget);
    expect(find.text('Next sale'), findsNothing);
  });

  group('the printer', () {
    Future<_Printers> openThePrinter(WidgetTester tester,
        {bool isPaperThere = true}) async {
      final _Printers printers = _Printers(isPaperThere: isPaperThere);
      await openInTheShop(
        tester,
        (_) => Align(
          alignment: Alignment.bottomCenter,
          child: InVoicePrintScreen(
              sale: InvoiceModel.fromJson(_aSale()),
              orderId: 100123,
              printer: printers),
        ),
        height: 1800,
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<CartController>(
              create: (_) =>
                  CartController(cartServiceInterface: _Till(_nothing))),
        ],
      );
      await tester.pumpAndSettle();
      return printers;
    }

    Future<void> print(WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester
            .tap(find.widgetWithText(FilledButton, 'Print the receipt'));
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 400));
      });
      await tester.pumpAndSettle();
    }

    testWidgets('has to be chosen before anything is printed',
        (WidgetTester tester) async {
      final _Printers printers = await openThePrinter(tester);
      await print(tester);

      expect(find.text('Choose a printer first, then print.'), findsOneWidget);
      expect(printers.printed, isEmpty);
    });

    testWidgets('that is out of reach says so and stays unconnected',
        (WidgetTester tester) async {
      await openThePrinter(tester);
      await tester.tap(find.text('Store room'));
      await tester.pumpAndSettle();

      expect(
          find.text(
              'The printer could not be reached. Check that it is on and near you.'),
          findsOneWidget);
      expect(find.text('Connected'), findsNothing);
    });

    testWidgets('that is connected gets the picture for the chosen roll',
        (WidgetTester tester) async {
      final _Printers printers = await openThePrinter(tester);
      await tester.tap(find.text('Counter'));
      await tester.pumpAndSettle();
      expect(find.text('Connected'), findsOneWidget);

      await tester.tap(find.text('58 mm'));
      await tester.pumpAndSettle();
      await print(tester);

      expect(printers.printed.single.$1, greaterThan(1000));
      expect(printers.printed.single.$2, ReceiptPaper.narrow);
      expect(find.text('The receipt was sent to the printer.'), findsOneWidget);
    });

    testWidgets('that has no paper leaves the button ready for another try',
        (WidgetTester tester) async {
      await openThePrinter(tester, isPaperThere: false);
      await tester.tap(find.text('Counter'));
      await tester.pumpAndSettle();
      await print(tester);

      expect(
          find.text('The receipt was not printed. Try again.'), findsOneWidget);
      expect(
          tester
              .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Print the receipt'))
              .onPressed,
          isNotNull);
    });
  });

  testWidgets('an amount beside others of its currency is grouped, not marked',
      (WidgetTester tester) async {
    late String amount;
    await openInTheShop(tester, (BuildContext context) {
      amount = PriceConverter.convertPriceWithoutMark(context, 99959.38);
      return const SizedBox();
    }, providers: <SingleChildWidget>[]);

    expect(amount, '99,959.38');
  });
}
