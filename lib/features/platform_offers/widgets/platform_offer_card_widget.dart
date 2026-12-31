import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/hundred_sold_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_name_widget.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// An offer of the platform as the invitation it is: what is given, in a frame of brass, and under it what that costs the shop, drawn
/// on a hundred of its sales, before the two answers it can give. An answer that was given lies on it as a stamp, over the name of who
/// gave it.
class PlatformOfferCardWidget extends StatelessWidget {
  const PlatformOfferCardWidget({
    super.key,
    required this.offer,
    required this.isBusy,
    required this.onAgree,
    required this.onRefuse,
    this.isJustAnswered = false,
  });

  final PlatformOfferModel offer;
  final bool isBusy;
  final VoidCallback onAgree;

  /// Refuses an offer that waits, and stops paying for one the shop agreed to.
  final VoidCallback onRefuse;

  /// Whether the answer was given a moment ago in front of the reader.
  final bool isJustAnswered;

  /// The width from which the two answers stand side by side with their words in full.
  static const double _roomForTwoButtons = 400;

  String _said(BuildContext context, String key) =>
      getTranslated(key, context) ?? '';

  @override
  Widget build(BuildContext context) {
    return LavkooPaperWidget(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _WhatIsOffered(offer: offer),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ..._whatItCosts(context),
                    const SizedBox(height: 16),
                    _whoPaysNow(context),
                    const SizedBox(height: 10),
                    ..._terms(context),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints room) {
                      final List<Widget> answers = _answers(context);
                      if (answers.length == 1 ||
                          room.maxWidth < _roomForTwoButtons) {
                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 10,
                            children: answers);
                      }

                      return Row(spacing: 10, children: <Widget>[
                        for (final Widget answer in answers)
                          Expanded(child: answer)
                      ]);
                    }),
                  ]),
            ),
          ]),
    );
  }

  List<Widget> _whatItCosts(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double? discount = offer.discountPercent;
    final double? ofEachHundred = offer.shopPaysOfEachHundredSold;

    return <Widget>[
      Text(PlatformOfferWords.shareOf(context, offer.shopPercent),
          style: LavkooType.words(17, FontWeight.w800, palette.text)
              .copyWith(height: 1.35)),
      if (ofEachHundred != null)
        Text(PlatformOfferWords.ofEachHundred(context, ofEachHundred),
            style: LavkooType.note.copyWith(
                fontSize: 14.5, height: 1.5, color: palette.secondText)),
      const SizedBox(height: 14),
      if (discount != null)
        HundredSoldWidget(
            discountPercent: discount,
            shopPercent: offer.shopPercent,
            isShopPaying: offer.shopPaysNow)
      else
        LavkooSplitBarWidget(parts: <(int, Color)>[
          (offer.shopPercent.round(), palette.primary),
          (100 - offer.shopPercent.round(), palette.accent),
        ]),
    ];
  }

  Widget _whoPaysNow(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final OfferAnswerModel? answered = offer.answered;
    final (String, IconData, Color)? stamp = switch (offer.state) {
      PlatformOfferState.agreed => (
          'offer_agreed',
          Icons.check_rounded,
          palette.successMark
        ),
      PlatformOfferState.refused => (
          'offer_refused',
          Icons.close_rounded,
          palette.mutedText
        ),
      PlatformOfferState.waiting || PlatformOfferState.agreedBeforehand => null,
    };

    return Row(spacing: 12, children: <Widget>[
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: <Widget>[
              Text(
                _said(
                    context,
                    offer.shopPaysNow
                        ? 'your_shop_pays_its_part_now'
                        : 'the_platform_pays_all_of_it_now'),
                style: LavkooType.words(15, FontWeight.w700,
                        offer.shopPaysNow ? palette.text : palette.success)
                    .copyWith(height: 1.4),
              ),
              if (answered != null)
                Text(PlatformOfferWords.whoAnswered(context, answered),
                    style: LavkooType.note
                        .copyWith(color: palette.mutedText, height: 1.5)),
            ]),
      ),
      if (stamp case (final String words, final IconData sign, final Color ink))
        LavkooStampWidget(
            words: _said(context, words),
            icon: sign,
            color: ink,
            size: 78,
            lands: isJustAnswered),
    ]);
  }

  List<Widget> _terms(BuildContext context) => <Widget>[
        if (offer.amounts.maximumDiscount != null)
          LavkooFactWidget(
              name: _said(context, 'at_most'),
              value: offer.amounts.maximumDiscount),
        if (offer.amounts.minimumPurchase != null)
          LavkooFactWidget(
              name: _said(context, 'min_purchase'),
              value: offer.amounts.minimumPurchase),
        if (offer.terms.market case final String market)
          LavkooFactWidget(
              name: _said(context, 'market'),
              valueWidget: MarketNameWidget(code: market)),
        if (offer.products.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Text(_said(context, 'your_products_in_the_set'),
              style: LavkooType.label
                  .copyWith(color: LavkooPalette.of(context).text)),
          const SizedBox(height: 4),
          Text(offer.products.join('\n'),
              style: LavkooType.note.copyWith(
                  color: LavkooPalette.of(context).secondText, height: 1.7)),
        ],
      ];

  List<Widget> _answers(BuildContext context) => <Widget>[
        if (!offer.shopPaysNow)
          FilledButton(
            onPressed: isBusy ? null : onAgree,
            child: Text(_said(context, 'agree_to_pay_this_part'),
                textAlign: TextAlign.center),
          ),
        if (offer.state != PlatformOfferState.refused)
          OutlinedButton(
            onPressed: isBusy ? null : onRefuse,
            child: Text(
                _said(context,
                    offer.shopPaysNow ? 'stop_paying_for_it' : 'refuse_to_pay'),
                textAlign: TextAlign.center),
          ),
      ];
}

