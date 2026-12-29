import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/counted_beads_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/order_report_line_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/order_report_money.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/order_report_paid_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/order_report_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_end_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_export_button_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_period_picker_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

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
    final DateTimeRange? range = await pickLavkooDays(
      context,
      first: DateTime(2020),
      last: DateTime.now(),
      from: reports.customFrom,
      to: reports.customTo,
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

  /// The one that is looked at, where the period holds several.
  String? _currency;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('order_report', context)),
      body: Consumer<ReportController>(
        builder: (BuildContext context, ReportController reports, _) {
          final OrderReportModel? report = reports.orderReport;

          return RefreshIndicator(
            onRefresh: () => reports.getOrderReport(),
            child: NotificationListener<ScrollEndNotification>(
              onNotification: (ScrollEndNotification end) {
                if (end.metrics.extentAfter < 400) reports.readFurtherOrders();
                return false;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 6, bottom: 32),
                children: <Widget>[
                  ReportPeriodPickerWidget(
                    period: report?.period ?? ReportPeriodModel(),
                    selected: reports.orderPeriod,
                    onChanged: (String type) => reports.getOrderReport(dateType: type),
                    onPickRange: () => _pickRange(reports),
                  ),
                  const SizedBox(height: 14),
                  if (report != null)
                    ..._report(context, reports, report)
                  else if (reports.isLoading) ...const <Widget>[
                    LavkooBonesWidget(of: LavkooBones.stage, height: 400),
                    SizedBox(height: 20),
                    LavkooBonesWidget(height: 150, count: 2),
                  ] else
                    LavkooEmptyWidget(
                      scene: LavkooScene.receipt,
                      title: getTranslated('no_report_yet', context)!,
                      note: getTranslated('no_report_yet_note', context),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _export(BuildContext context) => ReportExportButtonWidget(options: <ReportExportOption>[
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
      ]);

  /// A period with two currencies has no one amount: the reason stands with the figures, and each
  /// currency is looked at by itself. It is never written as a zero, which a shop would act on.
  List<Widget> _report(BuildContext context, ReportController reports, OrderReportModel report) {
    final List<OrderReportMoney> all = OrderReportMoney.of(report);
    final OrderReportMoney? money =
        all.where((OrderReportMoney one) => one.currencyCode == _currency).firstOrNull ?? all.firstOrNull;

    return <Widget>[
      if (money != null)
        OrderReportStageWidget(
          report: report,
          money: money,
          currencies: <String>[
            for (final OrderReportMoney one in all)
              if (one.currencyCode != null) one.currencyCode!,
          ],
          onCurrency: (String code) => setState(() => _currency = code),
          export: _export(context),
        ),
      LavkooSectionTitleWidget(
        title: getTranslated('total_orders', context)!,
        trailing: LavkooFigureText(report.total.grouped, size: 24, color: LavkooPalette.of(context).text),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: CountedBeadsWidget(kinds: <CountedBeads>[
          CountedBeads(fill: BeadFill.full, count: report.delivered, name: getTranslated('delivered', context)!),
          CountedBeads(fill: BeadFill.half, count: report.ongoing, name: getTranslated('ongoing', context)!),
          CountedBeads(fill: BeadFill.struck, count: report.canceled, name: getTranslated('canceled', context)!),
        ]),
      ),
      if (money?.wasAnythingPaid ?? false)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
          child: OrderReportPaidWidget(money: money!),
        ),
      if (report.orders.isNotEmpty) ...<Widget>[
        LavkooSectionTitleWidget(
          title: getTranslated('orders', context)!,
          note: getTranslated('newest_first', context),
          padding: const EdgeInsets.fromLTRB(20, 36, 20, 0),
        ),
        for (final (int place, ReportOrderModel order) in report.orders.indexed) ...<Widget>[
          if (place > 0) const Divider(height: 1, indent: 20, endIndent: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OrderReportLineWidget(order: order),
          ),
        ],
        ReportEndWidget(
            shown: report.orders.length, total: report.totalOrderCount, isReading: reports.isReadingFurther),
      ],
    ];
  }
}
