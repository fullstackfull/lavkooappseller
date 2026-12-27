import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/services/category_service_interface.dart';

class _Categories implements CategoryServiceInterface {
  @override
  Future<dynamic> getCategoryList(String languageCode) async =>
      ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: <dynamic>[
          <String, dynamic>{
            'id': 5,
            'name': 'Skin',
            'childes': <dynamic>[
              <String, dynamic>{
                'id': 6,
                'name': 'Face',
                'childes': <dynamic>[
                  <String, dynamic>{'id': 7, 'name': 'Serum'},
                ],
              },
            ],
          },
          <String, dynamic>{'id': 8, 'name': 'Hair', 'childes': <dynamic>[]},
        ],
      ));
}

Product _in(List<String> ids) => Product.fromJson(<String, dynamic>{
      'id': 1,
      'unit_price': 10,
      'purchase_price': 5,
      'discount': 0,
      'category_ids': <dynamic>[
        for (final (int place, String id) in ids.indexed)
          <String, dynamic>{'id': id, 'position': place + 1}
      ],
    });

void main() {
  testWidgets(
      'a product of a category that was taken away opens with none chosen, and choosing none is allowed',
      (WidgetTester tester) async {
    await tester.pumpWidget(
        MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()));
    final BuildContext context = tester.element(find.byType(SizedBox).first);
    final CategoryController categories =
        CategoryController(categoryServiceInterface: _Categories());

    await categories.getCategoryList(
        context, _in(<String>['99', '98', '97']), 'en');
    expect((
      categories.categoryIndex,
      categories.subCategoryIndex,
      categories.subSubCategoryIndex
    ), (
      0,
      0,
      0
    ));

    await categories.getCategoryList(
        context, _in(<String>['5', '98', '97']), 'en');
    expect((
      categories.categoryIndex,
      categories.subCategoryIndex,
      categories.subSubCategoryIndex
    ), (
      1,
      0,
      0
    ));

    await categories.getCategoryList(
        context, _in(<String>['5', '6', '7']), 'en');
    expect((
      categories.categoryIndex,
      categories.subCategoryIndex,
      categories.subSubCategoryIndex
    ), (
      1,
      1,
      1
    ));

    categories.setCategoryIndex(0, true);
    await categories.getSubCategoryList(context, 0, true, null);
    expect(categories.subCategoryList, isEmpty);
    expect(categories.subSubCategoryList, isEmpty);
  });
}
