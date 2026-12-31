import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/analytics_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/look_to_order_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/most_viewed_widget.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Storefront analytics: how many people reached this shop, what they looked
/// at, and which products turned views into carts.
/// Who came to the shop in a time, what they looked at, and how far it went from a look to an order.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  static const List<String> _usualRanges = <String>[
    'today',
    '7d',
    '30d',
    '90d',
    '365d'
  ];

  String? _range;

  @override
  void initState() {
    context.read<SellerCenterController>().getAnalytics();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('analytics', context)),
      body: Consumer<SellerCenterController>(builder:
          (BuildContext context, SellerCenterController sellerCenter, _) {
        final SellerAnalyticsModel? analytics = sellerCenter.analytics;

        return RefreshIndicator(
          onRefresh: () => sellerCenter.getAnalytics(range: _range),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 6, bottom: 32),
            children: <Widget>[
              _ranges(context, sellerCenter),
              const SizedBox(height: 14),
              if (analytics == null)
                LavkooUnreadWidget(
                  why: sellerCenter.whyNotRead('analytics'),
                  again: () => sellerCenter.getAnalytics(range: _range),
                  waiting: const Column(children: <Widget>[
                    LavkooBonesWidget(of: LavkooBones.stage, height: 420),
                    LavkooBonesWidget(of: LavkooBones.row, count: 4),
                  ]),
                )
              else if (!analytics.hasData)
                _nothing(context, analytics)
              else ...<Widget>[
                _stage(context, analytics),
                if (analytics.products.isEmpty)
                  LavkooEmptyWidget(
                    scene: LavkooScene.shelf,
                    title: getTranslated('no_product_was_viewed', context)!,
                  )
                else
                  MostViewedWidget(products: analytics.products),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _ranges(BuildContext context, SellerCenterController sellerCenter) {
    final SellerAnalyticsModel? analytics = sellerCenter.analytics;
    final List<String> ranges = analytics == null || analytics.ranges.isEmpty
        ? _usualRanges
        : analytics.ranges;

    return LavkooChoicesWidget<String>(
      choices: <String, String>{
        for (final String range in ranges)
          range: getTranslated('range_$range', context) ?? range,
      },
      // The tapped range, not the one the last response echoed: the chip has to move on tap, while the
      // new window is still loading.
      chosen: _range ?? analytics?.range,
      onChosen: (String range) {
        setState(() => _range = range);
        sellerCenter.getAnalytics(range: range);
      },
    );
  }

  /// The backend says why the window is empty; passing the reason through beats an empty screen.
  Widget _nothing(BuildContext context, SellerAnalyticsModel analytics) =>
      LavkooEmptyWidget(
        scene: LavkooScene.lipstickChart,
        title: getTranslated('no_analytics_data_yet', context)!,
        note: getTranslated('analytics_state_${analytics.state}', context) ??
            getTranslated('no_traffic_in_this_period', context),
      );

  Widget _stage(BuildContext context, SellerAnalyticsModel analytics) {
    final AnalyticsSummaryModel summary =
        analytics.summary ?? AnalyticsSummaryModel();

    return LavkooStageWidget(
      litBy: analytics.range,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                        child: _came(context, 'visitors', summary.visitors, 58)),
                    _came(context, 'sessions', summary.sessions, 30),
                  ]),
              const SizedBox(height: 26),
              LookToOrderWidget(summary: summary),
              if (summary.productViews > 0) ...<Widget>[
                const SizedBox(height: 10),
                LavkooFactWidget(
                  name: getTranslated('view_to_cart_rate', context)!,
                  value: AmountInWords.percent((summary.cartAddRate * 100).toStringAsFixed(1), language: AmountInWords.languageOf(context)),
                ),
              ],
              const LavkooDottedLineWidget(),
              _revenue(context, summary, palette),
            ]);
      }),
    );
  }

  Widget _came(BuildContext context, String name, int amount, double size) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child:
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(getTranslated(name, context)!,
            style: LavkooType.label.copyWith(color: palette.secondText)),
        LavkooCountWidget(amount.grouped, size: size),
      ]),
    );
  }

  String _whyRefused(BuildContext context, AnalyticsSummaryModel summary) =>
      getTranslated(summary.revenueRefusedBecause!, context) ??
      summary.revenueRefusedBecause!;

  /// What the orders of the time brought. A time whose sales were taken in more than one currency has no
  /// one figure: each currency gives its own, never converted, for a zero would read as "nothing sold".
  Widget _revenue(BuildContext context, AnalyticsSummaryModel summary,
      LavkooPalette palette) {
    final List<String> figures = <String>[
      if (summary.hasRevenueFigure)
        PriceConverter.convertPrice(context, summary.revenue)
      else
        for (final CurrencyFiguresModel group in summary.revenueByCurrency)
          if (group['revenue'] != null)
            PriceConverter.amountOfBalance(
                context, group['revenue']!, <String>[group.currencyCode]),
    ];

    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated('revenue', context)!,
                  style: LavkooType.label.copyWith(color: palette.secondText)),
              const SizedBox(height: 2),
              if (figures.isEmpty)
                LavkooFigureText('\u2014', size: 32, color: palette.text),
              for (final String figure in figures)
                LavkooFigureText(figure,
                    size: 32, color: palette.text, markColor: palette.accent),
              if (summary.revenueRefused)
                Text(_whyRefused(context, summary),
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
            ]),
      ),
      const SizedBox(width: 12),
      const LavkooBottleWidget(
          bottle: LavkooBottle.square,
          level: .72,
          state: LavkooLevel.plenty,
          height: 74),
    ]);
  }
}
