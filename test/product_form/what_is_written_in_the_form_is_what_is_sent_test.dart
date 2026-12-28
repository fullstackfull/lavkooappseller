import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/variant_type_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

import '../flows/support/scripted_adapter.dart';
import 'the_form_of_a_product.dart';

const List<Map<String, Object?>> _categories = <Map<String, Object?>>[
  <String, Object?>{'id': 12, 'name': 'Skin care', 'childes': <Object?>[]},
];

const String _formatted =
    '<h2>Rose</h2><ul><li>Soothes</li><li>Smells of roses</li></ul>';

Product _cream({int multiply = 0, List<Map<String, Object?>>? sizes}) =>
    Product.fromJson(<String, dynamic>{
      'id': 7,
      'name': 'Cream',
      'product_type': 'physical',
      'code': 'CREAM7',
      'unit': 'pc',
      'unit_price': 40,
      'purchase_price': 1,
      'discount': 0,
      'discount_type': 'percent',
      'shipping_cost': 5,
      'multiply_qty': multiply,
      'tax': 0,
      'tax_model': 'exclude',
      'current_stock': 9,
      'minimum_order_qty': 1,
      'thumbnail': 'cream.webp',
      'category_ids': <Map<String, Object?>>[
        <String, Object?>{'id': '12', 'position': 1},
      ],
      'colors_formatted': <Object>[],
      'choice_options': <Object>[
        if (sizes != null)
          <String, Object?>{
            'name': 'choice_1',
            'title': 'Size',
            'options': <Object?>[
              for (final Map<String, Object?> size in sizes) size['type']
            ],
          },
      ],
      'attributes': <int>[if (sizes != null) 1],
      'variation': sizes ?? <Object>[],
    });

/// The server that keeps [_cream], with headings and lists in its description and the way it is found.
ScriptedAnswer _keepingTheCream(RecordedRequest request, {String index = ''}) =>
    request.path.contains('/products/edit/')
        ? ScriptedAnswer.json(<String, Object?>{
            'id': 7,
            'name': 'Cream',
            'details': _formatted,
            'translations': <Object?>[],
            'digital_variation': <Object?>[],
            'digital_product_authors': <Object?>[],
            'digital_product_publishing_house': <Object?>[],
            'seo_info': <String, Object?>{
              'product_id': 7,
              'title': 'Rose cream',
              'index': index,
            },
          })
        : theUsualAnswer(request);

Future<FormOfAProduct> _open(WidgetTester tester,
        {Product? product, ScriptedServer answers = theUsualAnswer}) =>
    FormOfAProduct.open(tester,
        product: product,
        answers: answers,
        categories: _categories,
        page: (_) => const Scaffold());

/// A new product with as much in it as the server asks for.
Future<FormOfAProduct> _aNewOne(WidgetTester tester) async {
  final FormOfAProduct it = await _open(tester);
  it.draft.categories.setCategoryIndex(1, true);
  it.draft.form
    ..setValueForUnit('pc')
    ..unitPriceController.text = '40';
  for (final TextEditingController text in <TextEditingController>[
    ...it.draft.form.titleControllerList,
    ...it.draft.form.descriptionControllerList,
  ]) {
    text.text = 'Cream';
  }

  return it;
}

void main() {
  testWidgets('the address of a film is stored with the product',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _aNewOne(tester);
    it.draft.form.youtubeLinkController.text =
        ' https://www.youtube.com/embed/rose ';

    expect(await it.save(tester),
        containsPair('video_url', 'https://www.youtube.com/embed/rose'));
  });

  testWidgets('a new product may be found in the search',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _aNewOne(tester);

    expect(await it.save(tester), containsPair('meta_index', 'index'),
        reason: 'any other word hides it from everybody who searches');
  });

  testWidgets('a product that is saved again stays as easy to find as it was',
      (WidgetTester tester) async {
    for (final (String kept, String sent) in <(String, String)>[
      ('', 'index'),
      ('noindex', 'noindex'),
    ]) {
      final FormOfAProduct it = await _open(tester,
          product: _cream(),
          answers: (RecordedRequest request) =>
              _keepingTheCream(request, index: kept));

      expect(await it.save(tester), containsPair('meta_index', sent));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('shipping that is charged for every piece stays so',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _open(tester,
        product: _cream(multiply: 1), answers: _keepingTheCream);

    expect(await it.save(tester), containsPair('multiplyQTY', 1));
  });

  testWidgets('a description nobody touched keeps its headings and its lists',
      (WidgetTester tester) async {
    final FormOfAProduct it =
        await _open(tester, product: _cream(), answers: _keepingTheCream);
    expect(it.draft.form.descriptionControllerList.first.text,
        isNot(contains('<')),
        reason: 'the shop reads its words and no marks');

    final Map<String, Object?> sent = await it.save(tester);
    expect((jsonDecode(sent['description']! as String) as List<Object?>).first,
        _formatted);
  });

  testWidgets('what was typed for a size stays when another one is added',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _open(
      tester,
      answers: _keepingTheCream,
      product: _cream(sizes: <Map<String, Object?>>[
        <String, Object?>{'type': '50ml', 'price': 40, 'sku': 'a', 'qty': 9},
      ]),
    );
    VariantTypeModel sized(String size) => it.draft.kinds.variantTypeList
        .singleWhere((VariantTypeModel kind) => kind.variantType == size);
    sized('50ml').controller.text = '44.50';
    sized('50ml').qtyController.text = '3';

    it.draft.kinds
        .addVariant(Get.context!, 1, '100 ml', it.draft.original, true);

    expect(sized('50ml').controller.text, '44.50');
    expect(sized('50ml').qtyController.text, '3');
    expect(sized('100ml').controller.text, '40.00',
        reason: 'a new size begins with the price of the product');
  });

  testWidgets(
      'a product whose sizes could not be read is not saved without them',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _open(tester,
        product: _cream(),
        answers: (RecordedRequest request) => request.path == attributesPath
            ? ScriptedAnswer.offline()
            : _keepingTheCream(request));

    expect(it.draft.whyNotRead, isNotNull);
    expect(it.draft.isReading, isFalse, reason: 'it says so and does not wait');
  });
}
