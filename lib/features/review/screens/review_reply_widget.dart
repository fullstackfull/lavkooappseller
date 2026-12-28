import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/image_diaglog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';


class ReviewReplyScreen extends StatefulWidget {
  final ReviewModel? reviewModel;
  final int? index;
  final int? productId;
  final bool? formProduct;
  const ReviewReplyScreen({super.key, this.reviewModel, this.index, this.productId, this.formProduct = true});

  @override
  State<ReviewReplyScreen> createState() => _ReviewReplyScreenState();
}

class _ReviewReplyScreenState extends State<ReviewReplyScreen> {

  @override
  void initState() {
    Provider.of<ProductReviewController>(context, listen: false).emptyReplyText();
    super.initState();
  }


  void _send(ProductReviewController review) {
    if (review.reviewReplyController.text.isEmpty) {
      showCustomSnackBarWidget(getTranslated('write_a_review_reply', context), context, isError: false);
    }else{
      review.sendReviewReply(
        context, widget.reviewModel!.id!, widget.productId!,
        review.reviewReplyController.text,
        widget.formProduct!
      );
    }
  }

  void _setShown(bool value) => Provider.of<ProductReviewController>(context, listen: false)
      .reviewStatusOnOff(context, widget.reviewModel!.id, value ? 1 : 0, widget.index, fromProduct: widget.formProduct!);

  @override
  Widget build(BuildContext context) {
    final bool canReply = Provider.of<SplashController>(context, listen: false).configModel!.reviewReplyStatus == true;
    final bool hasReply = widget.reviewModel?.reply != null;

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('review_reply', context)),
      body: Consumer<ProductReviewController>(
          builder: (context, review, _) {
            if(widget.reviewModel?.reply != null){
              review.reviewReplyController.text = widget.reviewModel?.reply?.replyText ?? ' ';
            }
            final bool isShown = (widget.formProduct! ? review.productReviewList[widget.index!].status : review.reviewList[widget.index!].status) == 1;

            return Column(children: [
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
                  _review(context),
                  LavkooCardWidget(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: LavkooSwitchFieldWidget(
                      title: getTranslated('show_the_review', context)!,
                      note: getTranslated('show_the_review_note', context),
                      value: isShown,
                      onChanged: _setShown,
                    ),
                  ),
                  if (canReply)
                    LavkooGroupWidget(
                      title: getTranslated('your_reply', context)!,
                      child: CustomTextFieldWidget(
                        isDescription: true,
                        controller: review.reviewReplyController,
                        textInputType: TextInputType.multiline,
                        maxLine: 5,
                        border: true,
                        hintText: getTranslated('write_your_reply_here', context),
                      ),
                    ),
                ]),
              ),
              if (canReply)
                LavkooBottomBarWidget(children: [
                  LavkooBusyButtonWidget(
                    text: getTranslated(hasReply ? 'update_reply' : 'submit', context)!,
                    isBusy: review.isLoading,
                    onPressed: () => _send(review),
                  ),
                ]),
            ]);
          }
      ),
    );
  }

  Widget _review(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ReviewModel review = widget.reviewModel!;
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomImageWidget(image: '${review.product?.thumbnailFullUrl?.path}', width: 60, height: 60, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(review.product?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, height: 1.45, color: palette.text)),
              if (review.orderId != null) Text('${getTranslated('order_id', context)!} #${review.orderId}', style: quiet),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          LavkooStarsWidget(rating: review.rating ?? 0, size: 19),
          const SizedBox(width: 8),
          Text('${review.rating ?? 0}', style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
        ]),
        if (review.comment?.trim().isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(review.comment!, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.7, color: palette.text)),
          ),
        if (review.attachmentFullUrl?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final picture in review.attachmentFullUrl!)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => showDialog(context: context, builder: (ctx) => ImageDialogWidget(imageUrl: '${picture.path}')),
                  child: ClipRRect(borderRadius: BorderRadius.circular(12), child: CustomImageWidget(image: '${picture.path}', width: 64, height: 64, fit: BoxFit.cover)),
                ),
            ]),
          ),
      ]),
    );
  }
}
