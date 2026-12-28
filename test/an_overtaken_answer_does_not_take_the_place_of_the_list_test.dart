import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/action_center/controllers/action_center_controller.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/services/action_center_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/services/return_service_interface.dart';

import 'support/a_page_with_words.dart';

/// A server whose answers come in whatever order the test lets them.
class _SlowServer
    implements
        OrderServiceInterface,
        ReturnServiceInterface,
        ActionCenterServiceInterface {
  final List<Completer<ApiResponse>> asked = <Completer<ApiResponse>>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    asked.add(Completer<ApiResponse>());

    return asked.last.future;
  }

  void answersTheSecondBeforeTheFirst(Object first, Object second) {
    asked[1].complete(answered(second));
    asked[0].complete(answered(first));
  }
}

void main() {
  testWidgets('the orders of the tab that was left never stand under the next',
      (WidgetTester tester) async {
    final _SlowServer server = _SlowServer();
    final OrderController orders =
        OrderController(orderServiceInterface: server);
    await openWithWords(tester, const SizedBox());
    Map<String, Object> ofSize(int size) =>
        <String, Object>{'total_size': size, 'orders': <Object>[]};

    orders.setIndex(navigatorKey.currentContext!, 3);
    orders.setIndex(navigatorKey.currentContext!, 5);
    server.answersTheSecondBeforeTheFirst(ofSize(129), ofSize(5));
    await tester.pump();

    expect(orders.orderType, 'failed');
    expect(orders.orderModel?.totalSize, 5);
  });

  test('nor the returns of another state', () async {
    final _SlowServer server = _SlowServer();
    final ReturnController returns =
        ReturnController(returnServiceInterface: server);

    returns.getReturns(status: 'requested');
    returns.getReturns(status: 'approved');
    server.answersTheSecondBeforeTheFirst(
        <String, Object>{'total_size': 9, 'returns': <Object>[]},
        <String, Object>{'total_size': 2, 'returns': <Object>[]});
    await pumpEventQueue();

    expect(returns.status, 'approved');
    expect(returns.list?.totalSize, 2);
    expect(returns.isLoading, isFalse);
  });

  test('nor what needs the shop at another urgency', () async {
    final _SlowServer server = _SlowServer();
    final ActionCenterController insights =
        ActionCenterController(actionCenterServiceInterface: server);

    insights.getInsights(severity: 'critical');
    insights.getInsights(severity: 'low');
    server.answersTheSecondBeforeTheFirst(<String, Object>{
      'counts': <String, int>{'low': 1}
    }, <String, Object>{
      'counts': <String, int>{'low': 7}
    });
    await pumpEventQueue();

    expect(insights.countOf('low'), 7);
    expect(insights.isLoading, isFalse);
  });
}
