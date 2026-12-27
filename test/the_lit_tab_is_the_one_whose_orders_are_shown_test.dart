import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_setup_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/services/order_details_service_interface.dart';

import 'support/a_page_with_words.dart';

class _Orders implements OrderServiceInterface {
  final List<String> asked = <String>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    asked.add('${invocation.positionalArguments[1]}');
    return Future<ApiResponse>.value(answered(<String, Object>{
      'total_size': 0,
      'limit': 10,
      'offset': 1,
      'orders': <Object>[]
    }));
  }
}

class _Details implements OrderDetailsServiceInterface {
  final List<String> asked = <String>[];

  @override
  Future<ApiResponse> setUpOrder(OrderSetupModel orderSetupModel) async =>
      answered(<String, Object>{});

  @override
  Future<ApiResponse> getOrderDetails(String orderID) async {
    asked.add('the order');
    return ApiResponse.withError('no');
  }

  @override
  Future<ApiResponse> getOrderBreakdown(String orderID) async {
    asked.add('its lateness');
    return answered(<String, Object>{});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  testWidgets('every tab asks for the next page of what its first page showed',
      (WidgetTester tester) async {
    final _Orders server = _Orders();
    final OrderController orders =
        OrderController(orderServiceInterface: server);
    await openWithWords(tester, const SizedBox());

    for (int tab = 0; tab <= 8; tab++) {
      server.asked.clear();
      orders.setIndex(navigatorKey.currentContext!, tab);
      expect(orders.orderTypeIndex, tab);
      expect(server.asked, <String>[orders.orderType]);
    }
    orders.setIndex(navigatorKey.currentContext!, 6);
    expect(orders.orderType, 'canceled');
    orders.setIndex(navigatorKey.currentContext!, 4);
    expect(orders.orderType, 'returned');

    await orders.getOrderList(null, 1, 'all', null);
    expect(orders.orderTypeIndex, 0,
        reason:
            'another page asked for every order, and every order is what is listed now');
  });

  testWidgets(
      'an order that was changed is read again whole, and the list keeps to its tab',
      (WidgetTester tester) async {
    final _Orders server = _Orders();
    final _Details details = _Details();
    final OrderController orders =
        OrderController(orderServiceInterface: server);
    await openWithWords(tester, const Scaffold(),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<OrderController>.value(value: orders),
        ]);
    orders.setIndex(navigatorKey.currentContext!, 7);
    server.asked.clear();

    await OrderDetailsController(orderDetailsServiceInterface: details)
        .setUpOrder(orderSetupModel: OrderSetupModel(orderId: 5));
    await tester.pump(const Duration(seconds: 6));

    expect(details.asked, <String>['the order', 'its lateness']);
    expect(server.asked, <String>['confirmed']);
    expect(orders.orderTypeIndex, 7);
  });
}
