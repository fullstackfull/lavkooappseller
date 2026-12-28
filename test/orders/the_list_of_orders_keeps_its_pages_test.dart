import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';

import 'support/an_order_and_its_server.dart';

void main() {
  testWidgets('a list drawn down again says of no filter that it is on',
      (WidgetTester tester) async {
    final OrderDesk desk = OrderDesk(OrderServer());
    await desk.open(tester, (_) => const SizedBox());

    await desk.orders.getOrderList(
        navigatorKey.currentContext, 1, 'all', OrderListFilterModel());
    expect(desk.orders.isFilterActive, isFalse);

    await desk.orders.getOrderList(navigatorKey.currentContext, 1, 'all',
        OrderListFilterModel(paymentStatusPaid: 1));
    expect(desk.orders.isFilterActive, isTrue);
  });

  group('the pages of a list', () {
    late List<int> asked;
    late ScrollController scroll;

    Widget list({required int offset, int shown = 10}) => MaterialApp(
          home: Scaffold(
            body: LazyPaginatedListView(
              scrollController: scroll,
              totalSize: 40,
              offset: offset,
              itemCount: shown,
              onPaginate: (int page) async => asked.add(page),
              itemBuilder: (_, int at) =>
                  SizedBox(height: 120, child: Text('Row $at')),
            ),
          ),
        );

    Future<void> goToTheEnd(WidgetTester tester) async {
      scroll.jumpTo(0);
      await tester.pump();
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
    }

    setUp(() {
      asked = <int>[];
      scroll = ScrollController();
    });

    tearDown(() => scroll.dispose());

    testWidgets('are asked for again after the first page was read once more',
        (WidgetTester tester) async {
      await tester.pumpWidget(list(offset: 1));
      await goToTheEnd(tester);
      await tester.pumpWidget(list(offset: 2, shown: 20));
      await goToTheEnd(tester);
      expect(asked, <int>[2, 3]);

      await tester.pumpWidget(list(offset: 1));
      await goToTheEnd(tester);
      expect(asked, <int>[2, 3, 2]);
    });

    testWidgets('that did not come are asked for again',
        (WidgetTester tester) async {
      await tester.pumpWidget(list(offset: 1));
      await goToTheEnd(tester);
      await goToTheEnd(tester);
      expect(asked, <int>[2, 2]);
    });
  });
}
