import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

/// What the orders of a period came to in one kind of money: the whole answer where the shop sells in one
/// currency, one group of it where it sells in several. Nothing here is added up by the app.
class OrderReportMoney {
  const OrderReportMoney({
    required this.settled,
    required this.due,
    required this.values,
    required this.paid,
    this.returned,
    this.total,
    this.turnover,
    this.currencyCode,
  });

  final double? settled;
  final double? due;
  final double? turnover;
  final List<double> values;

  /// By the way it was paid.
  final Map<String, double?> paid;
  final double? returned;
  final double? total;

  /// Null where all of it is the one currency of the shop.
  final String? currencyCode;

  static const Map<String, String> _ways = <String, String>{
    'cash': 'cash_payments',
    'digital': 'digital_payments',
    'wallet': 'wallet',
    'offline': 'offline_payments',
  };

  bool get wasAnythingPaid =>
      paid.values.any((double? amount) => (amount ?? 0) != 0) ||
      (returned ?? 0) != 0;

  static List<OrderReportMoney> of(OrderReportModel report) {
    if (!report.totalsRefused) {
      final ReportPaymentsModel? payments = report.payments;

      return <OrderReportMoney>[
        OrderReportMoney(
          settled: report.settled,
          due: report.due,
          turnover: report.turnover,
          values: report.chart.values,
          paid: <String, double?>{
            'cash_payments': payments?.cash,
            'digital_payments': payments?.digital,
            'wallet': payments?.wallet,
            'offline_payments': payments?.offline,
          },
          returned: payments?.returned,
          total: payments?.total,
        ),
      ];
    }

    return <OrderReportMoney>[
      for (final ReportCurrencyFiguresModel group in report.amountsByCurrency)
        OrderReportMoney(
          currencyCode: group.currencyCode,
          settled: group['settled'],
          due: group['due'],
          values: report.chartByCurrency
                  .where((ReportCurrencySeriesModel series) =>
                      series.currencyCode == group.currencyCode)
                  .firstOrNull
                  ?.values ??
              const <double>[],
          paid: <String, double?>{
            for (final MapEntry<String, String> way in _ways.entries)
              way.value: group[way.key],
          },
          returned: group['returned'],
          total: group['total'],
        ),
    ];
  }

  /// A figure in its own currency; one the server did not give is a dash, never a zero.
  String written(BuildContext context, double? amount) => amount == null
      ? '—'
      : currencyCode == null
          ? PriceConverter.convertPrice(context, amount)
          : PriceConverter.amountOfCurrency(context, amount, currencyCode!);
}
