import 'package:syriacosmeticsmanger/features/refund/widgets/refund_pricing_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_details_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_status_widget.dart';

/// A request in the list: how much is asked back and for what, and where it stands.
class RefundWidget extends StatelessWidget {
  final RefundModel? refundModel;
  const RefundWidget({super.key, required this.refundModel});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final RefundModel refund = refundModel!;
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText);
    final String? method = refund.order?.paymentMethod;

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RefundDetailsScreen(
        refundModel: refund, orderDetailsId: refund.orderDetailsId,
        variation: refund.orderDetails!.variant))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (refund.product != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomImageWidget(image: '${refund.product!.thumbnailFullUrl?.path}', width: 56, height: 56, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(PriceConverter.convertPrice(context, refund.amount), style: robotoBold.copyWith(fontSize: 18, height: 1.3, color: palette.text))),
                RefundStatusWidget(status: refund.status),
              ]),
              if (refund.product?.name?.isNotEmpty ?? false)
                Text(refund.product!.name!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
              Text(
                ['#${refund.id}', DateConverter.isoStringToLocalDateAndTime(refund.createdAt!)].join('  ·  '),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet,
              ),
              if (method != null) Text(paymentMethodName(context, method), style: quiet),
            ]),
          ),
        ]),
        if (refund.refundReason?.isNotEmpty ?? false) ...[
          const Divider(height: 21),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: '${getTranslated('reason', context)}: ', style: robotoMedium.copyWith(color: palette.text)),
              TextSpan(text: refund.refundReason),
            ]),
            maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText),
          ),
        ],
      ]),
    );
  }
}
