import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_export_button_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_widgets.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What is left on the shelf, lowest first.
///
/// Not a period report — a stock level is a fact about now, so there are no
/// date chips here.
class StockReportScreen extends StatefulWidget {
  const StockReportScreen({super.key});

  @override
  State<StockReportScreen> createState() => _StockReportScreenState();
}

class _StockReportScreenState extends State<StockReportScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<ReportController>(context, listen: false).getStockReport();
  }

  /// The file must match the list on screen, so the export carries the same
  /// sort and category the report was fetched with.
  Map<String, dynamic> _exportQuery(BuildContext context) {
    final ReportController reports = Provider.of<ReportController>(context, listen: false);
    return {
      'sort': reports.stockSort,
      if (reports.stockCategoryId != null) 'category_id': reports.stockCategoryId,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('stock_report', context),
        isAction: true,
        isTooltip: true,
        widget: ReportExportButtonWidget(options: [
          ReportExportOption(
            uri: AppConstants.stockReportExportUri,
            fileName: 'product-stock-report.xlsx',
            label: 'download_excel',
            icon: Icons.table_chart_outlined,
            queryParameters: _exportQuery(context),
          ),
        ]),
      ),
      body: Consumer<ReportController>(
        builder: (context, reports, _) {
          final StockReportModel? report = reports.stockReport;

          return RefreshIndicator(
            onRefresh: () => reports.getStockReport(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
              children: [
                if (report == null)
                  reports.isLoading
                      ? const LavkooBonesWidget(height: 110, count: 5, padding: EdgeInsets.zero)
                      : LavkooEmptyWidget(
                          scene: LavkooScene.lipstickChart,
                          title: getTranslated('no_report_yet', context)!,
                          note: getTranslated('no_report_yet_note', context),
                        )
                else ...[
                  _panel(context, report),
                  const SizedBox(height: 16),

                  LavkooChoicesWidget<String>(
                    padding: EdgeInsets.zero,
                    choices: <String, String>{
                      'asc': getTranslated('low_to_high', context)!,
                      'desc': getTranslated('high_to_low', context)!,
                    },
                    chosen: reports.stockSort,
                    onChosen: (sort) => reports.getStockReport(sort: sort),
                  ),

                  if (report.categories.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    // The first choice clears the filter, so "all" is a choice rather
                    // than something only reachable by deselecting.
                    LavkooChoicesWidget<int?>(
                      padding: EdgeInsets.zero,
                      choices: <int?, String>{
                        null: getTranslated('all', context) ?? 'all',
                        for (final StockCategoryModel category in report.categories)
                          category.id: category.name ?? '#${category.id}',
                      },
                      chosen: reports.stockCategoryId,
                      onChosen: (id) => id == null
                          ? reports.getStockReport(clearCategory: true)
                          : reports.getStockReport(categoryId: id),
                    ),
                  ],
                  const SizedBox(height: 16),

                  if (report.products.isEmpty)
                    LavkooEmptyWidget(
                      scene: LavkooScene.shelf,
                      title: getTranslated('no_products_in_this_choice', context)!,
                    )
                  else
                    LavkooRowsWidget(
                      margin: EdgeInsets.zero,
                      children: [for (final product in report.products) _StockRowWidget(product: product)],
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// What runs low, which is what the report is opened for, among how many products and from what
  /// number on.
  Widget _panel(BuildContext context, StockReportModel report) {
    return LavkooNightPanelWidget(
      margin: EdgeInsets.zero,
      child: Column(children: [
        LavkooMainFigureWidget(
          name: getTranslated('running_low', context)!,
          value: '${report.lowStockCount}',
        ),
        const SizedBox(height: 10),
        ReportRowWidget(label: 'products', value: '${report.totalSize}'),
        ReportRowWidget(label: 'low_stock_threshold', value: '${report.stockLimit}'),
      ]),
    );
  }
}

class _StockRowWidget extends StatelessWidget {
  final StockProductModel product;
  const _StockRowWidget({required this.product});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name ?? '#${product.id}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 14.5, height: 1.35, color: palette.text)),
            const SizedBox(height: 2),
            Text(PriceConverter.convertPrice(context, product.unitPrice),
                style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
          ]),
        ),
        const SizedBox(width: 12),
        // The server decides what counts as low against this seller's own
        // threshold; the screen only reports its verdict.
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${product.currentStock}',
              style: robotoBold.copyWith(
                  fontSize: 19, color: product.isLowStock ? palette.warning : palette.success)),
          if (product.isLowStock)
            Text(getTranslated('running_low', context)!,
                style: robotoMedium.copyWith(fontSize: 12.5, color: palette.warning)),
        ]),
      ]),
    );
  }
}
