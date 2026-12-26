import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_sales_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.primary.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(LavkooShape.inner),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('platform_admin_sold_in_window', context)!,
                style: robotoMedium.copyWith(
                    fontSize: 13, color: palette.mutedText)),
            if (sales.isNothing)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                    getTranslated('platform_admin_sold_nothing', context)!,
                    style: robotoRegular.copyWith(
                        fontSize: 14, height: 1.5, color: palette.text)),
              ),
            for (final PlatformSalesRow row in rows)
              _Sold(
                  row: row,
                  isNamed: rows.length > 1 ||
                      (row.legalEntity != null && row.legalEntity != company)),
            if (unpriced > 0) ...<Widget>[
              PlatformFigureRow(
                  label:
                      getTranslated('platform_admin_orders_unpriced', context)!,
                  value: '$unpriced'),
              if (unpricedReason != null)
                PlatformFigureNote(text: unpricedReason),
            ],
          ]),
    );
  }
}

class _Sold extends StatelessWidget {
  final PlatformSalesRow row;
  final bool isNamed;

  const _Sold({required this.row, required this.isNamed});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<String> about = <String>[
      if (row.orders != null)
        '${getTranslated('orders', context)!}: ${row.orders}',
      if (isNamed && row.legalEntity != null) row.legalEntity!,
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (row.gross != null)
              Text.rich(
                TextSpan(children: <InlineSpan>[
                  TextSpan(text: '\u2066${row.gross}\u2069'),
                  if (row.currency != null)
                    TextSpan(
                        text: ' ${row.currency}',
                        style: robotoMedium.copyWith(
                            fontSize: 14, color: palette.mutedText)),
                ]),
                style: robotoBold.copyWith(
                    fontSize: 24, height: 1.3, color: palette.primary),
              ),
            if (about.isNotEmpty)
              Text(about.join(' \u00b7 '),
                  style: robotoRegular.copyWith(
                      fontSize: 12.5, height: 1.5, color: palette.mutedText)),
          ]),
    );
  }
}