/// The front of the invitation: the discount as large as it is, its name, and the days it holds.
class _WhatIsOffered extends StatelessWidget {
  const _WhatIsOffered({required this.offer});

  final PlatformOfferModel offer;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? validity = PlatformOfferWords.validityOf(context, offer);
    final TextStyle small = LavkooType.small.copyWith(color: palette.mutedText);
    final String? code = offer.title == null ? null : offer.code;

    return CustomPaint(
      painter: _BrassFrame(palette.accent),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
        child: Column(children: <Widget>[
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: <Widget>[
              Text(PlatformOfferWords.kindOf(context, isASet: offer.isASet),
                  style: small),
              if (code != null)
                Text(code,
                    style:
                        small.copyWith(letterSpacing: .6, color: palette.text)),
              if (offer.state == PlatformOfferState.waiting ||
                  offer.state == PlatformOfferState.agreedBeforehand)
                LavkooPillWidget(
                  text:
                      getTranslated('offer_${offer.state.key}', context) ?? '',
                  color: offer.state == PlatformOfferState.waiting
                      ? palette.warning
                      : palette.success,
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (offer.terms.isFreeDelivery)
            Text(getTranslated('free_delivery', context) ?? '',
                textAlign: TextAlign.center,
                style: LavkooType.words(30, FontWeight.w800, palette.text)
                    .copyWith(height: 1.4))
          else if (offer.discountPercent != null)
            LavkooFigureText(AmountInWords.percent(plainNumber(offer.discountPercent), language: AmountInWords.languageOf(context)),
                size: 64,
                weight: 200,
                color: palette.text,
                markColor: palette.accent,
                align: TextAlign.center)
          else if (offer.amounts.discount != null)
            LavkooFigureText(offer.amounts.discount!,
                size: 52,
                weight: 200,
                color: palette.text,
                markColor: palette.accent,
                align: TextAlign.center),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(PlatformOfferWords.nameOf(context, offer),
                textAlign: TextAlign.center,
                style: LavkooType.words(18, FontWeight.w800, palette.text)
                    .copyWith(height: 1.4)),
          ),
          if (validity != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(validity,
                textAlign: TextAlign.center,
                style: LavkooType.note.copyWith(color: palette.mutedText)),
          ],
        ]),
      ),
    );
  }
}

/// A line of brass with corners that turn inwards, as on a printed card.
class _BrassFrame extends CustomPainter {
  const _BrassFrame(this.brass);

  final Color brass;

  static const double _turn = 13;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(_frame((Offset.zero & size).deflate(1)), _line(1.4))
      ..drawPath(_frame((Offset.zero & size).deflate(5)), _line(.7));
  }

  Paint _line(double thick) => Paint()
    ..color = brass
    ..style = PaintingStyle.stroke
    ..strokeWidth = thick;

  Path _frame(Rect box) {
    const Radius turn = Radius.circular(_turn);

    return Path()
      ..moveTo(box.left + _turn, box.top)
      ..lineTo(box.right - _turn, box.top)
      ..arcToPoint(Offset(box.right, box.top + _turn),
          radius: turn, clockwise: false)
      ..lineTo(box.right, box.bottom - _turn)
      ..arcToPoint(Offset(box.right - _turn, box.bottom),
          radius: turn, clockwise: false)
      ..lineTo(box.left + _turn, box.bottom)
      ..arcToPoint(Offset(box.left, box.bottom - _turn),
          radius: turn, clockwise: false)
      ..lineTo(box.left, box.top + _turn)
      ..arcToPoint(Offset(box.left + _turn, box.top),
          radius: turn, clockwise: false);
  }

  @override
  bool shouldRepaint(_BrassFrame old) => old.brass != brass;
}
