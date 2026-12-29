import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/order_change_log_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One stop of his round: the order, what it came to, where it stands and how it is paid. A touch opens
/// it, the clock beside it shows what happened to it.
class DeliveryManOrderHistoryWidget extends StatelessWidget {
  const DeliveryManOrderHistoryWidget(
      {super.key, required this.orderModel, this.isLast = false});

  final Order orderModel;

  /// Whether the road ends here.
  final bool isLast;

  bool get _isOver => switch (orderModel.orderStatus) {
        'delivered' || 'returned' || 'failed' || 'canceled' => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isDelivered = orderModel.orderStatus == 'delivered';

    return LavkooWaysideWidget(
      on: isLast
          ? LavkooRoadOn.ends
          : _isOver
              ? LavkooRoadOn.travelled
              : LavkooRoadOn.ahead,
      markSize: 36,
      mark: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient:
              _isOver ? null : LavkooLight.lampOf(LavkooLight.sandLamp),
          // A see-through colour under a gradient would make the gradient see-through too.
          color: isDelivered
              ? palette.successSoft
              : _isOver
                  ? palette.fill
                  : null,
        ),
        child: SizedBox.square(
          dimension: 36,
          child: Icon(
              isDelivered
                  ? Icons.check_rounded
                  : _isOver
                      ? Icons.close_rounded
                      : Icons.two_wheeler_rounded,
              size: 19,
              color: isDelivered
                  ? palette.success
                  : _isOver
                      ? palette.error
                      : LavkooLight.onSandLamp),
        ),
      ),
      child: LavkooPressWidget(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => OrderDetailsScreen(orderId: orderModel.id))),
        child: _said(context),
      ),
    );
  }

  Widget _said(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? paidBy = orderModel.paymentMethod;
    final bool isNamed =
        paidBy == 'pay_by_wallet' || paidBy == 'cash_on_delivery';

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 5,
          children: <Widget>[
            LavkooFairLineWidget(
              words: Text(
                  '${getTranslated('order_no', context)} '
                  '\u2066#${orderModel.id}\u2069'
                  '${orderModel.orderType == 'POS' ? ' (POS)' : ''}',
                  style: LavkooType.label
                      .copyWith(fontSize: 15.5, color: palette.text)),
              figure: LavkooFigureText(
                  RiderMoney.ofRow(
                      context, orderModel.orderAmount, orderModel.currencyCode),
                  size: 18),
            ),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                LavkooPillWidget.ofOrder(context,
                    status: orderModel.orderStatus,
                    text: getTranslated(orderModel.orderStatus, context) ??
                        orderModel.orderStatus ??
                        ''),
                Text(DayNames.hour(context, orderModel.createdAt),
                    style: LavkooType.note
                        .copyWith(fontSize: 13, color: palette.mutedText)),
              ],
            ),
            Text(
                getTranslated(isNamed ? paidBy : 'digital_payment', context) ??
                    '',
                style: LavkooType.note
                    .copyWith(fontSize: 13, color: palette.mutedText)),
          ],
        ),
      ),
      IconButton(
        tooltip: getTranslated('order_history_log', context),
        onPressed: () => showLavkooSheet<void>(
            context, (_) => OrderChangeLogWidget(orderId: orderModel.id)),
        icon: Icon(Icons.history_rounded, size: 22, color: palette.secondText),
      ),
    ]);
  }
}
