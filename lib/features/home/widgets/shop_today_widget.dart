import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_day_bars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_delta_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_reading_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/sales_sheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop sold today, first on its home: the figure, the days before it that a finger can read,
/// and the month so far.
class ShopTodayWidget extends StatelessWidget {
  const ShopTodayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ShopFiguresController figures =
        context.watch<ShopFiguresController>();
    final ShopFigures? lately = figures.lately;
    final DailyBriefingModel? briefing = figures.briefing;

    if (!figures.wasRead) {
      return const LavkooBonesWidget(
          of: LavkooBones.stage,
          height: 392,
          padding: EdgeInsets.symmetric(horizontal: 16));
    }
    if (figures.whyUnread != null) {
      return LavkooStageWidget(
        child: SizedBox(
          width: double.infinity,
          child: LavkooUnreadWidget(
              why: getTranslated(figures.whyUnread, context),
              again: figures.load),
        ),
      );
    }
    if (lately != null) {
      final MoneyFigures? money = lately.moneyIn(figures.currency);
      if (money == null) return const _NothingSoldYet();

      return LavkooStageWidget(
        litBy: money.currency,
        buttons: <Widget>[
          LavkooRoundButtonWidget(
              icon: Icons.north_east_rounded,
              label: getTranslated('sales_in_detail', context)!,
              onTap: () => openTheSales(context)),
        ],
        child: _Days(figures: figures, lately: lately, money: money),
      );
    }
    if (briefing != null) {
      return LavkooStageWidget(
          child: _DayOfTheBriefing(
              briefing: briefing, currency: figures.currency));
    }
    return const SizedBox.shrink();
  }
}

class _NothingSoldYet extends StatelessWidget {
  const _NothingSoldYet();

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        child: SizedBox(
          width: double.infinity,
          child: LavkooEmptyWidget(
              scene: LavkooScene.lipstickChart,
              title: getTranslated('no_sales_yet', context)!,
              note: getTranslated('no_sales_yet_note', context)),
        ),
      );
}

class _Days extends StatelessWidget {
  const _Days(
      {required this.figures, required this.lately, required this.money});

  final ShopFiguresController figures;
  final ShopFigures lately;
  final MoneyFigures money;

  @override
  Widget build(BuildContext context) {
    final int today =
        money.series.lastIndexWhere((double? amount) => amount != null);
    final int first = math.max(0, today - ShopFiguresController.daysDrawn + 1);
    final MoneyFigures? month =
        figures.over(FiguresOver.month)?.moneyIn(money.currency);

    String amountOf(int day) => PriceConverter.amountOfBalance(
        context, money.series[day] ?? 0, <String>[money.currency]);

    return LavkooReadingWidget(
        builder: (BuildContext context, LavkooReading reading) {
      final int day = reading.place == null ? today : first + reading.place!;
      final bool isToday = day == today;
      final MoneyFigures? soFar = figures.today?.moneyIn(money.currency);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Name(
              isToday
                  ? getTranslated('sales_today', context)!
                  : lately.period.longLabels[day],
              orders: isToday
                  ? figures.today?.orders.count
                  : lately.orders.series.elementAtOrNull(day)?.round()),
          const SizedBox(height: 4),
          LavkooCountWidget(
              isToday ? soFar?.text ?? amountOf(today) : amountOf(day),
              markColor: LavkooPalette.of(context).warning,
              isUnderFinger: reading.isUnderFinger),
          const SizedBox(height: 10),
          _UnderTheFigure(
            change: isToday ? soFar?.change : null,
            against: getTranslated('against_yesterday_by_now', context)!,
            yesterday:
                isToday && today > 0 && (money.series[today - 1] ?? 0) > 0
                    ? amountOf(today - 1)
                    : null,
          ),
          const SizedBox(height: 18),
          LavkooDayBarsWidget(
            label: getTranslated('sales_of_the_last_days', context)!,
            chosen: day - first,
            onChosen: reading.onChosen,
            onLetGo: reading.onLetGo,
            bars: <LavkooBar>[
              for (int index = first; index <= today; index++)
                LavkooBar(
                  value: money.series[index],
                  spoken:
                      '${lately.period.longLabels[index]}: ${amountOf(index)}',
                  name: index == today
                      ? getTranslated('today', context)
                      : index == first || index == (first + today) ~/ 2
                          ? lately.period.marks[index]
                          : null,
                ),
            ],
          ),
          if (month != null) ...<Widget>[
            const SizedBox(height: 14),
            Divider(height: 1, color: LavkooPalette.of(context).border),
            _MonthSoFar(
                period: figures.over(FiguresOver.month)!.period, money: month),
          ],
        ],
      );
    });
  }
}

