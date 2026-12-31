import 'package:barcode_scan2/gen/protos/protos.pb.dart' as protos;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

import 'the_form_of_a_product.dart';

/// MPL-11: the barcode of the box had no place in the app.
void main() {
  const MethodChannel camera = MethodChannel('de.mintware.barcode_scan');

  Product aCream(String? barcode) => Product.fromJson(<String, dynamic>{
        'id': 7,
        'name': 'Cream',
        'product_type': 'physical',
        'code': 'CREAM7',
        'barcode': barcode,
        'unit': 'pc',
        'unit_price': 40,
        'purchase_price': 1,
        'discount': 0,
        'discount_type': 'percent',
        'shipping_cost': 5,
        'tax': 0,
        'tax_model': 'exclude',
        'current_stock': 9,
        'minimum_order_qty': 1,
        'thumbnail': 'cream.webp',
        'category_ids': <Map<String, Object?>>[
          <String, Object?>{'id': '12', 'position': 1},
        ],
        'colors_formatted': <Object>[],
        'choice_options': <Object>[],
        'attributes': <int>[],
        'variation': <Object>[],
      });

  Future<FormOfAProduct> open(WidgetTester tester, {String? barcode}) =>
      FormOfAProduct.open(tester,
          product: aCream(barcode),
          categories: <Map<String, Object?>>[
            <String, Object?>{
              'id': 12,
              'name': 'Skin care',
              'childes': <Object?>[]
            },
          ],
          page: (ProductDraft draft) => AddProductScreen(draft: draft));

  testWidgets('the camera writes it into the form, and it is sent',
      (WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        camera,
        (MethodCall call) async => call.method != 'scan'
            ? false
            : (protos.ScanResult()..rawContent = ' 6291234567890')
                .writeToBuffer());
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('de.mintware.barcode_scan/events'),
        (_) async => null);
    final FormOfAProduct it = await open(tester);

    await tester.tap(find.byIcon(Icons.qr_code_scanner_rounded));
    // The scanner lets go of its own stream first, outside the time of the test.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(it.draft.form.barcode.text, '6291234567890');
    expect(it.draft.isChanged, isTrue);

    expect((await it.save(tester))['barcode'], '6291234567890');
  });

  testWidgets('one that was not touched is not sent',
      (WidgetTester tester) async {
    final FormOfAProduct it = await open(tester, barcode: '6291234567890');
    expect(find.text('6291234567890'), findsOneWidget);
    expect((await it.save(tester)).containsKey('barcode'), isFalse);
  });

  testWidgets('one can be taken away', (WidgetTester tester) async {
    final FormOfAProduct it = await open(tester, barcode: '6291234567890');
    it.draft.form.barcode.clear();
    expect((await it.save(tester))['barcode'], '');
  });
}
