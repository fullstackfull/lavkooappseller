import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_reading_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/order_report_money.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_period_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_series_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The head of the order report: what of the period has reached the shop, day by day, and what is still on
/// its way. A shop that sells in several currencies looks at one of them at a time.
class OrderReportStageWidget extends StatefulWidget {
  const OrderReportStageWidget({
    super.key,
    required this.report,
    required this.money,
    required this.currencies,
    required this.onCurrency,
    required this.export,
  });

  final OrderReportModel report;
  final OrderReportMoney money;
  final List<String> currencies;
  final ValueChanged<String> onCurrency;
  final Widget export;

  @override
  State<OrderReportStageWidget> createState() => _OrderReportStageWidgetState();
}

class _OrderReportStageWidgetState extends State<OrderReportStageWidget> {
  bool _isList = false;

  @override
  Widget build(BuildContext context) {
    final OrderReportMoney money = widget.money;
    final ReportChartModel chart = ReportChartModel(
        labels: widget.report.chart.labels, values: money.values);
    final String? why = widget.report.totalsRefusedBecause;

    return LavkooStageWidget(
      litBy:
          '${money.currencyCode} ${widget.report.period.from} ${widget.report.period.to}',
      buttons: <Widget>[
        if (chart.length > 1)
          LavkooRoundButtonWidget(
            icon: _isList
                ? Icons.bar_chart_rounded
                : Icons.format_list_bulleted_rounded,
            label: getTranslated(
                _isList ? 'show_as_chart' : 'show_as_list', context)!,
            onTap: () => setState(() => _isList = !_isList),
          ),
        widget.export,
      ],
      child: LavkooReadingWidget(
          builder: (BuildContext context, LavkooReading reading) {
        final LavkooPalette palette = LavkooPalette.of(context);
        final int? read = reading.place;

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooStageNameWidget(
                read == null
                    ? getTranslated('settled', context)!
                    : ReportSeriesWidget.nameOf(context, chart, read),
                buttons: chart.length > 1 ? 2 : 1,
                note: ReportPeriodPickerWidget.daysOf(
                    context, widget.report.period),
              ),
              const SizedBox(height: 14),
              if (widget.currencies.length > 1) ...<Widget>[
                LavkooSegmentsWidget<String>(
                  isWide: false,
                  segments: <String, String>{
                    for (final String code in widget.currencies) code: code
                  },
                  chosen: money.currencyCode,
                  onChosen: widget.onCurrency,
                ),
                const SizedBox(height: 14),
              ],
              LavkooCountWidget(
                money.written(
                    context, read == null ? money.settled : chart.values[read]),
                size: 50,
                markColor: palette.accent,
                isUnderFinger: reading.isUnderFinger,
              ),
              const SizedBox(height: 16),
              LavkooSplitBarWidget(parts: <(int, Color)>[
                ((money.settled ?? 0).round(), palette.accent),
                ((money.due ?? 0).round(), palette.strongBorder),
              ]),
              const SizedBox(height: 12),
              _part(context, 'due', money.due, palette.strongBorder),
              if (money.turnover != null)
                _part(context, 'order_amount', money.turnover, null),
              if (chart.length > 1) ...<Widget>[
                const SizedBox(height: 20),
                ReportSeriesWidget(
                  chart: chart,
                  label: getTranslated('settled_over_time', context)!,
                  written: (double amount) => money.written(context, amount),
                  reading: reading,
                  isList: _isList,
                ),
              ],
              if (why != null) ...<Widget>[
                const SizedBox(height: 14),
                Text(getTranslated(why, context) ?? why,
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
              ],
            ]);
      }),
    );
  }

  Widget _part(BuildContext context, String name, double? amount, Color? mark) {
    return Row(children: <Widget>[
      Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
              shape: BoxShape.circle, color: mark ?? Colors.transparent)),
      const SizedBox(width: 9),
      Expanded(
          child: LavkooFactWidget(
              name: getTranslated(name, context)!,
              value: widget.money.written(context, amount))),
    ]);
  }
}
