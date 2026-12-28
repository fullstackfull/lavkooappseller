import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_reading_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_skyline_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop earned over the year, the month or the week, standing up from a line, and the
/// commission it gave hanging under it.
class EarningsWidget extends StatelessWidget {
  const EarningsWidget({super.key});

  static const List<String> _periods = <String>[
    'this_year',
    'this_month',
    'this_week'
  ];

  @override
  Widget build(BuildContext context) {
    final SellerAnalyticsController analytics =
        context.watch<SellerAnalyticsController>();

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(getTranslated('earning_statistic', context)!,
                style: LavkooType.title
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
          const SizedBox(height: 14),
          LavkooSegmentsWidget<String>(
            height: 44,
            segments: <String, String>{
              for (final String period in _periods)
                period: getTranslated(period, context)!,
            },
            chosen: _periods[analytics.revenueFilterTypeIndex],
            onChosen: (String period) {
              analytics.setRevenueFilterName(period);
              analytics.setRevenueFilterType(_periods.indexOf(period));
            },
          ),
          const SizedBox(height: 18),
          _earned(context, analytics),
        ],
      ),
    );
  }

  Widget _earned(BuildContext context, SellerAnalyticsController analytics) {
    final List<double?>? earnings = analytics.userEarnings;
    final List<double?>? commissions = analytics.userCommissions;
    final String? refusedBecause = analytics.earningsRefusedBecause;

    if (earnings == null || commissions == null) {
      return LavkooUnreadWidget.line(
        why: analytics.whyNotRead(SellerAnalyticsController.earningsPart),
        again: () => analytics
            .setRevenueFilterName(_periods[analytics.revenueFilterTypeIndex]),
        waiting: const LavkooBonesWidget(
            height: _Earned.height, padding: EdgeInsets.zero),
      );
    }
    if (refusedBecause != null) return _Refused(because: refusedBecause);
    if (earnings
        .followedBy(commissions)
        .every((double? amount) => (amount ?? 0) == 0)) {
      return LavkooEmptyWidget(
          scene: LavkooScene.lipstickChart,
          sceneSize: 120,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          title: getTranslated('no_statistics_generated_yet', context)!);
    }

    return _Earned(earnings: earnings, commissions: commissions);
  }
}

/// Two currencies are not added, and this answer does not know them apart.
class _Refused extends StatelessWidget {
  const _Refused({required this.because});

  final String because;

  @override
  Widget build(BuildContext context) => Text(
      getTranslated(because, context) ?? because,
      style: LavkooType.note
          .copyWith(height: 1.6, color: LavkooPalette.of(context).secondText));
}

class _Earned extends StatelessWidget {
  const _Earned({required this.earnings, required this.commissions});

  /// About as high as it is drawn, so that nothing under it moves much when the answer comes.
  static const double height = 290;

  final List<double?> earnings;
  final List<double?> commissions;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int today = _placeOf(DateTime.now(), earnings.length);

    String amount(double? amount) =>
        PriceConverter.convertPrice(context, amount ?? 0);

    return LavkooReadingWidget(
        builder: (BuildContext context, LavkooReading reading) {
      final int read = reading.place ?? today;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(_nameOf(read, isInFull: true),
              style: LavkooType.label.copyWith(color: palette.secondText)),
          const SizedBox(height: 6),
          Row(children: <Widget>[
            Expanded(
              child: _Amount(
                  name: getTranslated('earnings', context)!,
                  amount: amount(earnings[read])),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Amount(
                  name: getTranslated('commission_given', context)!,
                  amount: amount(commissions.elementAtOrNull(read))),
            ),
          ]),
          const SizedBox(height: 16),
          LavkooSkylineWidget(
            label: getTranslated('earning_statistic', context)!,
            height: 150,
            under: palette.series[0],
            written: amount,
            chosen: read,
            onChosen: reading.onChosen,
            onLetGo: reading.onLetGo,
            bars: <LavkooBar>[
              for (int index = 0; index < earnings.length; index++)
                LavkooBar(
                  value: index > today ? null : earnings[index],
                  wentBack:
                      index > today ? null : commissions.elementAtOrNull(index),
                  spoken:
                      '${_nameOf(index, isInFull: true)}: ${amount(earnings[index])}',
                  name: _isNamed(index) ? _nameOf(index) : null,
                ),
            ],
          ),
          const SizedBox(height: 12),
          LavkooKeyWidget(marks: <String, Color>{
            getTranslated('earnings', context)!: palette.accent,
            getTranslated('commission_given', context)!: palette.series[0],
          }),
        ],
      );
    });
  }

  /// The answer has seven days from Sunday, twelve months, or every day of the month, those to come as
  /// zeros.
  static int _placeOf(DateTime day, int places) => switch (places) {
        7 => day.weekday % 7,
        12 => day.month - 1,
        _ => day.day - 1,
      }
          .clamp(0, places - 1);

  bool _isNamed(int index) => earnings.length <= 7
      ? true
      : earnings.length <= 12
          ? index % 3 == 0
          : index == 0 ||
              index == earnings.length ~/ 2 ||
              index == earnings.length - 1;

  String _nameOf(int index, {bool isInFull = false}) {
    final String language = LavkooType.languageCode;
    final DateTime now = DateTime.now();

    return switch (earnings.length) {
      7 => DateFormat(isInFull ? 'EEEE' : 'E', language)
          .format(DateTime(2023, 1, 1 + index)),
      12 => DateFormat(isInFull ? 'MMMM y' : 'MMMM', language)
          .format(DateTime(now.year, index + 1)),
      _ => DateFormat(isInFull ? 'EEEE d MMMM' : 'd MMMM', language)
          .format(DateTime(now.year, now.month, index + 1)),
    };
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.name, required this.amount});

  final String name;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: LavkooFigureText(amount,
                size: 26, color: palette.text, markColor: palette.warning),
          ),
          Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LavkooType.note.copyWith(color: palette.mutedText)),
        ],
      ),
    );
  }
}
