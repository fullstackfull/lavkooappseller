import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_status_widget.dart';

class RefundPricingWidget extends StatelessWidget {
  final RefundModel? refundModel;
  const RefundPricingWidget({super.key, this.refundModel});

  @override
  Widget build(BuildContext context) {
    return Consumer<RefundController>(
      builder: (context, refund, _) {
        final details = refund.refundDetailsModel;
        if (details == null) return const SizedBox();
        String money(double? amount) => PriceConverter.convertPrice(context, amount);

        return LavkooGroupWidget(
          title: getTranslated('billing_summery', context)!,
          child: Column(children: [
            LavkooFactWidget(
              name: '${getTranslated('product_price', context)} (x${details.quntity})',
              value: '+ ${money(details.productPrice! * (details.quntity ?? 1))}',
            ),
            LavkooFactWidget(name: getTranslated('product_discount', context)!, value: '- ${money(details.productTotalDiscount)}'),
            LavkooFactWidget(name: getTranslated('coupon_discount', context)!, value: '- ${money(details.couponDiscount)}'),
            LavkooFactWidget(name: getTranslated('product_tax', context)!, value: '+ ${money(details.productTotalTax)}'),
            LavkooFactWidget(name: getTranslated('subtotal', context)!, value: money(details.subtotal)),
            if (details.referralDiscount != null && details.referralDiscount! > 0)
              LavkooFactWidget(name: getTranslated('referral_discount', context)!, value: '- ${money(details.referralDiscount)}'),
            const Divider(height: 21),
            LavkooFactWidget(name: getTranslated('total_refund_amount', context)!, value: money(details.refundAmount), isStrong: true),
          ]),
        );
      },
    );
  }
}

/// The amount asked back and where the request stands, and under them what it belongs to.
class RefundDataWidget extends StatelessWidget {
  final RefundModel? refundModel;
  const RefundDataWidget({super.key, this.refundModel});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<RefundController>(
      builder: (context, refund, _) {
        final details = refund.refundDetailsModel;
        if (details == null) return const SizedBox();
        final request = details.refundRequest?.firstOrNull;
        final order = refundModel?.order;

        return LavkooCardWidget(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('${getTranslated('refund_id', context)} #${refundModel!.id}',
                    style: robotoMedium.copyWith(fontSize: 14, color: palette.mutedText)),
              ),
              RefundStatusWidget(status: request?.status ?? refundModel?.status),
            ]),
            const SizedBox(height: 4),
            Text(PriceConverter.convertPrice(context, details.refundAmount),
                style: robotoBold.copyWith(fontSize: 28, height: 1.4, color: palette.text)),
            const Divider(height: 25),
            if (request?.createdAt != null)
              LavkooFactWidget(name: getTranslated('refund_requested_on', context)!, value: DateConverter.localDateToIsoStringAMPMOrder(DateTime.parse(request!.createdAt!))),
            LavkooFactWidget(name: getTranslated('order_id_small', context) ?? '', value: '#${refundModel!.orderId}'),
            LavkooFactWidget(
              name: getTranslated('order_type', context) ?? '',
              value: order?.orderType == 'POS' ? getTranslated('pos_order_small', context) : getTranslated('regular', context),
            ),
            if (order?.paymentStatus != null)
              LavkooFactWidget(
                name: getTranslated('payment_status_title', context) ?? '',
                value: order!.paymentStatus!.isNotEmpty ? getTranslated(order.paymentStatus, context) ?? order.paymentStatus : getTranslated('digital_payment', context),
                color: order.paymentStatus == 'paid' ? palette.success : palette.warning,
              ),
            if (order?.paymentMethod != null)
              LavkooFactWidget(
                name: getTranslated('payment_method', context) ?? '',
                value: paymentMethodName(context, order!.paymentMethod!),
              ),
          ]),
        );
      },
    );
  }
}

/// The name of a way to pay in the words of the reader, or as the server wrote it when there are none.
String paymentMethodName(BuildContext context, String method) {
  final String? name = getTranslated(method, context);

  return name == null || name == method ? method.replaceAll('_', ' ').capitalize() : name;
}
