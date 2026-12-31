import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_delta_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spark_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_doorway.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The markets under each other, so that one is seen beside the next: how its orders went day by day, what it sold in each of
/// its currencies, how many orders that were. A tap puts it in view alone.
class PlatformMarketRows extends StatelessWidget {
  const PlatformMarketRows(
      {super.key,
      required this.markets,
      required this.isOpen,
      required this.onChosen});

  final List<PlatformMarketTrend> markets;
  final bool Function(String market) isOpen;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) {
    return LavkooRowsWidget(
      title: getTranslated('platform_admin_market_by_market', context),
      margin: EdgeInsets.zero,
      children: <Widget>[
        for (final PlatformMarketTrend market in markets)
          _Market(
              market: market,
              isOpen: isOpen(market.market),
              onTap: () => onChosen(market.market)),
      ],
    );
  }
}

class _Market extends StatelessWidget {
  const _Market(
      {required this.market, required this.isOpen, required this.onTap});

  final PlatformMarketTrend market;
  final bool isOpen;
  final VoidCallback onTap;

  /// On a narrow phone and in large letters the drawing gives its room to the words.
  static bool _hasRoomToDraw(BuildContext context) =>
      MediaQuery.sizeOf(context).width >=
      MediaQuery.textScalerOf(context).scale(350);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final PlatformOrdersTrend orders = market.orders;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          highlightColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 16, 12),
              child: Row(children: <Widget>[
                PlatformDoorway.of(market.market, isLit: isOpen, width: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                          PlatformAdminTexts.marketName(context, market.market),
                          style: LavkooType.words(
                              15.5, FontWeight.w700, palette.text)),
                      for (final PlatformSalesTrend sale in market.sales)
                        if (sale.sold != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: LavkooFigureText(
                                  PlatformAdminTexts.codeFirst(sale.sold!, language: AmountInWords.languageOf(context)),
                                  size: 14.5,
                                  weight: 450,
                                  color: palette.secondText,
                                  markColor: palette.warning),
                            ),
                          ),
                    ],
                  ),
                ),
                if (_hasRoomToDraw(context)) ...<Widget>[
                  const SizedBox(width: 10),
                  LavkooSparkWidget(
                      values: orders.perDay, width: 58, height: 26),
                ],
                const SizedBox(width: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 44),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Semantics(
                        label:
                            '${getTranslated('orders', context)}: ${orders.count}',
                        excludeSemantics: true,
                        child: LavkooFigureText(orders.count.grouped,
                            size: 25, weight: 300, color: palette.text),
                      ),
                      if (orders.change != null)
                        LavkooDeltaWidget.percent(change: orders.change!),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
