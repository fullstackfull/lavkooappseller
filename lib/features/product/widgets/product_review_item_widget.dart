import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/features/review/screens/review_reply_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The voice of one buyer on the page of a product: the words in a bubble, the answer of the shop beneath, and the eye
/// that shows it to other buyers or closes over it.
class ProductReviewItemWidget extends StatelessWidget {
  const ProductReviewItemWidget({
    super.key,
    required this.reviewModel,
    required this.index,
    required this.productId,
  });

  final ReviewModel reviewModel;
  final int index;
  final int productId;

  void _reply(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) => ReviewReplyScreen(
              reviewModel: reviewModel, index: index, productId: productId)));

  @override
  Widget build(BuildContext context) {
    final bool isShown = reviewModel.status == 1;
    final bool canReply =
        context.read<SplashController>().configModel?.reviewReplyStatus == true;
    final String? answer = reviewModel.reply?.replyText;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _who(context),
          const SizedBox(height: 10),
          AnimatedOpacity(
            duration: LavkooMotion.of(context).duration,
            opacity: isShown ? 1 : .5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _words(context),
                if (answer != null) ...<Widget>[
                  const SizedBox(height: 6),
                  LavkooBubbleWidget(
                      isMine: true, child: LavkooNameText(answer, maxLines: 3)),
                ],
              ],
            ),
          ),
          Row(children: <Widget>[
            if (canReply)
              TextButton.icon(
                onPressed: () => _reply(context),
                icon: Icon(
                    answer == null
                        ? Icons.reply_rounded
                        : Icons.mark_chat_read_outlined,
                    size: 19),
                label: Text(getTranslated(
                    answer == null ? 'review_reply' : 'view_reply', context)!),
              ),
            const Spacer(),
            _eye(context, isShown),
          ]),
        ],
      ),
    );
  }

  Widget _who(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name =
        '${reviewModel.customer?.fName ?? ''} ${reviewModel.customer?.lName ?? ''}'
            .trim();

    return Row(children: <Widget>[
      LavkooFaceWidget(
          name: name,
          address: reviewModel.customer?.imageFullUrl?.path,
          size: 44),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooNameText(
                name.isNotEmpty
                    ? name
                    : getTranslated('customer_not_available', context)!,
                maxLines: 1,
                style: LavkooType.label.copyWith(color: palette.text)),
            Text(
                listed(context, <String>[
                  DayNames.day(context, reviewModel.createdAt),
                  if (reviewModel.orderId != null)
                    '${getTranslated('order', context)} ${reviewModel.orderId}',
                ]),
                style: LavkooType.note.copyWith(color: palette.mutedText)),
          ],
        ),
      ),
      const SizedBox(width: 10),
      LavkooStarsWidget(
          rating: (reviewModel.rating ?? 0).toDouble(), size: 17),
    ]);
  }

  Widget _words(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String words = reviewModel.comment?.trim() ?? '';
    final List<String> pictures = <String>[
      for (final picture in reviewModel.attachmentFullUrl ?? const [])
        if (picture.path?.isNotEmpty ?? false) picture.path!,
    ];
    if (words.isEmpty && pictures.isEmpty) return const SizedBox.shrink();
    final TextStyle more =
        LavkooType.label.copyWith(color: palette.accent, height: 1.7);

    return LavkooBubbleWidget(
      isMine: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (words.isNotEmpty)
            ReadMoreText(
              lavkooApart(words),
              trimMode: TrimMode.Line,
              trimLines: 4,
              style: LavkooType.note.copyWith(
                  fontSize: 15, height: 1.7, color: palette.text),
              moreStyle: more,
              lessStyle: more,
              trimCollapsedText: getTranslated('view_more', context)!,
              trimExpandedText: ' ${getTranslated('view_less', context)!}',
              delimiter: ' ... ',
            ),
          if (pictures.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: words.isEmpty ? 0 : 10),
              child: Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                for (final (int at, String url) in pictures.indexed)
                  LavkooPressWidget(
                    onTap: () => showLavkooPhotos(context, pictures, at: at),
                    label:
                        '${getTranslated('image', context)} ${at + 1} / ${pictures.length}',
                    child: LavkooPhotoWidget(url: url, width: 68, height: 68),
                  ),
              ]),
            ),
        ],
      ),
    );
  }

  /// Whether other buyers read it.
  Widget _eye(BuildContext context, bool isShown) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TextButton.icon(
      onPressed: () => context
          .read<ProductReviewController>()
          .reviewStatusOnOff(context, reviewModel.id, isShown ? 0 : 1, index,
              fromProduct: true),
      style: TextButton.styleFrom(
          foregroundColor: isShown ? palette.success : palette.mutedText),
      icon: Icon(
          isShown ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          size: 20),
      label: Text(getTranslated(
          isShown ? 'review_is_shown' : 'review_is_hidden', context)!),
    );
  }
}
