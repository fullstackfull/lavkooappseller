import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_bill.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The bill of an order on a strip of paper, down to how it was paid.
class OrderReceiptWidget extends StatelessWidget {
  const OrderReceiptWidget(
      {super.key, required this.order, required this.bill});

  final Order order;
  final OrderBill bill;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String money(double? amount) =>
        PriceConverter.convertPrice(context, amount);
    Widget line(String name, String value) =>
        LavkooFactWidget(name: getTranslated(name, context)!, value: value);

    return LavkooReceiptWidget(
      margin: const EdgeInsets.only(top: 6, bottom: 18),
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(getTranslated('billing_summery', context)!,
                style: LavkooType.title.copyWith(color: palette.text)),
          ),
          if (order.editedStatus == 1)
            Text(getTranslated('total_bill_has_been_updated_after', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.warning)),
        ],
      ),
      lines: <Widget>[
        line('sub_total', money(bill.itemsPrice)),
        if (bill.discount > 0) line('discount', '- ${money(bill.discount)}'),
        if (bill.coupon > 0) line('coupon_discount', '- ${money(bill.coupon)}'),
        if (bill.referral > 0)
          line('referral_discount', '- ${money(bill.referral)}'),
        if (bill.extraDiscount > 0)
          line('extra_discount', '- ${money(bill.extraDiscount)}'),
        if (!bill.isOnlyDigital && !order.isOfTheTill)
          _Shipping(order: order, bill: bill),
        line('tax', money(bill.tax)),
      ],
      total: Column(children: <Widget>[
        LavkooFactWidget(
          name: getTranslated('total_amount', context)!,
          value: money(bill.total),
          isStrong: true,
        ),
        if (order.isOfTheTill) ...<Widget>[
          line('paid_amount', money(order.paidAmount)),
          line('change_amount', money((order.paidAmount ?? 0) - bill.total)),
        ],
        if (order.editedStatus == 1 && (order.initOrderAmount ?? 0) > 0)
          LavkooFactWidget(
            name: '${getTranslated('order_amount', context)} '
                '(${getTranslated('before_the_edit', context)})',
            value: money(order.initOrderAmount),
          ),
      ]),
      foot: _HowItWasPaid(order: order),
    );
  }
}

/// Struck through where the customer does not pay it, with whoever pays it instead.
class _Shipping extends StatelessWidget {
  const _Shipping({required this.order, required this.bill});

  final Order order;
  final OrderBill bill;

  @override
  Widget build(BuildContext context) {
    final String fee = PriceConverter.convertPrice(context, bill.shipping);
    final String? bearer = switch (order.shippingResponsibility) {
      'inhouse_shipping' => 'expense_bearer_admin',
      'sellerwise_shipping' => 'expense_bearer_vendor',
      _ => null,
    };

    if (!bill.isFreeShipping) {
      return LavkooFactWidget(
          name: getTranslated('shipping_fee', context)!, value: fee);
    }
    return LavkooFactWidget(
      name: '${getTranslated('shipping_fee', context)}'
          '${bearer == null ? '' : ' (${getTranslated(bearer, context)})'}',
      valueWidget: LavkooPriceBeforeText(fee, size: 16.5),
    );
  }
}

class _HowItWasPaid extends StatelessWidget {
  const _HowItWasPaid({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String status =
        getTranslated(order.isPaid ? 'paid' : 'unpaid', context)!;

    return LavkooFairLineWidget(
      words: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('payment_method', context)!,
              style: LavkooType.note.copyWith(color: palette.mutedText)),
          Text(order.paymentInWords(context),
              style: LavkooType.label
                  .copyWith(fontSize: 15.5, color: palette.text)),
        ],
      ),
      figure: Semantics(
        label: getTranslated('payment_status', context),
        child: order.isPaid
            ? LavkooStampWidget(words: status, size: 84)
            : LavkooFigureText(status,
                size: 17, weight: 700, color: palette.warning),
      ),
    );
  }
}
