import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The pieces every report page is built from, so the three read as one feature
/// rather than three that happen to sit together.

class ReportCardWidget extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  const ReportCardWidget({super.key, required this.children, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: LavkooShape.paper(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

/// The period chips.
///
/// Highlights what was tapped rather than what the last response echoed, so the
/// selection moves while the new period loads.
class ReportPeriodPickerWidget extends StatelessWidget {
  final ReportPeriodModel period;
  final String selected;
  final ValueChanged<String> onChanged;
  final VoidCallback? onPickRange;

  const ReportPeriodPickerWidget({
    super.key,
    required this.period,
    required this.selected,
    required this.onChanged,
    this.onPickRange,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> types = period.dateTypes.isNotEmpty
        ? period.dateTypes
        : const ['today', 'this_week', 'this_month', 'this_year', 'custom_date'];

    return LavkooChoicesWidget<String>(
      padding: EdgeInsets.zero,
      choices: <String, String>{
        for (final String type in types) type: getTranslated('period_$type', context) ?? type,
      },
      chosen: selected,
      onChosen: (String type) =>
          type == 'custom_date' && onPickRange != null ? onPickRange!() : onChanged(type),
    );
  }
}

class ReportMetricWidget extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;
  const ReportMetricWidget({super.key, required this.title, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: LavkooShape.paper(context, corner: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated(title, context) ?? title,
              maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: palette.mutedText)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value,
                maxLines: 1,
                style: robotoBold.copyWith(
                    fontSize: 19,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: valueColor ?? palette.text)),
          ),
        ]),
      ),
    );
  }
}

/// A bar per bucket, drawn from the series the server sent, with its amounts on the side and the exact
/// one under the finger.
///
/// The server builds that series from the calendar rather than from the rows,
/// so a period with nothing in it draws a flat line — which reads as "nothing
/// sold", not as "no data".
class ReportChartWidget extends StatelessWidget {
  final ReportChartModel chart;
  final String title;

  /// Shown after the title, already in the reader's words rather than a
  /// language key: it carries a currency code when one chart is drawn per
  /// currency, because two series of different money need telling apart.
  final String? subtitle;

  /// How the amount under the finger is written, in the money of the series. Null for a chart of counts.
  final String Function(double amount)? amountText;

  const ReportChartWidget({super.key, required this.chart, required this.title, this.subtitle, this.amountText});

  @override
  Widget build(BuildContext context) {
    if (!chart.hasBars) {
      return const SizedBox();
    }

    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle axis = robotoRegular.copyWith(fontSize: 12, color: palette.mutedText);

    return LavkooGroupWidget(
      margin: EdgeInsets.zero,
      title: getTranslated(title, context) ?? title,
      trailing: subtitle == null
          ? null
          : LavkooPillWidget(text: subtitle!, color: palette.primary),
      child: SizedBox(
        height: 210,
        child: SfCartesianChart(
          plotAreaBorderWidth: 0,
          margin: EdgeInsets.zero,
          tooltipBehavior: TooltipBehavior(
              enable: true,
              header: '',
              color: palette.primary,
              textStyle: robotoMedium.copyWith(color: palette.onPrimary)),
          onTooltipRender: amountText == null
              ? null
              : (TooltipArgs point) {
                  final int index = point.pointIndex!.toInt();
                  point.text = '${DayNames.ofTheServer(context, chart.labels[index])} : ${amountText!(chart.values[index])}';
                },
          primaryXAxis: CategoryAxis(
              labelStyle: axis,
              labelIntersectAction: AxisLabelIntersectAction.hide,
              majorGridLines: const MajorGridLines(width: 0),
              majorTickLines: const MajorTickLines(size: 0),
              axisLine: AxisLine(color: palette.border)),
          primaryYAxis: NumericAxis(
              labelStyle: axis,
              minimum: 0,
              maximum: chart.peak <= 0 ? 1 : null,
              numberFormat: NumberFormat.compact(locale: 'en'),
              axisLine: const AxisLine(width: 0),
              majorTickLines: const MajorTickLines(size: 0),
              majorGridLines: MajorGridLines(color: palette.border, dashArray: const <double>[4, 4])),
          series: <CartesianSeries<int, String>>[
            ColumnSeries<int, String>(
              animationDuration: LavkooMotion.isReducedByDevice(context) ? 0 : 600,
              color: palette.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              width: .62,
              dataSource: <int>[for (int index = 0; index < chart.length; index++) index],
              xValueMapper: (int index, _) => DayNames.ofTheServer(context, chart.labels[index]),
              yValueMapper: (int index, _) => chart.values[index],
            ),
          ],
        ),
      ),
    );
  }
}

class ReportRowWidget extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const ReportRowWidget({super.key, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) => LavkooFactWidget(
      name: getTranslated(label, context) ?? label, value: value, color: valueColor);
}

/// Why there is no one figure, where the figure would have stood.
class ReportRefusalWidget extends StatelessWidget {
  final String reason;
  const ReportRefusalWidget({super.key, required this.reason});

  @override
  Widget build(BuildContext context) =>
      LavkooNoticeWidget(icon: Icons.info_outline_rounded, child: Text(reason));
}
