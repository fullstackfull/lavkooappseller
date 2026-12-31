import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

import '../flows/support/scripted_adapter.dart';
import 'the_form_of_a_product.dart';

Map<String, Object?> _answer({String? currency}) => <String, Object?>{
      'id': 7,
      'name': 'Cream',
      'product_type': 'physical',
      'code': 'CREAM7',
      'barcode': '4006381333931',
      'unit': 'pc',
      'unit_price': 40,
      'discount': 0,
      'discount_type': 'percent',
      'shipping_cost': 5,
      'multiply_qty': 0,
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
        <String, Object?>{
          'name': 'choice_1',
          'title': 'Size',
          'options': <Object?>['50ml'],
        },
      ],
      'attributes': <int>[1],
      'variation': <Object?>[
        <String, Object?>{
          'type': '50ml',
          'price': 40,
          'sku': 'CREAM7-50',
          'qty': 9
        },
      ],
      if (currency != null) 'currency': currency,
      if (currency != null) 'currency_decimals': 3,
    };

ScriptedAnswer _theServer(RecordedRequest request) =>
    request.path.contains('/products/edit/')
        ? ScriptedAnswer.json(<String, Object?>{
            'id': 7,
            'name': 'Cream',
            'details': '<p>Rose</p>',
            'translations': <Object?>[],
            'digital_variation': <Object?>[],
            'digital_product_authors': <Object?>[],
            'digital_product_publishing_house': <Object?>[],
          })
        : request.path.contains('get-product-images')
            ? ScriptedAnswer.json(<String, Object?>{
                'images': <Object?>[
                  <String, Object?>{'image_name': 'a.webp', 'storage': 's3'},
                  <String, Object?>{'image_name': 'b.webp', 'storage': 's3'},
                ],
                'images_full_url': <Object?>[
                  <String, Object?>{
                    'key': 'a.webp',
                    'path': 'https://x.test/a.webp',
                    'status': 200
                  },
                  <String, Object?>{
                    'key': 'b.webp',
                    'path': 'https://x.test/b.webp',
                    'status': 200
                  },
                ],
                'color_images_full_url': <Object?>[],
              })
            : theUsualAnswer(request);

Future<FormOfAProduct> _oneLikeIt(WidgetTester tester, {String? currency}) =>
    FormOfAProduct.open(
      tester,
      product: Product.fromJson(_answer(currency: currency)),
      isCopy: true,
      answers: _theServer,
      categories: <Map<String, Object?>>[
        <String, Object?>{
          'id': 12,
          'name': 'Skin care',
          'childes': <Object?>[]
        },
      ],
      page: (_) => const Scaffold(),
    );

void main() {
  testWidgets('one like another is sent as a new product of its own',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _oneLikeIt(tester);
    expect(it.draft.isDone(ProductChapter.basics), isFalse,
        reason: 'two products of one name are told apart by nobody');
    expect(it.draft.firstUndone, ProductChapter.basics);

    final Map<String, Object?> sent = await it.save(tester);

    expect(sent.keys, isNot(contains('_method')));
    expect(sent.keys, isNot(contains('id')));
    expect(sent['code'], isNot('CREAM7'));
    expect(sent['barcode'], anyOf(isNull, isEmpty));
    expect(sent['sku_50ml'], isNot('CREAM7-50'));
    expect(sent['unit_price'], 40);
    expect(sent['qty_50ml'], 9);
    expect(sent['thumbnail'], 'cream.webp');
    expect(
        sent['images'] is String
            ? jsonDecode('${sent['images']}')
            : sent['images'],
        hasLength(2));
  });

  testWidgets('a picture left out of it stays with the product it came from',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _oneLikeIt(tester);
    it.server.requests.clear();

    expect(await it.draft.pictures.deleteProductImage('7', 'a.webp', null),
        isTrue);

    expect(it.server.requests, isEmpty);
    expect(it.draft.furtherPictures, hasLength(1));
    expect('${(await it.save(tester))['images']}', isNot(contains('a.webp')));
  });

  testWidgets('an amount in the money of another market is not taken over',
      (WidgetTester tester) async {
    final FormOfAProduct it = await _oneLikeIt(tester, currency: 'KWD');

    expect(it.draft.form.unitPriceController.text, isEmpty);
    expect(it.draft.kinds.variantTypeList.single.controller.text, isEmpty);
    expect(it.draft.kinds.variantTypeList.single.qtyController.text, '0');
    expect(it.draft.hasFaults(ProductChapter.price), isTrue);
  });
}
