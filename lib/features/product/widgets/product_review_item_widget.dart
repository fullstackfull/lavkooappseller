import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/image_diaglog_widget.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/features/review/screens/review_reply_widget.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';

class ProductReviewItemWidget extends StatelessWidget {
  final ReviewModel reviewModel;
  final int index;
  final int productId;
  const ProductReviewItemWidget({super.key, required this.reviewModel, required this.index, required this.productId});

  void _reply(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (_)=> ReviewReplyScreen(reviewModel: reviewModel, index: index, productId: productId,)));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText);
    final bool canReply = Provider.of<SplashController>(context, listen: false).configModel!.reviewReplyStatus == true;

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ClipOval(
            child: reviewModel.customer != null
                ? CustomImageWidget(image: "${reviewModel.customer?.imageFullUrl?.path}", width: 40, height: 40, fit: BoxFit.cover)
                : Container(width: 40, height: 40, color: palette.surfaceAlt, child: Icon(Icons.person_outline_rounded, color: palette.mutedText)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                reviewModel.customer != null
                    ? '${reviewModel.customer!.fName ?? ''} ${reviewModel.customer!.lName ?? ''}'
                    : getTranslated('customer_not_available', context)!,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text),
              ),
              Text(
                [
                  if (reviewModel.createdAt != null) DateConverter.formatTimeDateShort(DateTime.parse(reviewModel.createdAt!)),
                  if (reviewModel.orderId != null) '${getTranslated('order', context)!} #${reviewModel.orderId}',
                ].join('  ·  '),
                style: quiet,
              ),
            ]),
          ),
          Icon(Icons.star_rounded, size: 19, color: palette.accent),
          const SizedBox(width: 3),
          Text('${reviewModel.rating ?? 0}', style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
        ]),
        if (reviewModel.comment?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: ReadMoreText(
              reviewModel.comment!,
              trimMode: TrimMode.Line,
              trimLines: 3,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.6, color: palette.text),
              moreStyle: robotoMedium.copyWith(fontSize: 13.5, color: palette.primary),
              lessStyle: robotoMedium.copyWith(fontSize: 13.5, color: palette.primary),
              trimCollapsedText: getTranslated('view_more', context)!,
              trimExpandedText: ' ${getTranslated('view_less', context)!}',
              delimiter: ' ... ',
            ),
          ),
        if (reviewModel.attachmentFullUrl?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final picture in reviewModel.attachmentFullUrl!)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => showDialog(context: context, builder: (ctx) => ImageDialogWidget(imageUrl: '${picture.path}')),
                  child: ClipRRect(borderRadius: BorderRadius.circular(12), child: CustomImageWidget(image: '${picture.path}', width: 56, height: 56, fit: BoxFit.cover)),
                ),
            ]),
          ),
        const Divider(height: 21),
        Row(children: [
          if (canReply)
            TextButton.icon(
              onPressed: () => _reply(context),
              icon: Icon(reviewModel.reply != null ? Icons.mark_chat_read_outlined : Icons.reply_rounded, size: 19),
              label: Text(getTranslated(reviewModel.reply != null ? 'view_reply' : 'review_reply', context)!),
            ),
          const Spacer(),
          Consumer<ProductReviewController>(
            builder: (context, productReviewController, child) {
              final bool isShown = productReviewController.productReviewList[index].status == 1;

              return MergeSemantics(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(getTranslated(isShown ? 'review_is_shown' : 'review_is_hidden', context)!, style: quiet),
                  const SizedBox(width: 6),
                  Semantics(label: getTranslated('statuss', context), child: Switch(
                    value: isShown,
                    onChanged: (bool value) => Provider.of<ProductReviewController>(context, listen: false)
                        .reviewStatusOnOff(context, reviewModel.id, value ? 1 : 0, index, fromProduct: true),
                  )),
                ]),
              );
            },
          ),
        ]),
      ]),
    );
  }
}
