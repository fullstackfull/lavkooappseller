import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_reading_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/counted_beads_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_end_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_export_button_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_period_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_product_row_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_row_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_series_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/sellers_podium_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/sold_in_a_currency_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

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
    final DateTimeRange? range = await pickLavkooDays(
      context,
      first: DateTime(2020),
      last: DateTime.now(),
      from: reports.customFrom,
      to: reports.customTo,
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
      appBar: CustomAppBarWidget(title: getTranslated('product_report', context)),
      body: Consumer<ReportController>(
        builder: (BuildContext context, ReportController reports, _) {
          final ProductReportModel? report = reports.productReport;

          return RefreshIndicator(
            onRefresh: () => reports.getProductReport(),
            child: NotificationListener<ScrollEndNotification>(
              onNotification: (ScrollEndNotification end) {
                if (end.metrics.extentAfter < 400) {
                  reports.readFurtherProducts();
                }
                return false;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 6, bottom: 32),
                children: <Widget>[
                  ReportPeriodPickerWidget(
                    period: report?.period ?? ReportPeriodModel(),
                    selected: reports.productPeriod,
                    onChanged: (String type) =>
                        reports.getProductReport(dateType: type),
                    onPickRange: () => _pickRange(reports),
                  ),
                  const SizedBox(height: 14),
                  if (report != null)
                    ..._report(context, reports, report)
                  else if (reports.isLoading) ...const <Widget>[
                    LavkooBonesWidget(of: LavkooBones.stage, height: 230),
                    SizedBox(height: 20),
                    LavkooBonesWidget(of: LavkooBones.niches),
                  ] else
                    LavkooEmptyWidget(
                      scene: LavkooScene.lipstickChart,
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

  List<Widget> _report(BuildContext context, ReportController reports,
      ProductReportModel report) {
    return <Widget>[
      _stage(context, report),
      if (report.topProducts.isNotEmpty) ...<Widget>[
        LavkooSectionTitleWidget(
          title: getTranslated('best_selling_products', context)!,
          note: getTranslated('since_the_shop_opened', context),
          padding: const EdgeInsets.fromLTRB(20, 34, 20, 18),
        ),
        SellersPodiumWidget(products: report.topProducts),
      ],
      LavkooSectionTitleWidget(
        title: getTranslated('total_products', context)!,
        padding: const EdgeInsets.fromLTRB(20, 34, 20, 14),
        trailing: LavkooFigureText(report.listedTotal.grouped,
            size: 24, color: LavkooPalette.of(context).text),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: CountedBeadsWidget(
            shape: BeadShape.flacon,
            kinds: <CountedBeads>[
              CountedBeads(
                  fill: BeadFill.full,
                  count: report.active,
                  name: getTranslated('active', context)!),
              CountedBeads(
                  fill: BeadFill.half,
                  count: report.pending,
                  name: getTranslated('pending', context)!),
              CountedBeads(
                  fill: BeadFill.struck,
                  count: report.rejected,
                  name: getTranslated('rejected', context)!),
            ]),
      ),
      if (report.chart.length > 1) _listed(context, report.chart),
      if (report.products.isNotEmpty) ...<Widget>[
        LavkooSectionTitleWidget(
          title: getTranslated('products', context)!,
          note: getTranslated('newest_first', context),
          padding: const EdgeInsets.fromLTRB(20, 34, 20, 6),
        ),
        for (final ReportProductModel product in report.products)
          _product(context, product),
        ReportEndWidget(
            shown: report.products.length,
            total: report.totalProductCount,
            isReading: reports.isReadingFurther),
      ],
    ];
  }

  /// What the products of the shop earned in the period.
  ///
  /// Two currencies in it and there is no one sales value: each is shown by itself, with the reason
  /// the server gave. The refusal is never read as a zero (K-04.2).
  Widget _stage(BuildContext context, ProductReportModel report) {
    return LavkooStageWidget(
      litBy: '${report.period.from} ${report.period.to}',
      buttons: <Widget>[
        ReportExportButtonWidget(options: <ReportExportOption>[
          ReportExportOption(
            uri: AppConstants.productReportExportUri,
            fileName: 'product-report.xlsx',
            label: 'download_excel',
            icon: Icons.table_chart_outlined,
            queryParameters: _exportQuery(context),
          ),
        ]),
      ],
      child: Builder(builder: (BuildContext context) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooStageNameWidget(getTranslated('sales', context)!,
                  note:
                      ReportPeriodPickerWidget.daysOf(context, report.period)),
              const SizedBox(height: 14),
              if (report.totalsRefused) ...[
                ..._perCurrency(context, report),
              ] else
                LavkooCountWidget(
                    PriceConverter.convertPrice(
                        context, report.soldAmount ?? 0),
                    size: 50,
                    markColor: LavkooPalette.of(context).accent),
              const SizedBox(height: 16),
              // The quantity is never refused, whatever the period holds: a unit sold in Riyadh and a
              // unit sold in Dubai are two units. Only the two money figures can go missing.
              ReportRowWidget(
                  label: 'quantity_sold',
                  value: report.soldQuantity.toStringAsFixed(0)),
              if (!report.totalsRefused) ...[
                ReportRowWidget(
                    label: 'discount_given',
                    value: PriceConverter.convertPrice(
                        context, report.discountGiven ?? 0)),
              ],
            ]);
      }),
    );
  }

  /// When the products came into the shop, which is another matter than what they sold.
  Widget _listed(BuildContext context, ReportChartModel chart) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
      child: LavkooReadingWidget(
          builder: (BuildContext context, LavkooReading reading) {
        final int place = reading.place ?? ReportSeriesWidget.lastOf(chart);

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooFairLineWidget(
                words: Text(getTranslated('products_listed_over_time', context)!,
                    style: LavkooType.label.copyWith(color: palette.text)),
                figure: Text.rich(TextSpan(children: <InlineSpan>[
                  lavkooFigureSpan(_count(chart.values[place]),
                      size: 18, color: palette.text),
                  TextSpan(
                      text: '  ${ReportSeriesWidget.nameOf(context, chart, place)}',
                      style:
                          LavkooType.note.copyWith(color: palette.secondText)),
                ])),
              ),
              const SizedBox(height: 10),
              ReportSeriesWidget(
                chart: chart,
                label: getTranslated('products_listed_over_time', context)!,
                written: _count,
                reading: reading,
                height: 104,
              ),
            ]);
      }),
    );
  }

  Widget _product(BuildContext context, ReportProductModel product) {
    return ReportProductRowWidget(
      picture: product.thumbnail,
      name: product.name ?? '#${product.id}',
      figure: PriceConverter.convertPrice(context, product.unitPrice),
      facts: <String, String>{
        'current_stock': '${product.currentStock}',
        if (product.soldQuantity > 0)
          'quantity_sold': _count(product.soldQuantity),
      },
    );
  }

  /// What the period sold in each of its currencies, and why the figures are not one.
  List<Widget> _perCurrency(BuildContext context, ProductReportModel report) {
    return <Widget>[
      ...report.totalsByCurrency.map((group) => _inOneCurrency(context, group)),
      Text(
          getTranslated(report.totalsRefusedBecause!, context) ??
              report.totalsRefusedBecause!,
          style: LavkooType.note
              .copyWith(color: LavkooPalette.of(context).mutedText)),
    ];
  }

  Widget _inOneCurrency(BuildContext context, ReportCurrencyFiguresModel group) {
    final List<Widget> facts = <Widget>[
      ReportRowWidget(
        label: 'quantity_sold',
        value: _count(group['sold_quantity']),
      ),
      ReportRowWidget(
        label: 'discount_given',
        value: _amount(context, group.currencyCode, group['discount_given']),
      ),
    ];

    return SoldInACurrencyWidget(
      currencyCode: group.currencyCode,
      label: 'sales_value',
      value: _amount(context, group.currencyCode, group['sold_amount']),
      facts: facts,
    );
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