/// Today as an older server tells it: one figure beside the whole of yesterday, and no days before.
class _DayOfTheBriefing extends StatelessWidget {
  const _DayOfTheBriefing({required this.briefing, required this.currency});

  final DailyBriefingModel briefing;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final String? yesterday = _sold(
        context, briefing.previousRevenue, briefing.previousRevenueByCurrency);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Name(getTranslated('sales_today', context)!, orders: briefing.orders),
        const SizedBox(height: 4),
        LavkooCountWidget(
            _sold(context, briefing.revenue, briefing.revenueByCurrency) ?? '',
            markColor: LavkooPalette.of(context).warning),
        const SizedBox(height: 10),
        _UnderTheFigure(yesterday: yesterday),
      ],
    );
  }

  String? _sold(BuildContext context, double? revenue,
      List<CurrencyFiguresModel> byCurrency) {
    if (revenue != null) return PriceConverter.convertPrice(context, revenue);
    for (final CurrencyFiguresModel sold in byCurrency) {
      if (sold.currencyCode == currency) {
        return PriceConverter.amountOfBalance(
            context, sold['revenue'] ?? 0, <String>[sold.currencyCode]);
      }
    }
    return null;
  }
}

/// Which day the figure is of, and in how many orders it came.
class _Name extends StatelessWidget {
  const _Name(this.words, {this.orders});

  final String words;
  final int? orders;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 52),
      child: Row(children: <Widget>[
        Flexible(
          child: Text(words,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LavkooType.label.copyWith(color: palette.text)),
        ),
        if (orders != null) ...<Widget>[
          const SizedBox(width: 10),
          Text(Counted.orders.inWords(context, orders!),
              style: LavkooType.note.copyWith(color: palette.secondText)),
        ],
      ]),
    );
  }
}

/// How the figure stands beside yesterday.
class _UnderTheFigure extends StatelessWidget {
  const _UnderTheFigure({this.change, this.against, this.yesterday});

  final double? change;
  final String? against;
  final String? yesterday;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return SizedBox(
      height: 26,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: change != null
            ? LavkooDeltaWidget.percent(change: change!, against: against)
            : yesterday != null
                ? MergeSemantics(
                    child: Row(children: <Widget>[
                      Text(getTranslated('yesterday', context)!,
                          style: LavkooType.note
                              .copyWith(color: palette.secondText)),
                      const SizedBox(width: 7),
                      LavkooFigureText(yesterday!,
                          size: 16, weight: 500, color: palette.text),
                    ]),
                  )
                : null,
      ),
    );
  }
}

class _MonthSoFar extends StatelessWidget {
  const _MonthSoFar({required this.period, required this.money});

  final FiguresPeriod period;
  final MoneyFigures money;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: () => openTheSales(context),
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(children: <Widget>[
                  Text(getTranslated('this_month', context)!,
                      style:
                          LavkooType.words(16, FontWeight.w800, palette.text)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: LavkooFigureText(money.text,
                          size: 27,
                          color: palette.text,
                          markColor: palette.warning),
                    ),
                  ),
                ]),
                if (money.change != null) ...<Widget>[
                  const SizedBox(height: 6),
                  LavkooDeltaWidget.percent(
                      change: money.change!,
                      against:
                          getTranslated('against_the_period_before', context)),
                ],
              ]),
        ),
      ),
    );
  }
}
