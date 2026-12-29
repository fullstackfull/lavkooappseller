import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_bar_widget.dart';

import 'support/an_order_and_its_server.dart';

/// The way back stands at the edge where the thumb looks for it, and leaves the middle of the bar to the
/// number of the order.
void main() {
  testWidgets('the way back takes no more of the bar than its button',
      (WidgetTester tester) async {
    final ValueNotifier<bool> isNumberOutOfSight = ValueNotifier<bool>(true);
    addTearDown(isNumberOutOfSight.dispose);

    await OrderDesk(OrderServer()).open(
      tester,
      (_) => Column(children: <Widget>[
        SizedBox(
          height: 56,
          child: OrderBarWidget(
            lines: <OrderDetailsModel>[
              OrderDetailsModel.fromJson(<String, dynamic>{
                'id': 1,
                'order_id': 102999,
                'qty': 1,
                'price': 128.5,
                'tax': 0,
                'discount': 0,
                'refund_request': 0,
                'order': anOrderAsWritten(),
              }),
            ],
            isNumberOutOfSight: isNumberOutOfSight,
            onLeave: () {},
          ),
        ),
      ]),
    );
    await tester.pumpAndSettle();

    final Rect bar = tester.getRect(find.byType(OrderBarWidget));
    final Rect back = tester.getRect(find.byIcon(Icons.arrow_back_ios));
    final Rect number = tester.getRect(find.text('Order 102999'));
    expect(back.center.dx - bar.left, lessThan(48));
    expect(number.left, greaterThan(back.right));
    expect(number.width, greaterThan(60));
  });
}
