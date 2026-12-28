import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_rate_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a period owes to the tax, in one currency: the sum, each rate as the part of a full circle that it
/// is, and the orders it came from.
class TaxStageWidget extends StatelessWidget {
  const TaxStageWidget({
    super.key,
    required this.report,
    required this.currencyCode,
    required this.onCurrency,
    required this.period,
    required this.buttons,
  });

  final VatReportModel report;

  /// The currency that is looked at; null where the server gives one sum for all.
  final String? currencyCode;
  final ValueChanged<String> onCurrency;
  final String period;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final VatTotals? totals = report.totalsByCurrency
        .where((VatTotals totals) => totals.currencyCode == currencyCode)
        .firstOrNull;

    return LavkooStageWidget(
      litBy: '$currencyCode $period',
      buttons: buttons,
      child: AmountsInWidget(
        currencyCode: currencyCode,
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LavkooStageNameWidget(
                    getTranslated('total_vat_amount', context)!,
                    buttons: buttons.length,
                    note: period),
                const SizedBox(height: 14),
                if (report.totalsByCurrency.length > 1) ...<Widget>[
                  LavkooSegmentsWidget<String>(
                    isWide: false,
                    segments: <String, String>{
                      for (final VatTotals totals in report.totalsByCurrency)
                        totals.currencyCode: totals.currencyCode
                    },
                    chosen: currencyCode,
                    onChosen: onCurrency,
                  ),
                  const SizedBox(height: 14),
                ],
                LavkooCountWidget(
                    PriceConverter.convertPrice(
                        context, totals?.totalTax ?? _number(report.totalTax)),
                    size: 50,
                    markColor: palette.accent),
                const SizedBox(height: 14),
                for (final TypeWiseTaxesList kind
                    in report.typeWiseTaxesList ?? <TypeWiseTaxesList>[])
                  ..._ratesOf(context, kind),
                const LavkooDottedLineWidget(),
                LavkooFactWidget(
                    name: getTranslated('total_orders', context)!,
                    value: '${totals?.totalOrders ?? report.totalOrders ?? 0}'),
                LavkooFactWidget(
                    name: getTranslated('total_order_amount', context)!,
                    value: PriceConverter.convertPrice(
                        context,
                        totals?.totalOrderAmount ??
                            _number(report.totalOrderAmount))),
              ]);
        }),
      ),
    );
  }

  List<Widget> _ratesOf(BuildContext context, TypeWiseTaxesList kind) {
    final List<(TaxItem, double)> rates = <(TaxItem, double)>[
      for (final TaxItem rate in kind.data ?? <TaxItem>[])
        if (rate.amounts.isEmpty)
          (rate, rate.totalAmount ?? 0)
        else
          for (final ({String currencyCode, double amount}) part
              in rate.amounts)
            if (part.currencyCode == currencyCode) (rate, part.amount),
    ];
    if (rates.isEmpty) return const <Widget>[];

    return <Widget>[
      for (final (TaxItem rate, double amount) in rates)
        TaxRateWidget(kind: kind.name, rate: rate, amount: amount),
    ];
  }

  static double _number(Object? value) => double.tryParse('$value') ?? 0;
}
