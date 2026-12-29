import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One review and the word the shop answers it with, written straight into its own bubble. An eye above
/// the bubble hides the review from the buyers or shows it to them.
class ReviewReplyScreen extends StatefulWidget {
  const ReviewReplyScreen(
      {super.key,
      this.reviewModel,
      this.index,
      this.productId,
      this.formProduct = true});

  final ReviewModel? reviewModel;
  final int? index;
  final int? productId;

  /// Opened from the page of a product instead of the list of all reviews.
  final bool? formProduct;

  @override
  State<ReviewReplyScreen> createState() => _ReviewReplyScreenState();
}

class _ReviewReplyScreenState extends State<ReviewReplyScreen> {
  late final ProductReviewController _reviews =
      context.read<ProductReviewController>();
  bool _isEmptyRefused = false;

  @override
  void initState() {
    super.initState();
    _reviews.reviewReplyController.text =
        widget.reviewModel?.reply?.replyText ?? '';
  }

  void _send() {
    final String answer = _reviews.reviewReplyController.text;
    setState(() => _isEmptyRefused = answer.trim().isEmpty);
    if (_isEmptyRefused) return;
    _reviews.sendReviewReply(context, widget.reviewModel!.id!,
        widget.productId!, answer, widget.formProduct!);
  }

  void _setShown(bool isShown) => _reviews.reviewStatusOnOff(
      context, widget.reviewModel!.id, isShown ? 1 : 0, widget.index,
      fromProduct: widget.formProduct!);

  @override
  Widget build(BuildContext context) {
    final bool canReply =
        context.read<SplashController>().configModel!.reviewReplyStatus == true;

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('review_reply', context)),
      body: Consumer<ProductReviewController>(
        builder: (BuildContext context, ProductReviewController review, _) {
          final bool isShown = (widget.formProduct!
                  ? review.productReviewList[widget.index!].status
                  : review.reviewList[widget.index!].status) ==
              1;

          return Column(children: <Widget>[
            Expanded(
              child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  children: <Widget>[
                    ReviewWidget(
                        reviewModel: widget.reviewModel!, isDetails: true),
                    const SizedBox(height: 14),
                    _Facts(review: widget.reviewModel!),
                    const SizedBox(height: 14),
                    LavkooSwitchFieldWidget(
                      title: getTranslated('show_the_review', context)!,
                      note: getTranslated('show_the_review_note', context),
                      value: isShown,
                      onChanged: _setShown,
                    ),
                    if (canReply)
                      _Answer(
                          controller: review.reviewReplyController,
                          fault: _isEmptyRefused
                              ? getTranslated('write_a_review_reply', context)
                              : null),
                  ]),
            ),
            if (canReply)
              LavkooBottomBarWidget(children: <Widget>[
                LavkooBusyButtonWidget(
                  text: getTranslated(
                      widget.reviewModel?.reply == null
                          ? 'submit'
                          : 'update_reply',
                      context)!,
                  isBusy: review.isLoading,
                  onPressed: _send,
                ),
              ]),
          ]);
        },
      ),
    );
  }
}

/// What the review is filed under.
class _Facts extends StatelessWidget {
  const _Facts({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(children: <Widget>[
          LavkooFactWidget(
              name: getTranslated('review_id', context)!,
              value: '#${review.id}'),
          if (review.orderId != null)
            LavkooFactWidget(
                name: getTranslated('order_id', context)!,
                value: '#${review.orderId}'),
          if (review.product?.productType != null)
            LavkooFactWidget(
                name: getTranslated('product_type', context)!,
                value: getTranslated(review.product!.productType, context)!),
        ]),
      );
}

/// The bubble of the shop, open to be written into.
class _Answer extends StatelessWidget {
  const _Answer({required this.controller, required this.fault});

  final TextEditingController controller;
  final String? fault;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    const Radius round = Radius.circular(20);
    InputBorder edge(Color color) => OutlineInputBorder(
        borderRadius: const BorderRadiusDirectional.only(
                topStart: round,
                topEnd: Radius.circular(5),
                bottomStart: round,
                bottomEnd: round)
            .resolve(Directionality.of(context)),
        borderSide: BorderSide(color: color));

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 44, top: 26),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(getTranslated('your_reply', context)!,
                style: LavkooType.label.copyWith(color: palette.success)),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              minLines: 4,
              maxLines: 9,
              keyboardType: TextInputType.multiline,
              style: LavkooType.title.copyWith(
                  fontWeight: FontWeight.w500, height: 1.7, color: palette.text),
              decoration: InputDecoration(
                filled: true,
                fillColor: palette.successSoft,
                hintText: getTranslated('write_your_reply_here', context),
                errorText: fault,
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: edge(palette.border),
                focusedBorder: edge(palette.successMark),
              ),
            ),
          ]),
    );
  }
}
