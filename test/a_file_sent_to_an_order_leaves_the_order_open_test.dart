import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/services/order_details_service_interface.dart';

import 'support/a_page_with_words.dart';

class _Orders implements OrderDetailsServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(answered(<String, dynamic>{'message': 'ok'}));
}

void main() {
  testWidgets('The file of a digital product is kept and the order stays open',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold(body: Text('orders')));
    navigatorKey.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('order'))));
    await tester.pumpAndSettle();

    final OrderDetailsController orders =
        OrderDetailsController(orderDetailsServiceInterface: _Orders());
    await orders.uploadReadyAfterSellDigitalProduct(
        navigatorKey.currentContext!, null, 't', '1');
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('order'), findsOneWidget);
    expect(orders.isUploadLoading, isFalse);
    await tester.pump(const Duration(seconds: 6));
  });
}
