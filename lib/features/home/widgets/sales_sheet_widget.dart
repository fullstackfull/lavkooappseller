import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chart_list_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_delta_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_heat_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_reading_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_skyline_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

void openTheSales(BuildContext context) =>
    showLavkooSheet<void>(context, (_) => const SalesSheetWidget());

/// What was sold over a week, a month or a year, beside the same time before it: every day can be read,
/// and under it stand what an order is worth, what went back and when people order.
class SalesSheetWidget extends StatefulWidget {
  const SalesSheetWidget({super.key});

  @override
  State<SalesSheetWidget> createState() => _SalesSheetWidgetState();
}

class _SalesSheetWidgetState extends State<SalesSheetWidget> {
  FiguresOver _over = FiguresOver.month;

  void _choose(FiguresOver over) {
    setState(() => _over = over);
    context.read<ShopFiguresController>().readOver(over);
  }

  @override
  Widget build(BuildContext context) {
    final ShopFiguresController controller =
        context.watch<ShopFiguresController>();
    final ShopFigures? figures = controller.over(_over);
    final List<String> currencies = controller.currencies;
    final String? whyUnread = controller.whyUnreadOver(_over);

    return LavkooSheetWidget(
      title: getTranslated('sales', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooSegmentsWidget<FiguresOver>(
            segments: <FiguresOver, String>{
              for (final FiguresOver over in FiguresOver.values)
                over: getTranslated(over.key, context)!,
            },
            chosen: _over,
            onChosen: _choose,
          ),
          if (currencies.length > 1) ...<Widget>[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CurrencyOfTheFiguresWidget(controller: controller),
            ),
          ],
          const SizedBox(height: 20),
          if (figures != null)
            _SalesOver(
              figures: figures,
              money: figures.moneyIn(controller.currency),
              isYear: _over == FiguresOver.year,
            )
          else if (whyUnread != null)
            LavkooUnreadWidget(
                why: getTranslated(whyUnread, context),
                again: () => controller.readOver(_over))
          else
            // As tall as what they wait for, so that the sheet stands still when another period is chosen.
            const LavkooBonesWidget(
                height: 200, count: 3, padding: EdgeInsets.zero),
        ],
      ),
    );
  }
}

/// Which of the shop's currencies its figures are read in. Two of them are never added.
class CurrencyOfTheFiguresWidget extends StatelessWidget {
  const CurrencyOfTheFiguresWidget({super.key, required this.controller});

  final ShopFiguresController controller;

  @override
  Widget build(BuildContext context) => LavkooSegmentsWidget<String>(
        isWide: false,
        height: 42,
        segments: <String, String>{
          for (final String currency in controller.currencies)
            currency: currency,
        },
        chosen: controller.currency!,
        onChosen: controller.choose,
      );
}

class _SalesOver extends StatelessWidget {
  const _SalesOver(
      {required this.figures, required this.money, required this.isYear});

  final ShopFigures figures;
  final MoneyFigures? money;
  final bool isYear;

  @override
  Widget build(BuildContext context) {
    final MoneyFigures? money = this.money;
    if (money == null || money.series.isEmpty) {
      return LavkooEmptyWidget(
          scene: LavkooScene.lipstickChart,
          title: getTranslated('no_sales_in_this_period', context)!);
    }
    final HoursOfOrdering? hours = figures.hours;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Days(figures: figures, money: money),
        const SizedBox(height: 20),
        LavkooFiguresWidget(margin: EdgeInsets.zero, figures: <LavkooFigure>[
          LavkooFigure(
              name: getTranslated('orders', context)!,
              value: '${figures.orders.count}'),
          if (money.paidOrders != null)
            LavkooFigure(
                name: getTranslated('paid_orders', context)!,
                value: '${money.paidOrders}'),
          if (money.averageText != null)
            LavkooFigure(
                name: getTranslated('average_order', context)!,
                value: money.averageText!),
          if (money.backText != null)
            LavkooFigure(
                name: getTranslated('cancelled_and_returned', context)!,
                value: money.backText!,
                color: (money.back ?? 0) > 0
                    ? LavkooPalette.of(context).error
                    : null),
        ]),
        if (hours != null && !hours.isEmpty) ...<Widget>[
          const SizedBox(height: 26),
          Semantics(
            header: true,
            child: Text(getTranslated('when_people_order', context)!,
                style: LavkooType.title
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
          const SizedBox(height: 12),
          _Hours(hours: hours),
        ],
      ],
    );
  }
}

/// The figure of the period and its days, as a chart that a finger reads or as a list.
class _Days extends StatefulWidget {
  const _Days({required this.figures, required this.money});

  final ShopFigures figures;
  final MoneyFigures money;

  @override
  State<_Days> createState() => _DaysState();
}

class _DaysState extends State<_Days> {
  bool _isList = false;

  FiguresPeriod get _period => widget.figures.period;

