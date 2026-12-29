import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The first of the products the report is sorted by, as the bottles they are, each as full as its stock,
/// under the line from which the shop calls a stock low. How many stand below it leads.
class StockShelfWidget extends StatelessWidget {
  const StockShelfWidget({
    super.key,
    required this.report,
    required this.isFewestFirst,
    required this.export,
    this.category,
  });

  final StockReportModel report;
  final bool isFewestFirst;
  final String? category;
  final Widget export;

  static const int _onTheShelf = 8;
  static const double _bottle = 76;

  /// At its threshold a bottle is a third full.
  static double levelOf(int left, {required int limit}) =>
      left <= 0 ? 0 : (left / math.max(1, limit * 3)).clamp(.05, 1);

  static LavkooLevel stateOf(StockProductModel product) =>
      product.currentStock <= 0
          ? LavkooLevel.gone
          : product.isLowStock
              ? LavkooLevel.low
              : LavkooLevel.plenty;

  @override
  Widget build(BuildContext context) {
    final bool isLowKnown =
        isFewestFirst || report.products.length >= report.totalSize;

    return LavkooStageWidget(
      litBy: '$isFewestFirst $category',
      buttons: <Widget>[export],
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooStageNameWidget(
                  getTranslated(
                      isLowKnown ? 'running_low' : 'products', context)!,
                  note: category),
              const SizedBox(height: 10),
              Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 8,
                  children: <Widget>[
                    LavkooCountWidget(
                        (isLowKnown ? report.lowStockCount : report.totalSize)
                            .grouped,
                        size: 58),
                    // The list is read piece by piece: as long as every product of it is low there are more of them.
                    if (isLowKnown && !report.isLowStockCounted)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(getTranslated('or_more', context)!,
                            style: LavkooType.title
                                .copyWith(color: palette.secondText)),
                      ),
                  ]),
              if (report.products.isNotEmpty) ...<Widget>[
                const SizedBox(height: 18),
                _shelf(context),
              ],
              const SizedBox(height: 14),
              if (isLowKnown)
                ReportRowWidget(
                    label: 'products', value: '${report.totalSize}'),
              ReportRowWidget(
                  label: 'low_stock_threshold',
                  value: '${report.stockLimit}',
                  valueColor: palette.accent),
            ]);
      }),
    );
  }

  Widget _shelf(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: Column(children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          for (int place = 0; place < _onTheShelf; place++)
            Expanded(
              child: place < report.products.length
                  ? Column(children: <Widget>[
                      LavkooFigureText('${report.products[place].currentStock}',
                          size: 13,
                          color: report.products[place].isLowStock
                              ? palette.accent
                              : palette.secondText),
                      const SizedBox(height: 4),
                      LavkooBottleWidget(
                        height: _bottle,
                        bottle:
                            LavkooBottle.ofProduct(report.products[place].id),
                        level: levelOf(report.products[place].currentStock,
                            limit: report.stockLimit),
                        state: stateOf(report.products[place]),
                      ),
                    ])
                  : const SizedBox(),
            ),
        ]),
        Container(
          height: 5,
          decoration: BoxDecoration(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(4)),
            gradient: LinearGradient(colors: <Color>[
              palette.accent.withValues(alpha: .25),
              palette.accent.withValues(alpha: .8),
              palette.accent.withValues(alpha: .25),
            ]),
          ),
        ),
      ]),
    );
  }
}
