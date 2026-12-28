import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/order_report_money.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// By what means the orders were paid, on the receipt of the period: each way with its sum and with how
/// much of the whole it carried.
class OrderReportPaidWidget extends StatelessWidget {
  const OrderReportPaidWidget({super.key, required this.money});

  final OrderReportMoney money;

  static const Map<String, IconData> _icons = <String, IconData>{
    'cash_payments': Icons.payments_outlined,
    'digital_payments': Icons.credit_card_rounded,
    'wallet': Icons.account_balance_wallet_outlined,
    'offline_payments': Icons.receipt_long_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double most = money.paid.values
        .fold(0, (double most, double? amount) => math.max(most, amount ?? 0));

    return LavkooReceiptWidget(
      head: Text(getTranslated('payments_received', context)!,
          style: LavkooType.title.copyWith(color: palette.text)),
      lines: <Widget>[
        for (final MapEntry<String, double?> way in money.paid.entries)
          _way(context, way.key, way.value, most),
        if ((money.returned ?? 0) > 0)
          ReportRowWidget(
            label: 'returned_amount',
            value: '− ${money.written(context, money.returned)}',
            valueColor: palette.error,
          ),
      ],
      // What an order that was edited added or gave back is already in it, so it is not the sum of the lines
      // above and is not worked out here.
      total: LavkooFactWidget(
        name: getTranslated('total_payment', context)!,
        value: money.written(context, money.total),
        isStrong: true,
      ),
    );
  }

  Widget _way(BuildContext context, String name, double? amount, double most) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(spacing: 14, children: <Widget>[
          Icon(_icons[name], size: 22, color: palette.mutedText),
          Expanded(
            child: Column(children: <Widget>[
              LavkooFairLineWidget(
                words: Text(getTranslated(name, context) ?? name,
                    style: LavkooType.label.copyWith(color: palette.text)),
                figure: LavkooFigureText(money.written(context, amount),
                    size: 17, color: palette.text, markColor: palette.accent),
              ),
              const SizedBox(height: 8),
              LavkooSplitBarWidget(height: 5, parts: <(int, Color)>[
                (
                  ((amount ?? 0) / (most == 0 ? 1 : most) * 1000).round(),
                  palette.successMark
                ),
                (
                  1000 -
                      ((amount ?? 0) / (most == 0 ? 1 : most) * 1000).round(),
                  palette.fill
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
