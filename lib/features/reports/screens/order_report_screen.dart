import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_export_button_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_widgets.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Orders over a period: how many, in what state, worth how much, and paid by
/// what means — the vendor panel's order report, on a phone.
class OrderReportScreen extends StatefulWidget {
  const OrderReportScreen({super.key});

  @override
  State<OrderReportScreen> createState() => _OrderReportScreenState();
}

class _OrderReportScreenState extends State<OrderReportScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<ReportController>(context, listen: false).getOrderReport();
  }

  Future<void> _pickRange(ReportController reports) async {
    final DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: reports.customFrom != null && reports.customTo != null
          ? DateTimeRange(start: reports.customFrom!, end: reports.customTo!)
          : null,
    );

    if (range != null) {
      await reports.getOrderReport(dateType: 'custom_date', from: range.start, to: range.end);
    }
  }

  /// The file must cover the period on screen, so the export carries the same
  /// parameters the report was fetched with.
  Map<String, dynamic> _exportQuery(BuildContext context) {
    final ReportController reports = Provider.of<ReportController>(context, listen: false);
    return {
      'date_type': reports.orderPeriod,
      if (reports.orderPeriod == 'custom_date' && reports.customFrom != null)
        'from': _date(reports.customFrom!),
      if (reports.orderPeriod == 'custom_date' && reports.customTo != null)
        'to': _date(reports.customTo!),
    };
  }

  String _date(DateTime moment) => '${moment.year.toString().padLeft(4, '0')}-'
      '${moment.month.toString().padLeft(2, '0')}-${moment.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('order_report', context),
        isAction: true,
        isTooltip: true,
        // Reuses the app bar's existing trailing slot rather than growing its
        // action chain another branch.
        widget: ReportExportButtonWidget(options: [
          ReportExportOption(
            uri: AppConstants.orderReportExportUri,
            fileName: 'order-report.xlsx',
            label: 'download_excel',
            icon: Icons.table_chart_outlined,
            queryParameters: _exportQuery(context),
          ),
          ReportExportOption(
            uri: AppConstants.orderReportPdfUri,
            fileName: 'order-report.pdf',
            label: 'download_pdf',
            icon: Icons.picture_as_pdf_outlined,
            queryParameters: _exportQuery(context),
          ),
        ]),
      ),
      body: Consumer<ReportController>(
        builder: (context, reports, _) {
          final OrderReportModel? report = reports.orderReport;

          return RefreshIndicator(
            onRefresh: () => reports.getOrderReport(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
              children: [
                ReportPeriodPickerWidget(
                  period: report?.period ?? ReportPeriodModel(),
                  selected: reports.orderPeriod,
                  onChanged: (type) => reports.getOrderReport(dateType: type),
                  onPickRange: () => _pickRange(reports),
                ),
                const SizedBox(height: 14),

                if (report == null)
                  reports.isLoading
                      ? const LavkooBonesWidget(height: 150, count: 4, padding: EdgeInsets.zero)
                      : LavkooEmptyWidget(
                          scene: LavkooScene.receipt,
                          title: getTranslated('no_report_yet', context)!,
                          note: getTranslated('no_report_yet_note', context),
                        )
                else
                  ..._report(context, report),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _report(BuildContext context, OrderReportModel report) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return [
      _panel(context, report),
      const SizedBox(height: 12),
      LavkooFiguresWidget(figures: [
        LavkooFigure(
          name: getTranslated('total_orders', context)!,
          value: '${report.total}',
          icon: Icons.shopping_bag_outlined,
        ),
        LavkooFigure(
          name: getTranslated('delivered', context)!,
          value: '${report.delivered}',
          icon: Icons.check_circle_outline_rounded,
          color: palette.success,
        ),
        LavkooFigure(
          name: getTranslated('ongoing', context)!,
          value: '${report.ongoing}',
          icon: Icons.schedule_rounded,
        ),
        LavkooFigure(
          name: getTranslated('canceled', context)!,
          value: '${report.canceled}',
          icon: Icons.cancel_outlined,
          color: report.canceled > 0 ? palette.error : null,
        ),
      ]),

      // Two currencies in the period and there is no one amount to
      // show, so the reason goes where the figure would have been
      // and each currency is listed under it. The screen must never
      // draw the refusal as 0.00: a zero is a figure a seller acts
      // on, and this one would say they are owed nothing.
      if (report.totalsRefused) ..._perCurrency(context, report),

      if (report.payments?.hasAny ?? false) ...[
        LavkooGroupWidget(
          title: getTranslated('payments_received', context)!,
          child: Column(children: [
            ReportRowWidget(label: 'cash_payments',
                value: PriceConverter.convertPrice(context, report.payments!.cash)),
            ReportRowWidget(label: 'digital_payments',
                value: PriceConverter.convertPrice(context, report.payments!.digital)),
            ReportRowWidget(label: 'wallet',
                value: PriceConverter.convertPrice(context, report.payments!.wallet)),
            ReportRowWidget(label: 'offline_payments',
                value: PriceConverter.convertPrice(context, report.payments!.offline)),
            if (report.payments!.returned > 0)
              ReportRowWidget(
                label: 'returned_amount',
                value: '\u2066- ${PriceConverter.convertPrice(context, report.payments!.returned)}\u2069',
                valueColor: palette.error,
              ),
            const Divider(height: 20),
            // The server has already folded in what an order edit
            // added and taken back what it returned, so this is not
            // the sum of the rows above and must not be recomputed.
            LavkooFactWidget(
              name: getTranslated('total_payment', context)!,
              value: PriceConverter.convertPrice(context, report.payments!.total),
              isStrong: true,
            ),
          ]),
        ),
      ],

      // One chart per currency when there is no one series: the
      // combined values are null and a chart of nulls is a flat
      // line that reads as "nothing sold".
      if (report.totalsRefused)
        ...report.chartByCurrency.map((series) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ReportChartWidget(
                chart: ReportChartModel(labels: report.chart.labels, values: series.values),
                title: 'settled_over_time',
                subtitle: series.currencyCode,
                amountText: (double amount) => PriceConverter.amountOfCurrency(context, amount, series.currencyCode),
              ),
            ))
      else
        ReportChartWidget(
          chart: report.chart,
          title: 'settled_over_time',
          amountText: (double amount) => PriceConverter.convertPrice(context, amount),
        ),

      if (report.orders.isNotEmpty)
        LavkooRowsWidget(
          title: '${getTranslated('orders', context)} (${report.totalOrderCount})',
          margin: const EdgeInsets.only(top: 24),
          children: [for (final order in report.orders) _OrderRowWidget(order: order)],
        ),
    ];
  }

  /// What the orders of the period come to, and how much of it has reached the seller.
  Widget _panel(BuildContext context, OrderReportModel report) {
    final String? days = report.period.isCustom
        ? '${report.period.from ?? ''}  –  ${report.period.to ?? ''}'
        : null;

    return LavkooNightPanelWidget(
      margin: EdgeInsets.zero,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette night = LavkooPalette.of(context);

        if (report.totalsRefused) {
          return LavkooMainFigureWidget(
              name: getTranslated('total_orders', context)!, value: '${report.total}', note: days);
        }
        final double settled = report.settled ?? 0;
        final double due = report.due ?? 0;

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooMainFigureWidget(
            name: getTranslated('order_amount', context)!,
            value: PriceConverter.convertPrice(context, report.turnover ?? 0),
            note: days,
          ),
          const SizedBox(height: 14),
          LavkooSplitBarWidget(parts: [(settled.round(), night.accent), (due.round(), night.surfaceAlt)]),
          const SizedBox(height: 10),
          _part(context, 'settled', settled, night.accent),
          _part(context, 'due', due, night.mutedText),
        ]);
      }),
    );
  }

  Widget _part(BuildContext context, String name, double amount, Color color) {
    return Row(children: [
      Icon(Icons.circle, size: 9, color: color),
      const SizedBox(width: 8),
      Expanded(child: LavkooFactWidget(
        name: getTranslated(name, context)!,
        value: PriceConverter.convertPrice(context, amount),
      )),
    ]);
  }

  /// The amounts of a period that holds more than one currency.
  ///
  /// The reason first, in the seller's language, then one card per currency with
  /// that currency's own real figures — the same shape the statement screen
  /// uses for a ledger holding two currencies. Deliberately not one number with
  /// a footnote: the figure is the thing a seller reads, and there isn't one.
  List<Widget> _perCurrency(BuildContext context, OrderReportModel report) {
    return [
      ReportRefusalWidget(
          reason: getTranslated(report.totalsRefusedBecause!, context) ?? report.totalsRefusedBecause!),
      ...report.amountsByCurrency.map((group) => LavkooGroupWidget(
            title: group.currencyCode,
            child: Column(children: [
              ReportRowWidget(label: 'settled', value: _amount(context, group.currencyCode, group['settled'])),
              ReportRowWidget(label: 'due', value: _amount(context, group.currencyCode, group['due'])),
              const Divider(height: 20),
              ReportRowWidget(label: 'cash_payments', value: _amount(context, group.currencyCode, group['cash'])),
              ReportRowWidget(label: 'digital_payments', value: _amount(context, group.currencyCode, group['digital'])),
              ReportRowWidget(label: 'wallet', value: _amount(context, group.currencyCode, group['wallet'])),
              ReportRowWidget(label: 'offline_payments', value: _amount(context, group.currencyCode, group['offline'])),
              LavkooFactWidget(
                name: getTranslated('total_payment', context)!,
                value: _amount(context, group.currencyCode, group['total']),
                isStrong: true,
              ),
            ]),
          )),
    ];
  }

  /// A figure in its own currency, never converted to the display currency: the
  /// point of the per-currency answer is that these are different kinds of money.
  String _amount(BuildContext context, String currencyCode, double? figure) =>
      figure == null
          ? '\u2014'
          : PriceConverter.amountOfCurrency(context, figure, currencyCode);
}

/// One order: its number, where it stands and what it comes to, then what was taken off it.
class _OrderRowWidget extends StatelessWidget {
  final ReportOrderModel order;
  const _OrderRowWidget({required this.order});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<(String, double)> parts = [
      ('product_discount', order.productDiscount),
      ('coupon_discount', order.couponDiscount),
      ('tax', order.tax),
      ('commission', order.commission),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('#${order.id}', style: robotoBold.copyWith(fontSize: 14.5, color: palette.text)),
          const SizedBox(width: 10),
          Flexible(child: LavkooPillWidget.ofOrder(context,
              status: order.orderStatus,
              text: getTranslated(order.orderStatus ?? '', context) ?? (order.orderStatus ?? ''))),
          const Spacer(),
          Text(PriceConverter.convertPrice(context, order.orderAmount),
              style: robotoBold.copyWith(fontSize: 15.5, color: palette.primary)),
        ]),
        if (parts.any(((String, double) part) => part.$2 > 0))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(spacing: 14, runSpacing: 2, children: [
              for (final (String name, double amount) in parts)
                if (amount > 0)
                  Text('${getTranslated(name, context) ?? name} ${PriceConverter.convertPrice(context, amount)}',
                      style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
            ]),
          ),
      ]),
    );
  }
}
