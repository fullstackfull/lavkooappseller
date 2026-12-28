import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the amount that goes back comes about, on a strip of the bill it was paid with, and at its foot the
/// order it belongs to with the last word about the request.
class RefundPricingWidget extends StatelessWidget {
  const RefundPricingWidget(
      {super.key, required this.refund, required this.details});

  final RefundModel refund;
  final RefundDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    Widget line(String name, String value) =>
        LavkooFactWidget(name: getTranslated(name, context)!, value: value);

    /// An amount the server says nothing of has no line.
    Widget asItIs(String name, double? amount) => amount == null
        ? const SizedBox.shrink()
        : line(name, PriceConverter.convertPrice(context, amount));
    Widget takenOff(String name, double? amount) => (amount ?? 0) > 0
        ? line(name, '- ${PriceConverter.convertPrice(context, amount)}')
        : const SizedBox.shrink();

    return LavkooReceiptWidget(
      margin: const EdgeInsets.only(top: 6),
      head: Semantics(
        header: true,
        child: Text(getTranslated('billing_summery', context)!,
            style: LavkooType.title.copyWith(color: palette.text)),
      ),
      lines: <Widget>[
        asItIs('product_price', details.productPrice),
        line('quantity', '${details.quntity ?? 1}'),
        takenOff('product_discount', details.productTotalDiscount),
        asItIs('product_tax', details.productTotalTax),
        asItIs('subtotal', details.subtotal),
        takenOff('coupon_discount', details.couponDiscount),
        takenOff('referral_discount', details.referralDiscount),
        takenOff('extra_discount', details.cashierDiscount),
      ],
      total: LavkooFactWidget(
        name: getTranslated('total_refund_amount', context)!,
        value: PriceConverter.convertPrice(
            context, details.refundAmount ?? refund.amount ?? 0),
        isStrong: true,
      ),
      foot: _Order(refund: refund, details: details),
    );
  }
}

class _Order extends StatelessWidget {
  const _Order({required this.refund, required this.details});

  final RefundModel refund;
  final RefundDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Order? order = refund.order;
    final String method = order?.paymentMethod ?? '';
    final RefundStand stand = RefundStand.of(
        details.refundRequest?.firstOrNull?.status ?? refund.status);

    Widget fact(String name, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated(name, context)!,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
              Text(value,
                  style: LavkooType.label
                      .copyWith(fontSize: 15.5, color: palette.text)),
            ],
          ),
        );

    return LavkooFairLineWidget(
      words: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (method.isNotEmpty)
            fact('payment_method', paymentMethodName(context, method)),
          if (order?.paymentStatus case final String paid)
            fact('payment_status_title', getTranslated(paid, context) ?? paid),
          if (order?.orderType case final String type)
            fact(
                'order_type',
                getTranslated(
                    type == 'POS' ? 'pos_order_small' : 'regular', context)!),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) =>
                        OrderDetailsScreen(orderId: refund.orderId))),
            icon: const Icon(Icons.receipt_long_outlined, size: 18),
            label: Text('${getTranslated('order', context)} ${refund.orderId}'),
          ),
        ],
      ),
      figure: stand == RefundStand.waiting
          ? const SizedBox.shrink()
          : LavkooStampWidget(
              words: getTranslated(stand.word, context)!,
              icon: stand.mark.icon == Icons.close_rounded
                  ? Icons.close_rounded
                  : Icons.check_rounded,
              color: stand == RefundStand.rejected ? palette.errorMark : null,
              size: 88),
    );
  }
}

/// The name of a way to pay in the words of the reader, or as the server wrote it when there are none.
String paymentMethodName(BuildContext context, String method) {
  final String? name = getTranslated(method, context);

  return name == null || name == method ? method.toTitleCase() : name;
}
