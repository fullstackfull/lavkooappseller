import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/models/finance_control_models.dart';
import 'package:syriacosmeticsmanger/features/finance_control/widgets/way_of_the_money_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Whether what was sold adds up to what was paid: the verdict, the way of the money of each currency,
/// and the orders whose money stopped on the way.
class ReconciliationPartWidget extends StatelessWidget {
  const ReconciliationPartWidget({super.key, required this.report});

  final ReconciliationModel report;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 40),
      children: <Widget>[
        LavkooStageWidget(
          child: Builder(
            builder: (BuildContext context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(_period(context),
                    style: LavkooType.note
                        .copyWith(color: LavkooPalette.of(context).secondText)),
                const SizedBox(height: 14),
                ...report.totalsRefused
                    ? _eachCurrency(context)
                    : _oneCurrency(context),
              ],
            ),
          ),
        ),
        if (report.linesWithoutEarning.count > 0)
          _gap(context, 'delivered_but_not_recorded',
              report.linesWithoutEarning),
        if (report.earningsWithoutCredit.count > 0)
          _gap(context, 'recorded_but_not_paid_in',
              report.earningsWithoutCredit),
      ],
    );
  }

  String _period(BuildContext context) {
    final DateTime? from = DayNames.dateOnly(report.from);
    final DateTime? to = DayNames.dateOnly(report.to);

    return from == null || to == null
        ? '${report.from} — ${report.to}'
        : DayNames.range(context, from, to);
  }

  List<Widget> _oneCurrency(BuildContext context) => <Widget>[
        _paidIn(context,
            PriceConverter.convertPrice(context, report.credited.amount)),
        const SizedBox(height: 12),
        _Verdict(isRight: report.reconciles),
        const SizedBox(height: 22),
        WayOfTheMoneyWidget(stops: <MoneyStop>[
          MoneyStop(
            name: getTranslated('you_delivered', context)!,
            lines: report.delivered.lines,
            figure:
                PriceConverter.convertPrice(context, report.delivered.gross),
            amount: report.delivered.gross,
          ),
          MoneyStop(
            name: getTranslated('marketplace_recorded', context)!,
            lines: report.recorded.lines,
            figure: report.recorded.isRecorded
                ? PriceConverter.convertPrice(context, report.recorded.net)
                : getTranslated('not_recorded_yet', context)!,
            amount: report.recorded.net,
            kept: report.recorded.commission,
          ),
          MoneyStop(
            name: getTranslated('paid_into_your_balance', context)!,
            lines: report.credited.entries,
            figure:
                PriceConverter.convertPrice(context, report.credited.amount),
            amount: report.credited.amount,
          ),
        ]),
        const SizedBox(height: 14),
        _key(context),
      ];

  /// Two currencies have no total, and a refusal is never written as 0.00.
  List<Widget> _eachCurrency(BuildContext context) {
    final String why = report.totalsRefusedBecause!;

    return <Widget>[
      for (final String code in report.currencies) ...<Widget>[
        ..._wayOf(context, code),
        const LavkooDottedLineWidget(height: 40),
      ],
      _key(context),
      const SizedBox(height: 10),
      Text(getTranslated(why, context) ?? why,
          style: LavkooType.note
              .copyWith(color: LavkooPalette.of(context).mutedText)),
    ];
  }

  List<Widget> _wayOf(BuildContext context, String code) {
    CurrencyFiguresModel? of(List<CurrencyFiguresModel> side) => side
        .where((CurrencyFiguresModel group) => group.currencyCode == code)
        .firstOrNull;
    String figure(double? amount) => amount == null
        ? '—'
        : PriceConverter.amountOfCurrency(context, amount, code);
    final CurrencyFiguresModel? delivered = of(report.deliveredByCurrency);
    final CurrencyFiguresModel? recorded = of(report.recordedByCurrency);
    final CurrencyFiguresModel? credited = of(report.creditedByCurrency);
    final double? paidIn = credited?['amount'];

    return <Widget>[
      _paidIn(
          context,
          paidIn == null
              ? code
              : PriceConverter.amountOfBalance(
                  context, paidIn, <String>[code])),
      const SizedBox(height: 18),
      WayOfTheMoneyWidget(stops: <MoneyStop>[
        MoneyStop(
          name: getTranslated('you_delivered', context)!,
          lines: (delivered?['lines'] ?? 0).toInt(),
          figure: figure(delivered?['gross']),
          amount: delivered?['gross'],
        ),
        MoneyStop(
          name: getTranslated('marketplace_recorded', context)!,
          lines: (recorded?['lines'] ?? 0).toInt(),
          figure: report.recorded.isRecorded
              ? figure(recorded?['net'])
              : getTranslated('not_recorded_yet', context)!,
          amount: recorded?['net'],
          kept: recorded?['commission'],
        ),
        MoneyStop(
          name: getTranslated('paid_into_your_balance', context)!,
          lines: (credited?['entries'] ?? 0).toInt(),
          figure: figure(paidIn),
          amount: paidIn,
        ),
      ]),
    ];
  }

  Widget _paidIn(BuildContext context, String amount) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(getTranslated('paid_into_your_balance', context)!,
          style: LavkooType.title.copyWith(color: palette.text)),
      const SizedBox(height: 4),
      LavkooCountWidget(amount, size: 40, markColor: palette.accent),
    ]);
  }

  Widget _key(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooKeyWidget(marks: <String, Color>{
      getTranslated('your_share', context)!: palette.successMark,
      getTranslated('marketplace_commission', context)!: palette.accent,
    });
  }

  /// The orders whose money stopped at one of the hand-overs: every row names one the seller can go and
  /// look at, which is what makes the number checkable rather than believable.
  Widget _gap(BuildContext context, String name, ReconciliationGap gap) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: LavkooReceiptWidget(
        head: LavkooFairLineWidget(
          words: Text(getTranslated(name, context) ?? name,
              style: LavkooType.title.copyWith(color: palette.text)),
          figure: LavkooFigureText(gap.count.grouped,
              size: 26, color: palette.warning),
        ),
        lines: <Widget>[
          for (final Map<String, dynamic> row in gap.sample) _row(context, row),
        ],
        total: report.totalsRefused
            ? null
            : LavkooFactWidget(
                name: getTranslated('total', context)!,
                value: PriceConverter.convertPrice(context, gap.amount),
                isStrong: true,
                color: palette.warning),
      ),
    );
  }

  Widget _row(BuildContext context, Map<String, dynamic> row) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int? order = int.tryParse('${row['order_id']}');

    return InkWell(
      onTap: order == null
          ? null
          : () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => OrderDetailsScreen(orderId: order))),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LavkooShape.touch),
        child: Align(
          heightFactor: 1,
          child: LavkooFairLineWidget(
            words: Text('#${row['order_id'] ?? ''}',
                textDirection: TextDirection.ltr,
                style: LavkooType.figure(17, weight: 500, color: palette.text)),
            figure: row['amount'] == null
                ? Text(DayNames.day(context, row['created_at']),
                    style: LavkooType.note.copyWith(color: palette.secondText))
                : LavkooFigureText(
                    PriceConverter.convertPrice(
                        context, double.tryParse('${row['amount']}') ?? 0),
                    size: 17,
                    color: palette.text),
          ),
        ),
      ),
    );
  }
}

/// Whether the period adds up, in words and with a mark.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.isRight});

  final bool isRight;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color colour = isRight ? palette.success : palette.warning;

    return Row(spacing: 9, children: <Widget>[
      Icon(isRight ? Icons.verified_outlined : Icons.warning_amber_rounded,
          size: 21, color: colour),
      Expanded(
        child: Text(
          getTranslated(
              isRight ? 'everything_adds_up' : 'something_does_not_add_up',
              context)!,
          style: LavkooType.label.copyWith(fontSize: 15, color: palette.text),
        ),
      ),
    ]);
  }
}
