import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// ONE market's stock reviews, and the asking of a new one (GCC-20 level 2, L2-2).
///
/// **It writes no stock and shows none.** What the shelf holds is the seller's
/// answer, read through the stock and catalogue screens behind their own
/// capabilities; this screen records that the platform asked and shows whether
/// the ask still stands.
///
/// One open ask per product is as many as the server allows, whoever asks, so a
/// second ask is refused with `stock_review_already_open` and the screen says so
/// rather than retrying. A refusal for want of a recent second factor is the one
/// it can clear, with the dialog the export uses.
class PlatformAdminStockReviewsScreen extends StatelessWidget {
  const PlatformAdminStockReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final PlatformAdminFailure? failure = controller.stockReviewsFailure;
        final List<PlatformStockReviewModel>? reviews = controller.stockReviews;

        return RefreshIndicator(
          onRefresh: () => controller.loadStockReviews(force: true),
          color: Theme.of(context).cardColor,
          backgroundColor: Theme.of(context).primaryColor,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            children: [
              PlatformMarketSelector(
                  controller: controller,
                  onChanged: () => controller.loadStockReviews()),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              if (!controller.stockReviewsNeedOneMarket)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: controller.askingAboutProductId == null
                        ? () => _ask(context, controller)
                        : null,
                    icon: const Icon(Icons.add_comment_outlined,
                        size: Dimensions.iconSizeDefault),
                    label: Text(getTranslated(
                        'platform_admin_ask_for_a_stock_review', context)!),
                  ),
                ),
              if (controller.askFailure != null) ...[
                PlatformAdminFailureBanner(failure: controller.askFailure!),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              if (failure != null && reviews != null) ...[
                PlatformAdminFailureBanner(failure: failure),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              ..._body(context, controller, failure, reviews),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _body(
    BuildContext context,
    PlatformAdminController controller,
    PlatformAdminFailure? failure,
    List<PlatformStockReviewModel>? reviews,
  ) {
    if (controller.stockReviewsNeedOneMarket) {
      return [
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Text(
            getTranslated(
                'platform_admin_stock_reviews_choose_market', context)!,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
          ),
        ),
      ];
    }

    if (reviews == null && failure != null) {
      return [
        SizedBox(
          height: 320,
          child: PlatformAdminFailureView(
            failure: failure,
            onRetry: () => controller.loadStockReviews(force: true),
            onBackToAllMarkets: () {
              controller.selectMarket(PlatformMarketCode.all);
              controller.loadStockReviews();
            },
          ),
        ),
      ];
    }

    if (reviews == null) {
      return const [SizedBox(height: 320, child: PlatformAdminLoader())];
    }

    if (reviews.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Text(
            getTranslated('platform_admin_no_stock_reviews', context)!,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
          ),
        ),
      ];
    }

    return [
      for (final PlatformStockReviewModel review in reviews)
        Padding(
          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          child: _StockReviewTile(review: review),
        ),
      if (controller.stockReviewsHaveMore)
        Center(
          child: controller.isLoadingMoreStockReviews
              ? const Padding(
                  padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : TextButton(
                  onPressed: controller.loadMoreStockReviews,
                  child: Text(getTranslated('see_more', context)!),
                ),
        ),
    ];
  }

  /// Asks which product, asks the seller, and -- where the server asked for the
  /// second factor again -- offers the dialog and asks once more.
  Future<void> _ask(
      BuildContext context, PlatformAdminController controller) async {
    final ({int product, String? note})? asked =
        await _askWhichProduct(context);
    if (asked == null || !context.mounted) return;

    final PlatformAdminFailure? failure = await controller.askForAStockReview(
        productId: asked.product, note: asked.note);

    if (failure?.kind != PlatformAdminFailureKind.stepUpRequired ||
        !context.mounted) {
      return;
    }

    final bool? proved = await showPlatformStepUpDialog(context, controller);
    if (proved != true || !context.mounted) return;

    await controller.askForAStockReview(
        productId: asked.product, note: asked.note);
  }

  /// The product to ask about and the note to attach, or null where the operator
  /// closed the dialog. A product is named by its number: the server refuses
  /// anything that is not the id of a row.
  Future<({int product, String? note})?> _askWhichProduct(
      BuildContext context) {
    final TextEditingController product = TextEditingController();
    final TextEditingController note = TextEditingController();

    return showDialog<({int product, String? note})>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(getTranslated(
            'platform_admin_ask_for_a_stock_review', dialogContext)!),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: product,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly
                ],
                decoration: InputDecoration(
                  labelText: getTranslated(
                      'platform_admin_product_number', dialogContext)!,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              TextField(
                controller: note,
                maxLines: 3,
                maxLength: 2000,
                decoration: InputDecoration(
                  labelText: getTranslated(
                      'platform_admin_stock_review_note', dialogContext)!,
                  border: const OutlineInputBorder(),
                ),
              ),
              Text(
                getTranslated('platform_admin_stock_review_writes_no_stock',
                    dialogContext)!,
                style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(dialogContext).hintColor),
              ),
            ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(getTranslated('cancel', dialogContext)!),
          ),
          TextButton(
            onPressed: () {
              final int? given = int.tryParse(product.text.trim());
              final String trimmed = note.text.trim();
              Navigator.of(dialogContext).pop(
                given != null && given > 0
                    ? (product: given, note: trimmed.isEmpty ? null : trimmed)
                    : null,
              );
            },
            child: Text(getTranslated('platform_admin_ask', dialogContext)!),
          ),
        ],
      ),
    ).whenComplete(() {
      product.dispose();
      note.dispose();
    });
  }
}

/// One ask: which product, of which seller, when, and whether it still stands.
class _StockReviewTile extends StatelessWidget {
  final PlatformStockReviewModel review;

  const _StockReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final DateTime? asked = review.requestedAt;
    final String? note = review.note;

    return PlatformAdminPanel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              '${getTranslated('platform_admin_product_number', context)!} #${review.productId}',
              style:
                  robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
            ),
          ),
          PlatformAdminTag(
            label: PlatformAdminTexts.marketName(context, review.market),
            color: Theme.of(context).hintColor,
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(
          '${getTranslated('seller', context)!} #${review.sellerId}',
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
        ),
        if (asked != null) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(
            PlatformAdminTexts.moment(asked),
            style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).hintColor),
          ),
        ],
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(note,
              style:
                  robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
        ],
        const SizedBox(height: Dimensions.paddingSizeSmall),
        // An ask that still stands is what this screen is for, so it carries the
        // app's own colour; one that has been answered is context and goes quiet.
        // Neither is green or red: a closed review is not an approval, and an open
        // one is not a fault.
        PlatformAdminTag(
          label: getTranslated(
            review.open
                ? 'platform_admin_stock_review_open'
                : 'platform_admin_stock_review_closed',
            context,
          )!,
          color: review.open
              ? Theme.of(context).primaryColor
              : Theme.of(context).hintColor,
        ),
      ]),
    );
  }
}
