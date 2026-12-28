import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_asked_bottle.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_name.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_stock_review_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// ONE market's stock reviews, and the asking of a new one (GCC-20 level 2, L2-2).
///
/// **It writes no stock and shows none.** What the shelf holds is the seller's
/// answer, read through the stock and catalogue screens behind their own
/// capabilities; this screen records that the platform asked and shows whether
/// the ask still stands.
///
/// One open ask per product is as many as the server allows, whoever asks, so a
/// second ask is refused with `stock_review_already_open` and the screen says so
/// rather than retrying. The asking itself is [PlatformStockReviewSheet].
class PlatformAdminStockReviewsScreen extends StatelessWidget {
  const PlatformAdminStockReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final List<PlatformStockReviewModel>? reviews =
              controller.stockReviews;
          final bool isOfOneMarket = !controller.stockReviewsNeedOneMarket;

          return Column(children: <Widget>[
            Expanded(
              child: PlatformWatchedPage(
                controller: controller,
                load: controller.loadStockReviews,
                isRead: reviews != null,
                failure: controller.stockReviewsFailure,
                chooseOneMarket: isOfOneMarket
                    ? null
                    : getTranslated(
                        'platform_admin_stock_reviews_choose_market', context)!,
                children: reviews == null
                    ? const <Widget>[]
                    : _list(context, controller, reviews),
              ),
            ),
            if (isOfOneMarket)
              PlatformFormFoot(
                text: getTranslated(
                    'platform_admin_ask_for_a_stock_review', context)!,
                icon: Icons.chat_bubble_outline_rounded,
                isBusy: controller.askingAboutProductId != null,
                onPressed: () => PlatformStockReviewSheet.show(context),
              ),
          ]);
        },
      );

  /// The asks that still wait come first: they are what this page is opened for.
  static List<Widget> _list(
      BuildContext context,
      PlatformAdminController controller,
      List<PlatformStockReviewModel> reviews) {
    final LavkooPalette palette = LavkooPalette.of(context);
    if (reviews.isEmpty) {
      return <Widget>[
        PlatformAdminEmpty(
            scene: LavkooScene.bottleLow,
            text: getTranslated('platform_admin_no_stock_reviews', context)!),
      ];
    }

    return <Widget>[
      for (final bool isOpen in const <bool>[true, false])
        if (reviews.any(
            (PlatformStockReviewModel review) => review.open == isOpen)) ...<
            Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 14),
            child: Text(
                getTranslated(
                    isOpen
                        ? 'platform_admin_stock_review_open'
                        : 'platform_admin_stock_review_closed',
                    context)!,
                style: LavkooType.words(18, FontWeight.w800, palette.text)),
          ),
          for (final PlatformStockReviewModel review in reviews.where(
              (PlatformStockReviewModel review) => review.open == isOpen))
            _Question(review: review),
          const SizedBox(height: 14),
        ],
      if (controller.stockReviewsHaveMore)
        PlatformMoreWidget(
            isLoading: controller.isLoadingMoreStockReviews,
            onMore: controller.loadMoreStockReviews,
            words: getTranslated('see_more', context)),
    ];
  }
}

/// One ask as it hangs on the bottle it is about: which product, of which seller, when and what was written. While it
/// waits nobody knows how much is in the bottle.
class _Question extends StatelessWidget {
  final PlatformStockReviewModel review;

  const _Question({required this.review});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? asked = review.requestedAt;
    final String note = review.note?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        PlatformAskedBottle(isWaiting: review.open),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                    '${getTranslated('platform_admin_product_number', context)!}: ${review.productId}',
                    style: LavkooType.words(16, FontWeight.w800, palette.text)
                        .copyWith(height: 1.4)),
                Text('${getTranslated('seller', context)!} #${review.sellerId}',
                    style:
                        LavkooType.note.copyWith(color: palette.secondText)),
                if (asked != null)
                  Text(PlatformAdminTexts.moment(asked),
                      style:
                          LavkooType.note.copyWith(color: palette.mutedText)),
                const SizedBox(height: 4),
                PlatformMarketNameWidget(review.market),
                if (note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: LavkooPaperWidget(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      child: LavkooNameText(note,
                          style: LavkooType.words(
                                  14, FontWeight.w500, palette.text)
                              .copyWith(height: 1.55)),
                    ),
                  ),
              ]),
        ),
      ]),
    );
  }
}
