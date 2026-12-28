import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chart_list_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_reading_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_skyline_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a report counts over its period: a bar for every day, week or month the server named. A finger on
/// the bars reads them one by one; [isList] writes the same down for whoever would rather read.
class ReportSeriesWidget extends StatelessWidget {
  final ReportChartModel chart;
  final String label;
  final String Function(double amount) written;
  final LavkooReading reading;
  final bool isList;
  final double height;

  const ReportSeriesWidget({
    super.key,
    required this.chart,
    required this.label,
    required this.written,
    required this.reading,
    this.isList = false,
    this.height = 132,
  });

  static String nameOf(
          BuildContext context, ReportChartModel chart, int place) =>
      DayNames.ofTheServer(context, chart.labels[place]);

  /// The place that is marked while nobody reads: the last one with something in it.
  static int lastOf(ReportChartModel chart) {
    for (int place = chart.length - 1; place > 0; place--) {
      if (chart.values[place] > 0) return place;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) =>
      isList ? _list(context) : _bars(context);

  Widget _list(BuildContext context) => LavkooChartListWidget(
        order: getTranslated('newest_first', context)!,
        lines: <LavkooChartLine>[
          for (int place = chart.length - 1; place >= 0; place--)
            if (chart.values[place] != 0 || chart.length <= 12)
              LavkooChartLine(
                  name: nameOf(context, chart, place),
                  figure: written(chart.values[place])),
        ],
      );

  Widget _bars(BuildContext context) => LavkooSkylineWidget(
        label: label,
        height: height,
        written: chart.peak > 0 ? written : null,
        chosen: reading.place ?? lastOf(chart),
        onChosen: reading.onChosen,
        onLetGo: reading.onLetGo,
        bars: <LavkooBar>[
          for (int place = 0; place < chart.length; place++)
            LavkooBar(
              value: chart.values[place],
              spoken:
                  '${nameOf(context, chart, place)}: ${written(chart.values[place])}',
              name: _isNamed(place) ? nameOf(context, chart, place) : null,
            ),
        ],
      );

  /// As many names as stand beside each other: all of a week, every third month, three days of a month.
  bool _isNamed(int place) => chart.length <= 7
      ? true
      : chart.length <= 12
          ? place % 3 == 0
          : place == 0 ||
              place == chart.length ~/ 2 ||
              place == chart.length - 1;
}
