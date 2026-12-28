import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_pricing_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_end_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_roll_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/vat_filter_bottomsheet.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/report_export_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The tax the shop has taken with its orders: what it comes to at each rate, and the orders printed one
/// under the other on one roll of paper.
class VatReportScreen extends StatefulWidget {
  const VatReportScreen({super.key});

  @override
  State<VatReportScreen> createState() => _VatReportScreenState();
}

class _VatReportScreenState extends State<VatReportScreen> {
  String? _currency;

  @override
  void initState() {
    super.initState();

    final VatController vatController = context.read<VatController>();
    vatController.resetReviewData(isUpdate: false);
    vatController.getVatReportList(1);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VatController>(
        builder: (BuildContext context, VatController vatController, _) {
      final VatReportModel? report = vatController.vatReportModel;
      final bool isEmpty = report != null &&
          (report.typeWiseTaxesList?.isEmpty ?? true) &&
          (report.orderTransactions?.isEmpty ?? true);

      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('vat_report', context)),
        body: report == null
            ? LavkooUnreadWidget(
                why: vatController.whyNotRead(),
                again: () => vatController.getVatReportList(1),
                waiting: const SingleChildScrollView(
                  physics: NeverScrollableScrollPhysics(),
                  child: Column(children: <Widget>[
                    LavkooBonesWidget(of: LavkooBones.stage, height: 340),
                    LavkooBonesWidget(of: LavkooBones.row, count: 5),
                  ]),
                ),
              )
            : isEmpty
                ? _nothing(context, vatController)
                : _roll(context, vatController, report),
      );
    });
  }

  Widget _nothing(BuildContext context, VatController vatController) {
    final bool isFiltered = vatController.isFilterActive ?? false;

    return Center(
      child: LavkooEmptyWidget(
        scene: LavkooScene.receipt,
        title: getTranslated('no_tax_report_found', context)!,
        note: getTranslated(
            isFiltered ? 'choose_another_period' : 'no_tax_report_note',
            context),
        action: isFiltered
            ? OutlinedButton.icon(
                onPressed: () => _choosePeriod(context),
                icon: const Icon(Icons.calendar_month_rounded, size: 20),
                label: Text(getTranslated('select_date', context)!),
              )
            : null,
      ),
    );
  }

  Widget _roll(BuildContext context, VatController vatController,
      VatReportModel report) {
    final List<OrderTransactions> orders =
        report.orderTransactions ?? <OrderTransactions>[];

    return RefreshIndicator(
      onRefresh: () => _read(vatController, 1),
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (ScrollEndNotification end) {
          if (end.metrics.extentAfter < 400) _readFurther(vatController, report);
          return false;
        },
        child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 6, bottom: 32),
            children: <Widget>[
              TaxStageWidget(
                report: report,
                currencyCode: _currencyOf(report),
                onCurrency: (String code) => setState(() => _currency = code),
                period: _period(context, vatController),
                buttons: <Widget>[
                  if (orders.isNotEmpty)
                    LavkooRoundButtonWidget(
                      icon: Icons.ios_share_rounded,
                      label: getTranslated('export_csv', context)!,
                      onTap: () => _export(context, orders),
                    ),
                  LavkooRoundButtonWidget(
                    icon: Icons.calendar_month_rounded,
                    label: getTranslated('filter_date', context)!,
                    count: vatController.isFilterActive ?? false ? 1 : 0,
                    onTap: () => _choosePeriod(context),
                  ),
                ],
              ),
              if (orders.isNotEmpty) ...<Widget>[
                const SizedBox(height: 30),
                TaxRollWidget(orders: orders),
                const SizedBox(height: 18),
                ReportEndWidget(
                  shown: orders.length,
                  total: report.totalOrders ?? orders.length,
                  isReading: _isReadingFurther,
                ),
              ],
            ]),
      ),
    );
  }

  String? _currencyOf(VatReportModel report) {
    final Iterable<String> codes =
        report.totalsByCurrency.map((VatTotals totals) => totals.currencyCode);

    return codes.contains(_currency) ? _currency : codes.firstOrNull;
  }

  String _period(BuildContext context, VatController vatController) {
    final DateTime? from = vatController.startDate;
    final DateTime? to = vatController.endDate;
    final bool isChosen = vatController.isFilterActive ?? false;

    return isChosen && from != null && to != null
        ? DayNames.range(context, from, to)
        : getTranslated('any_date', context)!;
  }

  void _choosePeriod(BuildContext context) =>
      showLavkooSheet<void>(context, (_) => const VatFilterBottomSheet());

  bool _isReadingFurther = false;

  Future<void> _read(VatController vatController, int page) {
    final bool isFiltered = vatController.isFilterActive ?? false;

    return vatController.getVatReportList(page,
        startDate: isFiltered ? '${vatController.startDate}' : null,
        endDate: isFiltered ? '${vatController.endDate}' : null);
  }

  Future<void> _readFurther(
      VatController vatController, VatReportModel report) async {
    final int shown = report.orderTransactions?.length ?? 0;
    if (_isReadingFurther || shown >= (report.totalOrders ?? 0)) return;

    setState(() => _isReadingFurther = true);
    await _read(vatController, (report.offset ?? 1) + 1);
    if (mounted) setState(() => _isReadingFurther = false);
  }

  Future<void> _export(BuildContext context, List<OrderTransactions> rows) {
    return ReportExportHelper.shareCsv(
      context: context,
      fileNamePrefix: 'vat_report',
      headers: <String>[
        for (final String column in <String>[
          'order_id',
          'date',
          'order_amount',
          'tax',
          'currency',
          'payment_method',
          'status',
        ])
          getTranslated(column, context)!,
      ],
      rows: <List<Object?>>[
        for (final OrderTransactions row in rows)
          <Object?>[
            row.orderId,
            ReportExportHelper.moment(row.createdAt),
            row.orderAmount,
            row.tax,
            row.currencyCode,
            row.paymentMethod == null
                ? null
                : paymentMethodName(context, row.paymentMethod!),
            getTranslated(row.status, context),
          ],
      ],
    );
  }
}
