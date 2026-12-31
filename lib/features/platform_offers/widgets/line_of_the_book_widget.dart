import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One answer in the book of the shop: its day in the margin, what it was about, who gave it and where, and the answer pressed beside it.
class LineOfTheBookWidget extends StatelessWidget {
  const LineOfTheBookWidget(
      {super.key, required this.decision, required this.isFirst});

  final OfferDecisionModel decision;
  final bool isFirst;

  static const double _margin = 74;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
          border:
              isFirst ? null : Border(top: BorderSide(color: palette.border))),
      child: IntrinsicHeight(
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(width: _margin, child: _day(context, palette)),
              Container(
                  width: 1.4, color: palette.accent.withValues(alpha: .55)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 14, 16),
                  child: Row(spacing: 10, children: <Widget>[
                    Expanded(child: _words(context, palette)),
                    _stamp(context, palette),
                  ]),
                ),
              ),
            ]),
      ),
    );
  }

  Widget _day(BuildContext context, LavkooPalette palette) {
    final DateTime? day = DateTime.tryParse(decision.answered.at ?? '');
    if (day == null) return const SizedBox.shrink();
    final String language = Localizations.localeOf(context).languageCode;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Column(children: <Widget>[
        Text('${day.day}',
            style: LavkooType.figure(30, weight: 300, color: palette.text)
                .copyWith(height: 1.1)),
        Text(DateFormat('MMM', language).format(day),
            textAlign: TextAlign.center,
            style: LavkooType.small.copyWith(color: palette.secondText)),
        Text('${day.year}',
            style: LavkooType.axis.copyWith(color: palette.mutedText)),
      ]),
    );
  }

  Widget _words(BuildContext context, LavkooPalette palette) {
    final bool isStanding = decision.source == 'standing';
    final String kind = isStanding
        ? getTranslated('agree_beforehand', context) ?? ''
        : PlatformOfferWords.kindOf(context, isASet: decision.source == 'set');
    final TextStyle quiet =
        LavkooType.note.copyWith(color: palette.mutedText, height: 1.5);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: <Widget>[
          Text(decision.title ?? decision.code ?? kind,
              style: LavkooType.words(15.5, FontWeight.w700, palette.text)
                  .copyWith(height: 1.4)),
          if (decision.title != null)
            Text(listed(context, <String?>[kind, decision.code]), style: quiet),
          Text(
              isStanding
                  ? _bounds(context)
                  : PlatformOfferWords.shareOf(context, decision.shopPercent),
              style: quiet.copyWith(color: palette.secondText)),
          Text(
              PlatformOfferWords.whoAnswered(context, decision.answered,
                  isWithTheDay: false),
              style: quiet),
        ]);
  }

  String _bounds(BuildContext context) => <String>[
        '${getTranslated('the_most_your_shop_pays_of_a_discount', context)}: ${AmountInWords.percent(plainNumber(decision.shopPercent), language: AmountInWords.languageOf(context))}',
        if (decision.discountPercentUpTo != null)
          '${getTranslated('the_largest_discount', context)}: ${AmountInWords.percent(plainNumber(decision.discountPercentUpTo), language: AmountInWords.languageOf(context))}',
        if (decision.until != null)
          '${getTranslated('until', context)}: ${DayNames.day(context, decision.until)}',
      ].join('\n');

  Widget _stamp(BuildContext context, LavkooPalette palette) {
    final (String words, IconData sign, Color ink) =
        switch (decision.decision) {
      'accepted' => ('offer_agreed', Icons.check_rounded, palette.successMark),
      'refused' => ('offer_refused', Icons.close_rounded, palette.mutedText),
      _ => ('offer_ended', Icons.block_rounded, palette.mutedText),
    };

    return LavkooStampWidget(
        words: getTranslated(words, context) ?? '',
        icon: sign,
        color: ink,
        size: 70);
  }
}
