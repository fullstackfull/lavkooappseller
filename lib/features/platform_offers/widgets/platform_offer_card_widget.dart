import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One offer of the platform: what the discount is, what part of it the shop is asked to pay, who pays now, and the answers there are.
class PlatformOfferCardWidget extends StatelessWidget {
  const PlatformOfferCardWidget({
    super.key,
    required this.offer,
    required this.isBusy,
    required this.onAgree,
    required this.onRefuse,
  });

  final PlatformOfferModel offer;
  final bool isBusy;
  final VoidCallback onAgree;

  /// Refuses an offer that waits, and stops paying for one the shop agreed to.
  final VoidCallback onRefuse;

  /// The width from which the two answers stand side by side with their words in full.
  static const double _roomForTwoButtons = 400;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(
        fontSize: 13, height: 1.5, color: palette.mutedText);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(
                                PlatformOfferWords.nameOf(context, offer),
                                style: robotoBold.copyWith(
                                    fontSize: 16, color: palette.text)),
                          ),
                          Text(
                            offer.code == null || offer.title == null
                                ? PlatformOfferWords.kindOf(context,
                                    isASet: offer.isASet)
                                : '${PlatformOfferWords.kindOf(context, isASet: offer.isASet)} · ${offer.code}',
                            style: quiet,
                          ),
                        ]),
                  ),
                  const SizedBox(width: 10),
                  LavkooPillWidget(
                    text: getTranslated('offer_${offer.state.key}', context) ??
                        '',
                    color: switch (offer.state) {
                      PlatformOfferState.waiting => palette.warning,
                      PlatformOfferState.agreed ||
                      PlatformOfferState.agreedBeforehand =>
                        palette.success,
                      PlatformOfferState.refused => palette.mutedText,
                    },
                  ),
                ]),
            const SizedBox(height: 10),
            ..._terms(context),
            const SizedBox(height: 10),
            _TheShopsPart(offer: offer),
            if (offer.answered != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                    PlatformOfferWords.whoAnswered(context, offer.answered!),
                    style: quiet),
              ),
            const SizedBox(height: 14),
            LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
              final List<Widget> answers = _answers(context);
              if (answers.length == 1 || room.maxWidth < _roomForTwoButtons) {
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: answers);
              }

              return Row(spacing: 10, children: <Widget>[
                for (final Widget answer in answers) Expanded(child: answer)
              ]);
            }),
          ]),
    );
  }

  List<Widget> _terms(BuildContext context) {
    final String? validity = PlatformOfferWords.validityOf(context, offer);

    return <Widget>[
      LavkooFactWidget(
        name: getTranslated('the_discount', context) ?? '',
        value: offer.terms.isFreeDelivery
            ? getTranslated('free_delivery', context)
            : offer.discountPercent != null
                ? '${plainNumber(offer.discountPercent)}%'
                : offer.amounts.discount,
      ),
      if (offer.amounts.maximumDiscount != null)
        LavkooFactWidget(
            name: getTranslated('at_most', context) ?? '',
            value: offer.amounts.maximumDiscount),
      if (offer.amounts.minimumPurchase != null)
        LavkooFactWidget(
            name: getTranslated('min_purchase', context) ?? '',
            value: offer.amounts.minimumPurchase),
      if (validity != null)
        LavkooFactWidget(
            name: getTranslated('valid_on', context) ?? '', value: validity),
      if (offer.terms.market != null)
        LavkooFactWidget(
            name: getTranslated('market', context) ?? '',
            value: MarketNames.ofCode(offer.terms.market, context)),
      if (offer.products.isNotEmpty)
        LavkooFactWidget(
            name: getTranslated('your_products_in_the_set', context) ?? '',
            value: offer.products.join('\n')),
    ];
  }

  List<Widget> _answers(BuildContext context) => <Widget>[
        if (!offer.shopPaysNow)
          FilledButton(
            onPressed: isBusy ? null : onAgree,
            child: Text(getTranslated('agree_to_pay_this_part', context) ?? '',
                textAlign: TextAlign.center),
          ),
        if (offer.state != PlatformOfferState.refused)
          OutlinedButton(
            onPressed: isBusy ? null : onRefuse,
            child: Text(
                getTranslated(
                        offer.shopPaysNow
                            ? 'stop_paying_for_it'
                            : 'refuse_to_pay',
                        context) ??
                    '',
                textAlign: TextAlign.center),
          ),
      ];
}

/// The part the shop is asked for, in words, as a bar beside the platform's part, and who pays today.
class _TheShopsPart extends StatelessWidget {
  const _TheShopsPart({required this.offer});

  final PlatformOfferModel offer;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int shop = offer.shopPercent.round();
    final Color tone = offer.shopPaysNow ? palette.primary : palette.success;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(LavkooShape.inner)),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(PlatformOfferWords.shareOf(context, offer.shopPercent),
                style: robotoBold.copyWith(
                    fontSize: 15, height: 1.4, color: palette.text)),
            if (offer.shopPaysOfEachHundredSold != null)
              Text(
                  PlatformOfferWords.ofEachHundred(
                      context, offer.shopPaysOfEachHundredSold!),
                  style: robotoRegular.copyWith(
                      fontSize: 13, height: 1.5, color: palette.mutedText)),
            const SizedBox(height: 10),
            LavkooSplitBarWidget(parts: <(int, Color)>[
              (shop, palette.primary),
              (100 - shop, palette.accent)
            ]),
            const SizedBox(height: 10),
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                      offer.shopPaysNow
                          ? Icons.handshake_outlined
                          : Icons.shield_outlined,
                      size: 18,
                      color: tone),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      getTranslated(
                              offer.shopPaysNow
                                  ? 'your_shop_pays_its_part_now'
                                  : 'the_platform_pays_all_of_it_now',
                              context) ??
                          '',
                      style: robotoMedium.copyWith(
                          fontSize: 13.5, height: 1.45, color: tone),
                    ),
                  ),
                ]),
          ]),
    );
  }
}
