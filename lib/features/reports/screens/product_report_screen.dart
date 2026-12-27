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
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_export_button_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_widgets.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Products over a period: what is listed, what sold, and what earned the most.
class ProductReportScreen extends StatefulWidget {
  const ProductReportScreen({super.key});

  @override
  State<ProductReportScreen> createState() => _ProductReportScreenState();
}

class _ProductReportScreenState extends State<ProductReportScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<ReportController>(context, listen: false).getProductReport();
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
      await reports.getProductReport(
          dateType: 'custom_date', from: range.start, to: range.end);
    }
  }

  /// The file must cover the period on screen, so the export carries the same
  /// parameters the report was fetched with.
  Map<String, dynamic> _exportQuery(BuildContext context) {
    final ReportController reports =
        Provider.of<ReportController>(context, listen: false);
    return {
      'date_type': reports.productPeriod,
      if (reports.productPeriod == 'custom_date' && reports.customFrom != null)
        'from': _date(reports.customFrom!),
      if (reports.productPeriod == 'custom_date' && reports.customTo != null)
        'to': _date(reports.customTo!),
    };
  }

  String _date(DateTime moment) => '${moment.year.toString().padLeft(4, '0')}-'
      '${moment.month.toString().padLeft(2, '0')}-${moment.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('product_report', context),
        isAction: true,
        isTooltip: true,
        widget: ReportExportButtonWidget(options: [
          ReportExportOption(
            uri: AppConstants.productReportExportUri,
            fileName: 'product-report.xlsx',
            label: 'download_excel',
            icon: Icons.table_chart_outlined,
            queryParameters: _exportQuery(context),
          ),
        ]),
      ),
      body: Consumer<ReportController>(
        builder: (context, reports, _) {
          final ProductReportModel? report = reports.productReport;

          return RefreshIndicator(
            onRefresh: () => reports.getProductReport(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
              children: [
                ReportPeriodPickerWidget(
                  period: report?.period ?? ReportPeriodModel(),
                  selected: reports.productPeriod,
                  onChanged: (type) => reports.getProductReport(dateType: type),
                  onPickRange: () => _pickRange(reports),
                ),
                const SizedBox(height: 14),
                if (report == null)
                  reports.isLoading
                      ? const LavkooBonesWidget(
                          height: 150, count: 4, padding: EdgeInsets.zero)
                      : LavkooEmptyWidget(
                          scene: LavkooScene.lipstickChart,
                          title: getTranslated('no_report_yet', context)!,
                          note: getTranslated('no_report_yet_note', context),
                        )
                else ...[
                  LavkooNightPanelWidget(
                    margin: EdgeInsets.zero,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LavkooMainFigureWidget(
                            name: getTranslated(
                                report.totalsRefused
                                    ? 'quantity_sold'
                                    : 'sales',
                                context)!,
                            value: report.totalsRefused
                                ? report.soldQuantity.toStringAsFixed(0)
                                : PriceConverter.convertPrice(
                                    context, report.soldAmount ?? 0),
                          ),
                          const SizedBox(height: 12),
                          // The quantity is never refused, whatever the period holds:
                          // a unit sold in Riyadh and a unit sold in Dubai are two
                          // units. Only the two money figures can go missing.
                          ReportRowWidget(
                              label: 'quantity_sold',
                              value: report.soldQuantity.toStringAsFixed(0)),
                          if (!report.totalsRefused) ...[
                            ReportRowWidget(
                                label: 'discount_given',
                                value: PriceConverter.convertPrice(
                                    context, report.discountGiven ?? 0)),
                          ],
                        ]),
                  ),
                  const SizedBox(height: 12),

                  // Two currencies in the period and there is no one sales
                  // value to show, so the reason goes where the figures would
                  // have been and each currency is listed under it, as the
                  // order report does for its amounts.
                  //
                  // These two rows used to hand `PriceConverter` the server's
                  // null directly, and that converter dereferences the figure
                  // it is given (`price!`): the screen a seller opens to read
                  // what their products earned threw instead of drawing, and
                  // the one fix nobody should make is the obvious one of
                  // reading the refusal as zero (K-04.2).
                  if (report.totalsRefused) ...[
                    ..._perCurrency(context, report),
                  ],

                  _listed(context, report),

                  ReportChartWidget(
                      chart: report.chart, title: 'products_listed_over_time'),

                  if (report.topProducts.isNotEmpty)
                    LavkooRowsWidget(
                      title: getTranslated('best_selling_products', context),
                      margin: const EdgeInsets.only(top: 24),
                      children: [
                        for (final (int index, product)
                            in report.topProducts.indexed)
                          _row(
                            context,
                            place: index + 1,
                            name: product.name ?? '#${product.productId}',
                            amount: product.totalAmount,
                            facts: {
                              'quantity_sold':
                                  product.totalQuantity.toStringAsFixed(0),
                            },
                          ),
                      ],
                    ),

                  if (report.products.isNotEmpty)
                    LavkooRowsWidget(
                      title:
                          '${getTranslated('products', context)} (${report.totalProductCount})',
                      margin: const EdgeInsets.only(top: 24),
                      children: [
                        for (final product in report.products)
                          _row(
                            context,
                            name: product.name ?? '#${product.id}',
                            amount: product.unitPrice,
                            facts: {
                              'current_stock': '${product.currentStock}',
                              if (product.soldQuantity > 0)
                                'quantity_sold':
                                    product.soldQuantity.toStringAsFixed(0),
                            },
                          ),
                      ],
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// How many products the seller has listed, and how many of them the shop lets be sold.
  Widget _listed(BuildContext context, ProductReportModel report) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooFiguresWidget(figures: [
      LavkooFigure(
          name: getTranslated('total_products', context)!,
          value: '${report.listedTotal}',
          icon: Icons.inventory_2_outlined),
      LavkooFigure(
          name: getTranslated('active', context)!,
          value: '${report.active}',
          icon: Icons.check_circle_outline_rounded,
          color: palette.success),
      LavkooFigure(
          name: getTranslated('pending', context)!,
          value: '${report.pending}',
          icon: Icons.schedule_rounded,
          color: report.pending > 0 ? palette.warning : null),
      LavkooFigure(
          name: getTranslated('rejected', context)!,
          value: '${report.rejected}',
          icon: Icons.block_rounded,
          color: report.rejected > 0 ? palette.error : null),
    ]);
  }

  Widget _row(BuildContext context,
      {required String name,
      required double amount,
      required Map<String, String> facts,
      int? place}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(children: [
        if (place != null)
          SizedBox(
            width: 28,
            child: Text('$place',
                style: robotoBold.copyWith(
                    fontSize: 16, color: palette.mutedText)),
          ),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(
                    fontSize: 14.5, height: 1.35, color: palette.text)),
            const SizedBox(height: 2),
            Text(
                facts.entries
                    .map((fact) =>
                        '${getTranslated(fact.key, context) ?? fact.key}: ${fact.value}')
                    .join(' · '),
                style: robotoRegular.copyWith(
                    fontSize: 12.5, color: palette.mutedText)),
          ]),
        ),
        const SizedBox(width: 12),
        Text(PriceConverter.convertPrice(context, amount),
            style:
                robotoBold.copyWith(fontSize: 15, color: palette.primary)),
      ]),
    );
  }

  /// What the period sold, in each currency it was sold in.
  ///
  /// The reason first, in the seller's language, then one card per currency
  /// with that currency's own real figures -- the same shape the order report
  /// and the statement use. Deliberately not one number with a footnote: the
  /// figure is the thing a seller reads, and there isn't one.
  List<Widget> _perCurrency(BuildContext context, ProductReportModel report) {
    return [
      ReportRefusalWidget(
          reason: getTranslated(report.totalsRefusedBecause!, context) ??
              report.totalsRefusedBecause!),
      ...report.totalsByCurrency.map((group) => LavkooGroupWidget(
            title: group.currencyCode,
            child: Column(children: [
              ReportRowWidget(
                  label: 'quantity_sold',
                  value: _count(group['sold_quantity'])),
              ReportRowWidget(
                  label: 'sales_value', value: _amount(context, group.currencyCode, group['sold_amount'])),
              ReportRowWidget(
                  label: 'discount_given',
                  value: _amount(context, group.currencyCode, group['discount_given'])),
            ]),
          )),
    ];
  }

  /// A figure in its own currency, never converted to the display currency: the
  /// point of the per-currency answer is that these are different kinds of
  /// money.
  String _amount(BuildContext context, String currencyCode, double? figure) =>
      figure == null
          ? '\u2014'
          : PriceConverter.amountOfCurrency(context, figure, currencyCode);

  /// A count, which has no currency and so is written as it came.
  String _count(double? figure) =>
      figure == null ? '\u2014' : figure.toStringAsFixed(0);
}
