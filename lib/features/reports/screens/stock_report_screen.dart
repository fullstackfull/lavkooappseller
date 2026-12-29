import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_end_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_export_button_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_product_row_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/stock_shelf_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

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
      appBar: CustomAppBarWidget(title: getTranslated('stock_report', context)),
      body: Consumer<ReportController>(
        builder: (BuildContext context, ReportController reports, _) {
          final StockReportModel? report = reports.stockReport;

          return RefreshIndicator(
            onRefresh: () => reports.getStockReport(),
            child: NotificationListener<ScrollEndNotification>(
              onNotification: (ScrollEndNotification end) {
                if (end.metrics.extentAfter < 400) reports.readFurtherStock();
                return false;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 6, bottom: 32),
                children: <Widget>[
                  if (report != null)
                    ..._report(context, reports, report)
                  else if (reports.isLoading) ...const <Widget>[
                    LavkooBonesWidget(of: LavkooBones.stage, height: 330),
                    SizedBox(height: 20),
                    LavkooBonesWidget(of: LavkooBones.row, count: 5),
                  ] else
                    LavkooEmptyWidget(
                      scene: LavkooScene.shelf,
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

  List<Widget> _report(BuildContext context, ReportController reports, StockReportModel report) {
    return <Widget>[
      StockShelfWidget(
        report: report,
        isFewestFirst: reports.stockSort == 'asc',
        category: report.categories
            .where((StockCategoryModel category) => category.id == reports.stockCategoryId)
            .firstOrNull
            ?.name,
        export: ReportExportButtonWidget(options: <ReportExportOption>[
          ReportExportOption(
            uri: AppConstants.stockReportExportUri,
            fileName: 'product-stock-report.xlsx',
            label: 'download_excel',
            icon: Icons.table_chart_outlined,
            queryParameters: _exportQuery(context),
          ),
        ]),
      ),
      const SizedBox(height: 26),
      if (report.categories.isNotEmpty)
        // The first choice takes the others back, so that "all" can be chosen like any of them.
        LavkooChoicesWidget<int?>(
          choices: <int?, String>{
            null: getTranslated('all', context) ?? 'all',
            for (final StockCategoryModel category in report.categories)
              category.id: category.name ?? '#${category.id}',
          },
          chosen: reports.stockCategoryId,
          onChosen: (int? id) =>
              id == null ? reports.getStockReport(clearCategory: true) : reports.getStockReport(categoryId: id),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
        child: LavkooSegmentsWidget<String>(
          segments: <String, String>{
            'asc': getTranslated('low_to_high', context)!,
            'desc': getTranslated('high_to_low', context)!,
          },
          chosen: reports.stockSort,
          onChosen: (String sort) => reports.getStockReport(sort: sort),
        ),
      ),
      if (report.products.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.shelf,
          title: getTranslated('no_products_in_this_choice', context)!,
        )
      else ...<Widget>[
        for (final StockProductModel product in report.products) _product(context, product),
        ReportEndWidget(
            shown: report.products.length, total: report.totalSize, isReading: reports.isReadingFurther),
      ],
    ];
  }

  /// The server decides what counts as few against the threshold of the shop; the page only shows it.
  Widget _product(BuildContext context, StockProductModel product) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ReportProductRowWidget(
      picture: product.thumbnail,
      name: product.name ?? '#${product.id}',
      figure: PriceConverter.convertPrice(context, product.unitPrice),
      trailing: Row(mainAxisSize: MainAxisSize.min, spacing: 12, children: <Widget>[
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          LavkooFigureText(product.currentStock.grouped,
              size: 26, color: product.isLowStock ? palette.warning : palette.text),
          if (product.isLowStock)
            Text(getTranslated(product.currentStock > 0 ? 'running_low' : 'stock_gone_one', context)!,
                style: LavkooType.small.copyWith(color: palette.warning)),
        ]),
        ExcludeSemantics(
          child: LavkooBottleWidget(
            height: 52,
            bottle: LavkooBottle.ofProduct(product.id),
            level: StockShelfWidget.levelOf(product.currentStock, limit: _limit(context)),
            state: StockShelfWidget.stateOf(product),
          ),
        ),
      ]),
    );
  }

  int _limit(BuildContext context) =>
      Provider.of<ReportController>(context, listen: false).stockReport?.stockLimit ?? 0;
}
