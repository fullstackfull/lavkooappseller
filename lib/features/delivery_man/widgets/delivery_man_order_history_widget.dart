import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/order_change_log_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// An order he carried: what it came to and where it stands; pressed, it opens.
class DeliveryManOrderHistoryWidget extends StatelessWidget {
  final Order orderModel;
  final int? index;
  const DeliveryManOrderHistoryWidget({super.key, required this.orderModel, this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? paidBy = orderModel.paymentMethod;
    final bool isNamed = paidBy == 'pay_by_wallet' || paidBy == 'cash_on_delivery';

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 6, 14),
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: orderModel.id))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${getTranslated('order_no', context)} #${orderModel.id}${orderModel.orderType == 'POS' ? ' (POS)' : ''}',
                  style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
              if (orderModel.createdAt != null)
                Text(DayNames.dayAndHour(context, orderModel.createdAt),
                    style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
            ]),
          ),
          LavkooIconButtonWidget(
            icon: Icons.history_rounded,
            label: getTranslated('order_history_log', context)!,
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => OrderChangeLogWidget(orderId: orderModel.id),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: Row(children: [
            LavkooPillWidget.ofOrder(context,
                status: orderModel.orderStatus,
                text: getTranslated(orderModel.orderStatus, context) ?? orderModel.orderStatus ?? ''),
            const SizedBox(width: 10),
            Expanded(
              child: Text(getTranslated(isNamed ? paidBy : 'digital_payment', context) ?? '',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
            ),
            const SizedBox(width: 10),
            Text(RiderMoney.ofRow(context, orderModel.orderAmount, orderModel.currencyCode),
                style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
          ]),
        ),
      ]),
    );
  }
}
