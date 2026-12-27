import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/services/restock_service_interface.dart';
import 'package:syriacosmeticsmanger/features/restock/screens/restock_list_screen.dart';

import 'support/a_page_with_words.dart';

class _NothingAskedFor implements RestockServiceInterface {
  @override
  Future<dynamic> getRestockProductList(Map<dynamic, dynamic> data) async =>
      answered(<String, dynamic>{
        'data': <Object>[],
        'total_size': 0,
        'limit': 10,
        'offset': 1
      });

  @override
  Future<dynamic> getRestockBrandList() async =>
      answered(<String, dynamic>{'brands': <Object>[]});

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoCategories extends ChangeNotifier implements CategoryController {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets(
      'without a request it says so, and only a search says the product was not found',
      (WidgetTester tester) async {
    final RestockController restock =
        RestockController(restockServiceInterface: _NothingAskedFor());

    await openWithWords(tester, const RestockListScreen(),
        providers: <ChangeNotifierProvider<dynamic>>[
          ChangeNotifierProvider<RestockController>.value(value: restock),
          ChangeNotifierProvider<CategoryController>.value(
              value: _NoCategories()),
        ]);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('لا توجد طلبات لإعادة التوفير'), findsOneWidget);

    restock.setSearchText('عطر');
    await restock.getRestockProductList(1);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('لا توجد طلبات لإعادة التوفير'), findsNothing);
    expect(find.text('لم يتم العثور على المنتج'), findsOneWidget);
  });
}
