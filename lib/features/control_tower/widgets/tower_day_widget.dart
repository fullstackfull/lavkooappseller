import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_delta_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the day has brought so far, over the whole of the day before it.
///
/// A change against a day with nothing in it is not written at all: the server sends nothing there, and
/// making one up here would undo the point of it.
class TowerDayWidget extends StatelessWidget {
  const TowerDayWidget({super.key, required this.briefing});

  final DailyBriefingModel briefing;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        litBy: briefing.orders,
        margin: EdgeInsets.zero,
        child: Builder(
          builder: (BuildContext context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooStageNameWidget(getTranslated('revenue_today', context)!,
                  note: getTranslated('so_far_today', context)),
              const SizedBox(height: 6),
              for (final String sold in _soldToday(context))
                LavkooCountWidget(sold, size: _sizeOf(sold)),
              const SizedBox(height: 10),
              _beside(context, _soldYesterday(context), briefing.revenueChange),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: LavkooDottedLineWidget()),
              Row(spacing: 14, children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: <Widget>[
                      Text(getTranslated('orders_today', context)!,
                          style: LavkooType.label
                              .copyWith(color: LavkooPalette.of(context).text)),
                      _beside(context, '${briefing.previousOrders}',
                          briefing.ordersChange),
                    ],
                  ),
                ),
                LavkooFigureText(briefing.orders.grouped, size: 38),
              ]),
            ],
          ),
        ),
      );

  double _sizeOf(String sold) => briefing.revenue == null ? 34 : 48;

  Widget _beside(BuildContext context, String yesterday, double? change) =>
      Wrap(
        spacing: 10,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          if (change != null) LavkooDeltaWidget.percent(change: change),
          Text(
              getTranslated('whole_of_yesterday', context)!
                  .replaceFirst('{figure}', '\u2066$yesterday\u2069'),
              style: LavkooType.small
                  .copyWith(color: LavkooPalette.of(context).mutedText)),
        ],
      );

  /// One amount, or one for each currency where the server does not add them.
  List<String> _soldToday(BuildContext context) =>
      _amounts(context, briefing.revenue, briefing.revenueByCurrency);

  String _soldYesterday(BuildContext context) => _amounts(
          context, briefing.previousRevenue, briefing.previousRevenueByCurrency)
      .join(' + ');

  List<String> _amounts(BuildContext context, double? whole,
          List<CurrencyFiguresModel> parts) =>
      whole != null
          ? <String>[PriceConverter.convertPrice(context, whole)]
          : parts.isEmpty
              ? <String>['—']
              : <String>[
                  for (final CurrencyFiguresModel part in parts)
                    PriceConverter.amountOfBalance(context,
                        part['revenue'] ?? 0, <String>[part.currencyCode])
                ];
}
