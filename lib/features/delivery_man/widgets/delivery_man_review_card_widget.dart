import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_review_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class DeliveryManReviewCardWidget extends StatelessWidget {
  final DeliveryManReview reviewModel;
  const DeliveryManReviewCardWidget({super.key, required this.reviewModel});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final customer = reviewModel.customer;
    final String name = customer == null
        ? getTranslated('customer_not_available', context)!
        : '${customer.fName ?? ''} ${customer.lName ?? ''}'.trim();

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          LavkooFaceWidget(name: name, address: customer?.imageFullUrl?.path, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 15, color: palette.text)),
              Text('${getTranslated('order_id', context)} #${reviewModel.orderId}',
                  style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText)),
            ]),
          ),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.star_rounded, size: 19, color: palette.accent),
              const SizedBox(width: 3),
              Text('${reviewModel.rating}', style: robotoBold.copyWith(fontSize: 14.5, color: palette.text)),
            ]),
            Text(DayNames.day(context, reviewModel.createdAt),
                style: robotoRegular.copyWith(fontSize: 12.5, height: 1.6, color: palette.mutedText)),
          ]),
        ]),
        if (reviewModel.comment?.isNotEmpty ?? false) ...[
          const SizedBox(height: 12),
          Text(reviewModel.comment!, style: robotoRegular.copyWith(fontSize: 14, height: 1.6, color: palette.text)),
        ],
      ]),
    );
  }
}
