import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/helper/report_export_helper.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/order_list_card_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_info_card.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/vat_filter_bottomsheet.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class VatReportScreen extends StatefulWidget {
  const VatReportScreen({super.key});

  @override
  State<VatReportScreen> createState() => _VatReportScreenState();
}

class _VatReportScreenState extends State<VatReportScreen> {

  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Provider.of<VatController>(context, listen: false).resetReviewData(isUpdate: false);
    Provider.of<VatController>(context, listen: false).getVatReportList(1);
  }


  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  Future<void> _exportVatReport(BuildContext context, VatController vatController) async {
    final List<OrderTransactions> rows =
        vatController.vatReportModel?.orderTransactions ?? <OrderTransactions>[];
    if (rows.isEmpty) return;

    await ReportExportHelper.shareCsv(
      context: context,
      fileNamePrefix: 'vat_report',
      headers: <String>[
        getTranslated('order_id', context) ?? 'Order ID',
        getTranslated('date', context) ?? 'Date',
        getTranslated('order_amount', context) ?? 'Order amount',
        getTranslated('tax', context) ?? 'Tax',
        getTranslated('payment_method', context) ?? 'Payment method',
        getTranslated('status', context) ?? 'Status',
      ],
      rows: rows.map((OrderTransactions t) => <Object?>[
        t.orderId,
        t.createdAt,
        t.orderAmount,
        t.tax,
        t.paymentMethod,
        t.status,
      ]).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VatController>(builder: (context, vatController, _) {
      final VatReportModel? report = vatController.vatReportModel;
      final List<TypeWiseTaxesList> kinds = report?.typeWiseTaxesList ?? <TypeWiseTaxesList>[];
      final List<OrderTransactions> orders = report?.orderTransactions ?? <OrderTransactions>[];
      final bool isFiltered = vatController.isFilterActive ?? false;
      double number(Object? value) => double.tryParse('$value') ?? 0;

      return Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated('vat_report', context),
          isAction: true,
          isFilter: true,
          widget: Row(mainAxisSize: MainAxisSize.min, children: [
            if (orders.isNotEmpty)
              IconButton(
                tooltip: getTranslated('export_csv', context),
                onPressed: () => _exportVatReport(context, vatController),
                icon: Icon(Icons.ios_share_rounded, size: 21, color: LavkooPalette.of(context).primary),
              ),
            if (kinds.isNotEmpty || isFiltered)
              IconButton(
                tooltip: getTranslated('filter_date', context),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const VatFilterBottomSheet(),
                ),
                icon: Badge(
                  isLabelVisible: isFiltered,
                  smallSize: 8,
                  child: Icon(Icons.calendar_month_rounded, size: 22, color: LavkooPalette.of(context).primary),
                ),
              ),
          ]),
        ),
        body: report == null
            ? const SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: LavkooBonesWidget(height: 104, count: 6, padding: EdgeInsets.all(16)),
              )
            : kinds.isEmpty && orders.isEmpty
                ? LavkooEmptyWidget(
                    icon: Icons.percent_rounded,
                    title: getTranslated('no_tax_report_found', context)!,
                    note: getTranslated(isFiltered ? 'choose_another_period' : 'no_tax_report_note', context),
                  )
                : SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (kinds.isNotEmpty) ...[
                        LavkooNightPanelWidget(
                          margin: EdgeInsets.zero,
                          child: LavkooMainFigureWidget(
                            name: getTranslated('total_vat_amount', context)!,
                            value: PriceConverter.convertPrice(context, number(report.totalTax)),
                          ),
                        ).animateSectionEntrance(index: 0),
                        const SizedBox(height: 12),
                        LavkooFiguresWidget(margin: const EdgeInsets.only(bottom: 12), figures: [
                          LavkooFigure(
                            name: getTranslated('total_orders', context)!,
                            value: '${report.totalOrders}',
                            icon: Icons.receipt_long_outlined,
                          ),
                          LavkooFigure(
                            name: getTranslated('total_order_amount', context)!,
                            value: PriceConverter.convertPrice(context, number(report.totalOrderAmount)),
                            icon: Icons.payments_outlined,
                          ),
                        ]).animateSectionEntrance(index: 1),
                        for (final TypeWiseTaxesList kind in kinds)
                          TaxInfoCard(taxModel: kind).animateSectionEntrance(index: 2),
                      ],
                      if (orders.isNotEmpty) ...[
                        LavkooSectionTitleWidget(
                          title: getTranslated('order_list', context)!,
                          padding: const EdgeInsetsDirectional.only(start: 4, top: 8, bottom: 10),
                        ),
                        PaginatedListViewWidget(
                          scrollController: scrollController,
                          totalSize: report.totalOrders,
                          offset: report.offset,
                          onPaginate: (int? offset) async {
                            await vatController.getVatReportList(offset ?? 1,
                                startDate: isFiltered ? vatController.startDate.toString() : null,
                                endDate: isFiltered ? vatController.endDate.toString() : null);
                          },
                          itemView: LavkooRowsWidget(margin: EdgeInsets.zero, children: [
                            for (final OrderTransactions order in orders) OrderListCardWidget(orderModel: order),
                          ]).animateSectionEntrance(index: 3),
                        ),
                      ],
                    ]),
                  ),
      );
    });
  }
}
