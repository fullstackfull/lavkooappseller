import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attr.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attribute_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';

import 'support/a_page_with_words.dart';

class _Products implements AddProductServiceInterface {
  int _taken = 0;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(ApiResponse.withSuccess(Response<String>(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: jsonEncode(<String, Object?>{
          'image_name': 'picture-${++_taken}.webp',
          'type': 'product',
          'color_image': null,
          'storage': 'public'
        }),
      )));
}

void main() {
  testWidgets('a product sent again after a refusal carries each picture once',
      (WidgetTester tester) async {
    final _Products products = _Products();
    final AddProductImageController images =
        AddProductImageController(shopServiceInterface: products);
    final VariationController variations =
        VariationController(addProductServiceInterface: products);
    variations.attributeList!.add(AttributeModel(
        attribute: Attr(id: 0, name: 'Color'),
        active: false,
        controller: TextEditingController(),
        variants: <String>[]));
    late BuildContext page;
    await openWithWords(tester, Builder(builder: (BuildContext context) {
      page = context;
      return const SizedBox();
    }), providers: <SingleChildWidget>[
      ChangeNotifierProvider<AddProductImageController>.value(value: images),
      ChangeNotifierProvider<VariationController>.value(value: variations),
    ]);
    images.productReturnImageList = <Map<String, dynamic>>[
      <String, dynamic>{'image_name': 'kept.webp', 'storage': 'public'}
    ];

    for (int time = 0; time < 2; time++) {
      images.forgetTheUploadsOfTheLastTry();
      await images.addProductImage(page, ImageModel(type: 'product', color: ''),
          (bool taken, String? name, String? type, String? color) {});
    }

    expect(
        images.productReturnImageList!
            .map((Map<String, dynamic> image) => image['image_name']),
        <String>['kept.webp', 'picture-2.webp']);
  });
}
