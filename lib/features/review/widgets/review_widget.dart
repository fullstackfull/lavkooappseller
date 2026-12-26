import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';

/// A review in the list of them: what was reviewed, how many stars, by whom and in which words, and
/// whether buyers see it and it was answered.
class ReviewWidget extends StatelessWidget {
  final int? index;
  final ReviewModel? reviewModel;
  final bool? isDetails;
  final VoidCallback? onTap;
  const ReviewWidget({super.key, required this.reviewModel, this.isDetails = false, this.index, this.onTap});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ReviewModel review = reviewModel!;
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText);
    final bool canReply = Provider.of<SplashController>(context, listen: false).configModel?.reviewReplyStatus == true;
    final bool isShown = review.status == 1;

    return LavkooCardWidget(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomImageWidget(image: '${review.product?.thumbnailFullUrl?.path}', width: 52, height: 52, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(review.product?.name ?? '', maxLines: isDetails == true ? 3 : 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
              const SizedBox(height: 2),
              Text(
                '${getTranslated('review_id', context)} #${review.id}  ·  ${getTranslated(review.product?.productType, context) ?? ''}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet,
              ),
            ]),
          ),
          const SizedBox(width: 10),
          Icon(Icons.star_rounded, size: 20, color: palette.accent),
          const SizedBox(width: 3),
          Text((review.rating ?? 0).toStringAsFixed(1), style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
        ]),
        if (review.comment?.trim().isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(review.comment!, maxLines: isDetails == true ? null : 2, overflow: isDetails == true ? null : TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 14, height: 1.6, color: palette.text)),
          ),
        const SizedBox(height: 12),
        Row(children: [
          if (review.customer != null) ...[
            ClipOval(child: CustomImageWidget(image: '${review.customer!.imageFullUrl?.path}', width: 26, height: 26, fit: BoxFit.cover)),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              [
                if (review.customer != null) '${review.customer!.fName ?? ''} ${review.customer!.lName ?? ''}'.trim(),
                if (review.createdAt != null) DateConverter.localDateToIsoStringAMPM(DateTime.parse(review.createdAt!)),
              ].join('\n'),
              maxLines: 2, overflow: TextOverflow.ellipsis, style: quiet,
            ),
          ),
          if (canReply && review.reply != null) ...[
            LavkooPillWidget(text: getTranslated('replied', context)!, color: palette.primary),
            const SizedBox(width: 6),
          ],
          LavkooPillWidget(text: getTranslated(isShown ? 'review_is_shown' : 'review_is_hidden', context)!, color: isShown ? palette.success : palette.mutedText),
        ]),
      ]),
    );
  }
}
