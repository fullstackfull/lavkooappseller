import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One voice: who said it and when, the words in a bubble with the product they are about, and beneath it
/// the answer of the shop where there is one.
class ReviewWidget extends StatelessWidget {
  const ReviewWidget({
    super.key,
    required this.reviewModel,
    this.isDetails = false,
    this.onTap,
  });

  final ReviewModel reviewModel;

  /// On its own page nothing is cut and the pictures are there.
  final bool isDetails;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool canReply = context
            .read<SplashController>()
            .configModel
            ?.reviewReplyStatus ==
        true;
    final String? answer = reviewModel.reply?.replyText;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Speaker(review: reviewModel),
          const SizedBox(height: 8),
          LavkooPressWidget(
            onTap: onTap,
            child: _Said(review: reviewModel, isWhole: isDetails),
          ),
          if (!isDetails && canReply)
            answer == null
                ? Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: onTap,
                      icon: const Icon(Icons.reply_rounded, size: 18),
                      label: Text(getTranslated('reply', context)!),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LavkooBubbleWidget(
                      isMine: true,
                      child: Text(lavkooApart(answer),
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                  ),
        ]);
  }
}

class _Speaker extends StatelessWidget {
  const _Speaker({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name =
        '${review.customer?.fName ?? ''} ${review.customer?.lName ?? ''}'
            .trim();
    final bool isShown = review.status == 1;

    return Row(children: <Widget>[
      LavkooFaceWidget(
          name: name, address: review.customer?.imageFullUrl?.path, size: 40),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                  name.isEmpty ? getTranslated('customer', context)! : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.label.copyWith(color: palette.text)),
              Text(DayNames.day(context, review.createdAt),
                  style: LavkooType.note
                      .copyWith(fontSize: 13, color: palette.mutedText)),
            ]),
      ),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
        LavkooStarsWidget(rating: review.rating ?? 0, size: 17),
        if (!isShown)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
              Icon(Icons.visibility_off_outlined,
                  size: 15, color: palette.warning),
              const SizedBox(width: 5),
              Text(getTranslated('review_is_hidden', context)!,
                  style: LavkooType.note
                      .copyWith(fontSize: 13, color: palette.warning)),
            ]),
          ),
      ]),
    ]);
  }
}

/// The words of the buyer, the pictures sent with them and the product they are about.
class _Said extends StatelessWidget {
  const _Said({required this.review, required this.isWhole});

  final ReviewModel review;
  final bool isWhole;

  static const Radius _round = Radius.circular(20);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String words = review.comment?.trim() ?? '';
    final List<String> pictures = <String>[
      for (final ImageFullUrl picture
          in review.attachmentFullUrl ?? const <ImageFullUrl>[])
        if (picture.path?.isNotEmpty ?? false) picture.path!,
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: palette.border),
        borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(5),
            topEnd: _round,
            bottomStart: _round,
            bottomEnd: _round),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (words.isNotEmpty) ...<Widget>[
              Text(lavkooApart(words),
                  maxLines: isWhole ? null : 3,
                  overflow: isWhole ? null : TextOverflow.ellipsis,
                  style: LavkooType.title.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.7,
                      color: palette.text)),
              const SizedBox(height: 12),
            ],
            if (pictures.isNotEmpty) ...<Widget>[
              _Pictures(urls: pictures, size: isWhole ? 76 : 48),
              const SizedBox(height: 12),
            ],
            Row(children: <Widget>[
              LavkooPhotoWidget.arched(
                  url: '${review.product?.thumbnailFullUrl?.path}', size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Text(review.product?.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.note
                        .copyWith(height: 1.45, color: palette.secondText)),
              ),
            ]),
          ]),
    );
  }
}

class _Pictures extends StatelessWidget {
  const _Pictures({required this.urls, required this.size});

  final List<String> urls;
  final double size;

  @override
  Widget build(BuildContext context) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final (int index, String url) in urls.indexed)
              LavkooPressWidget(
                onTap: () => showLavkooPhotos(context, urls, at: index),
                label: getTranslated('image', context),
                child: LavkooPhotoWidget(url: url, width: size, height: size),
              ),
          ]);
}
