import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_sales_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What one market sold in the window, each currency on a line of its own.
///
/// An amount is written as the server sent it and beside its own currency. Two of them are never added here, and a figure
/// the server made across currencies stays in the report, where the rate and the day it rests on are written with it.
class PlatformSalesBlock extends StatelessWidget {
  final PlatformSalesSummary sales;

  /// The company named above this block. A line names its own only where it is another one, or where there are several.
  final String? company;

  const PlatformSalesBlock({super.key, required this.sales, this.company});

  @override
  Widget build(BuildContext context) {
    final List<PlatformSalesRow>? rows = sales.byCurrency;
    if (rows == null) {
      return PlatformFigureNote(
          text: PlatformAdminTexts.noSales(context, sales));
    }

    final LavkooPalette palette = LavkooPalette.of(context);
    final int unpriced = sales.unpricedOrders ?? 0;
    final String? unpricedReason =
        PlatformAdminTexts.reportReason(context, sales.unpricedReason);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('platform_admin_sold_in_window', context)!,
              style: LavkooType.label.copyWith(color: palette.text)),
          if (sales.isNothing)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                  getTranslated('platform_admin_sold_nothing', context)!,
                  style: LavkooType.note
                      .copyWith(height: 1.45, color: palette.mutedText)),
            ),
          for (final PlatformSalesRow row in rows)
            _Sold(
                row: row,
                isNamed: rows.length > 1 ||
                    (row.legalEntity != null && row.legalEntity != company)),
          if (unpriced > 0) ...<Widget>[
            const SizedBox(height: 6),
            PlatformFigureRow(
                label:
                    getTranslated('platform_admin_orders_unpriced', context)!,
                value: '$unpriced'),
            if (unpricedReason != null)
              PlatformFigureNote(text: unpricedReason),
          ],
        ]);
  }
}

/// One amount beside its own currency, and in how many orders it came.
class _Sold extends StatelessWidget {
  final PlatformSalesRow row;
  final bool isNamed;

  const _Sold({required this.row, required this.isNamed});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle about =
        LavkooType.note.copyWith(height: 1.45, color: palette.mutedText);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: MergeSemantics(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: <Widget>[
                    if (row.gross != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: LavkooFigureText(
                            PlatformAdminTexts.money(row.gross!, row.currency, language: AmountInWords.languageOf(context)),
                            size: 30,
                            color: palette.text,
                            markColor: palette.warning),
                      ),
                    if (row.orders != null)
                      Text(Counted.orders.inWords(context, row.orders!),
                          style: about),
                  ],
                ),
              ),
              if (isNamed && row.legalEntity != null)
                LavkooNameText(row.legalEntity!, style: about),
            ]),
      ),
    );
  }
}
