import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/empty_earning_state_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What the shop earned and the commission it gave, over the year, the month or the week.
class TransactionChart extends StatelessWidget {
  const TransactionChart({super.key});

  static const List<String> _periods = <String>[
    'this_year',
    'this_month',
    'this_week'
  ];

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<SellerAnalyticsController>(
      builder: (BuildContext context, SellerAnalyticsController analytics, _) {
        final bool isEmpty = analytics.lim <= 1;

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text(getTranslated('earning_statistic', context)!,
                    style: robotoBold.copyWith(
                        fontSize: 18, color: palette.text)),
              ),
              const SizedBox(height: 12),
              LavkooChoicesWidget<String>(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                choices: <String, String>{
                  for (final String period in _periods)
                    period: getTranslated(period, context) ?? period,
                },
                chosen: _periods[analytics.revenueFilterTypeIndex],
                onChosen: (String period) {
                  analytics.setRevenueFilterName(period);
                  analytics.setRevenueFilterType(_periods.indexOf(period));
                },
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Wrap(spacing: 18, runSpacing: 6, children: <Widget>[
                  _Key(
                      color: palette.primary,
                      label: getTranslated('earnings', context)!),
                  _Key(
                      color: palette.accent,
                      label: getTranslated('commission_given', context)!),
                ]),
              ),
              const SizedBox(height: 10),
              if (isEmpty)
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: EmptyEarningStateWidget())
              else
                SizedBox(
                    height: 230, child: _chart(context, analytics, palette)),
            ]);
      },
    );
  }

  Widget _chart(BuildContext context, SellerAnalyticsController analytics,
      LavkooPalette palette) {
    final List<ChartData> earnings = _points(context, analytics.userEarnings!);
    final List<ChartData> commissions =
        _points(context, analytics.userCommissions!);
    final double duration =
        LavkooMotion.isReducedByDevice(context) ? 0 : 700;
    final TextStyle axis = robotoRegular.copyWith(
        fontSize: Dimensions.fontSizeSmall, color: palette.mutedText);

    return SfCartesianChart(
      plotAreaBorderWidth: 0,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      tooltipBehavior: TooltipBehavior(
          enable: true,
          color: palette.primary,
          textStyle: robotoMedium.copyWith(color: palette.onPrimary)),
      onTooltipRender: (TooltipArgs args) {
        final List<ChartData> touched = args.seriesIndex == 0 ? earnings : commissions;
        final ChartData point = touched[args.pointIndex!.toInt()];
        args.text = '${point.x} : ${PriceConverter.getUnitCurrency(context, point.y)}';
      },
      primaryXAxis: CategoryAxis(
          labelStyle: axis,
          majorGridLines: const MajorGridLines(width: 0),
          majorTickLines: const MajorTickLines(size: 0),
          axisLine: AxisLine(color: palette.border)),
      primaryYAxis: NumericAxis(
          labelStyle: axis,
          numberFormat: NumberFormat.compact(locale: 'en'),
          axisLine: const AxisLine(width: 0),
          majorTickLines: const MajorTickLines(size: 0),
          majorGridLines: MajorGridLines(
              color: palette.border, dashArray: const <double>[4, 4])),
      series: <CartesianSeries<ChartData, String>>[
        SplineAreaSeries<ChartData, String>(
          name: getTranslated('earnings', context)!,
          animationDuration: duration,
          borderColor: palette.primary,
          borderWidth: 2.5,
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                palette.primary.withValues(alpha: .22),
                palette.primary.withValues(alpha: 0),
              ]),
          splineType: SplineType.monotonic,
          dataSource: earnings,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
        ),
        SplineSeries<ChartData, String>(
          name: getTranslated('commission_given', context)!,
          animationDuration: duration,
          color: palette.accent,
          width: 2.5,
          splineType: SplineType.monotonic,
          dataSource: commissions,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
        ),
      ],
    );
  }

  /// The amounts with the name of their day, month or the number of the day in the month: a week comes
  /// as seven amounts and a year as twelve, each after a leading 0.
  List<ChartData> _points(BuildContext context, List<double?> amounts) {
    final names =
        DateFormat.MMM(LavkooType.languageCode).dateSymbols;

    String nameOf(int index) {
      if (index == 0) return '';
      if (amounts.length < 9) return names.STANDALONESHORTWEEKDAYS[index - 1];
      if (amounts.length < 15) return names.STANDALONESHORTMONTHS[index - 1];
      return '$index';
    }

    return <ChartData>[
      for (int index = 0; index < amounts.length; index++)
        ChartData(nameOf(index),
            PriceConverter.convertAmount(amounts[index]!, context)),
    ];
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      Container(
          width: 18,
          height: 4,
          decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(LavkooShape.button))),
      const SizedBox(width: 8),
      Text(label,
          style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: LavkooPalette.of(context).mutedText)),
    ]);
  }
}

class ChartData {
  const ChartData(this.x, this.y);

  final String x;
  final double y;
}