  MoneyFigures get _money => widget.money;

  String _amount(double? amount) => PriceConverter.amountOfBalance(
      context, amount ?? 0, <String>[_money.currency]);

  String _orders(int place) =>
      getTranslated('orders_of_the_day', context)!.replaceFirst('{orders}',
          '${widget.figures.orders.series.elementAtOrNull(place)?.round() ?? 0}');

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooReadingWidget(
      builder: (BuildContext context, LavkooReading reading) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Expanded(
              child: Text(
                  reading.place == null
                      ? _period.words ?? ''
                      : _period.longLabels[reading.place!],
                  style: LavkooType.label.copyWith(color: palette.secondText)),
            ),
            LavkooRoundButtonWidget(
              size: 44,
              icon: _isList
                  ? Icons.bar_chart_rounded
                  : Icons.format_list_bulleted_rounded,
              label: getTranslated(
                  _isList ? 'show_as_chart' : 'show_as_list', context)!,
              onTap: () => setState(() => _isList = !_isList),
            ),
          ]),
          LavkooCountWidget(
              reading.place == null
                  ? _money.text
                  : _amount(_money.series[reading.place!]),
              size: 50,
              markColor: palette.warning,
              isUnderFinger: reading.isUnderFinger),
          const SizedBox(height: 8),
          SizedBox(height: 26, child: _against(reading.place)),
          const SizedBox(height: 16),
          if (_isList) _list() else _chart(reading),
        ],
      ),
    );
  }

  /// How the whole stands beside the period before it, or a day beside the same day of that period.
  Widget? _against(int? place) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String against(String before) => getTranslated('against_period', context)!
        .replaceFirst('{period}', lavkooApart(before));

    if (place == null) {
      return _money.change == null || _period.before == null
          ? null
          : LavkooDeltaWidget.percent(
              change: _money.change!, against: against(_period.before!));
    }
    final double? before = _money.seriesBefore.elementAtOrNull(place);
    return Text(
        before == null
            ? _orders(place)
            : '${_orders(place)}   ${against(_amount(before))}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: LavkooType.note.copyWith(color: palette.secondText));
  }

  Widget _chart(LavkooReading reading) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int last =
        _money.series.lastIndexWhere((double? amount) => amount != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LavkooSkylineWidget(
          label: getTranslated('sales', context)!,
          chosen: reading.place ?? last,
          onChosen: reading.onChosen,
          onLetGo: reading.onLetGo,
          written: _amount,
          bars: <LavkooBar>[
            for (final (int place, double? value) in _money.series.indexed)
              LavkooBar(
                value: value,
                before: _money.seriesBefore.elementAtOrNull(place),
                wentBack: _money.backSeries.elementAtOrNull(place),
                spoken: lavkooSpoken(<String?>[
                  '${_period.longLabels[place]}: ${_amount(value)}',
                  _orders(place),
                ]),
                name: _isNamed(place, _money.series.length)
                    ? _period.marks[place]
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 14),
        LavkooKeyWidget(marks: <String, Color>{
          getTranslated('sales', context)!: palette.accent,
          getTranslated('the_period_before', context)!: palette.text,
          getTranslated('cancelled_and_returned', context)!: palette.errorMark,
        }),
      ],
    );
  }

  Widget _list() => LavkooChartListWidget(
        order: getTranslated('latest_first', context)!,
        lines: <LavkooChartLine>[
          for (int place = _money.series.length - 1; place >= 0; place--)
            if (_money.series[place] != null)
              LavkooChartLine(
                  name: _period.longLabels[place],
                  figure: _amount(_money.series[place]),
                  note: _orders(place)),
        ],
      );

  /// Every day of a week has room for its name, the months of a year for each third, and a month for the
  /// first day, the middle and the last.
  static bool _isNamed(int place, int places) => places <= 7
      ? true
      : places <= 12
          ? place % 3 == 0
          : place == 0 || place == places ~/ 2 || place == places - 1;
}

class _Hours extends StatelessWidget {
  const _Hours({required this.hours});

  final HoursOfOrdering hours;

  @override
  Widget build(BuildContext context) {
    final Iterable<int> busy = <int>[
      for (int hour = 0; hour < 24; hour++)
        if (hours.orders
            .any((List<int> day) => (day.elementAtOrNull(hour) ?? 0) > 0))
          hour,
    ];

    return LavkooHeatWidget(
      hours: hours.orders,
      days: hours.days,
      firstHour: busy.first,
      lastHour: busy.last,
      tell: (int day, int hour, int orders) => getTranslated(
              'orders_at_this_hour', context)!
          .replaceFirst('{day}', hours.days[day])
          .replaceFirst('{hour}', lavkooApart('${'$hour'.padLeft(2, '0')}:00'))
          .replaceFirst('{orders}', '$orders'),
    );
  }
}
