import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/analytics_models.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Storefront analytics: how many people reached this shop, what they looked
/// at, and which products turned views into carts.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String? _range;

  @override
  void initState() {
    Provider.of<SellerCenterController>(context, listen: false).getAnalytics();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('analytics', context)),
      body: Consumer<SellerCenterController>(builder: (context, sellerCenter, _) {
        final SellerAnalyticsModel? analytics = sellerCenter.analytics;
        final List<String> ranges = analytics == null || analytics.ranges.isEmpty
            ? const ['today', '7d', '30d', '90d', '365d']
            : analytics.ranges;

        return Column(children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: LavkooChoicesWidget<String>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              choices: <String, String>{
                for (final String range in ranges) range: getTranslated('range_$range', context) ?? range,
              },
              // The tapped range, not the one the last response echoed: the chip has to move on tap, while
              // the new window is still loading.
              chosen: _range ?? analytics?.range,
              onChosen: (String range) {
                setState(() => _range = range);
                sellerCenter.getAnalytics(range: range);
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => sellerCenter.getAnalytics(range: _range),
              child: analytics == null
                  ? ListView(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    children: [LavkooUnreadWidget(
                                      why: sellerCenter.whyNotRead('analytics'),
                                      again: () => sellerCenter.getAnalytics(range: _range),
                                      waiting: const LavkooBonesWidget(height: 96, count: 5, padding: EdgeInsets.all(16)),
                                    )],
                                  )
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: analytics.hasData ? _figures(context, analytics) : [_nothing(context, analytics)],
                    ),
            ),
          ),
        ]);
      }),
    );
  }

  /// The backend says why the window is empty; passing the reason through beats an empty screen.
  Widget _nothing(BuildContext context, SellerAnalyticsModel analytics) => LavkooEmptyWidget(
        scene: LavkooScene.lipstickChart,
        title: getTranslated('no_analytics_data_yet', context)!,
        note: getTranslated('analytics_state_${analytics.state}', context) ??
            getTranslated('no_traffic_in_this_period', context),
      );

  List<Widget> _figures(BuildContext context, SellerAnalyticsModel analytics) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final AnalyticsSummaryModel summary = analytics.summary ?? AnalyticsSummaryModel();

    return [
      LavkooNightPanelWidget(
        margin: const EdgeInsets.only(bottom: 12),
        child: LavkooMainFigureWidget(
          name: getTranslated('revenue', context)!,
          // No one revenue figure where the window's sales were taken in more than one currency: each
          // currency gives its own below. A zero here would read as "this window sold nothing".
          value: summary.hasRevenueFigure ? PriceConverter.convertPrice(context, summary.revenue) : '—',
          note: summary.revenueRefused
              ? getTranslated(summary.revenueRefusedBecause!, context) ?? summary.revenueRefusedBecause!
              : '${getTranslated('orders', context)}: ${summary.orders}',
        ),
      ).animateSectionEntrance(index: 0),
      if (summary.revenueRefused)
        if (summary.revenueByCurrency.isNotEmpty)
          LavkooGroupWidget(
            title: getTranslated('revenue', context)!,
            child: Column(children: [
              for (final CurrencyFiguresModel group in summary.revenueByCurrency)
                // Never converted to the display currency: these are different kinds of money.
                LavkooFactWidget(
                  name: group.currencyCode,
                  value: '${group['revenue'] ?? 0} ${group.currencyCode}',
                ),
            ]),
          ),
      LavkooFiguresWidget(figures: [
        LavkooFigure(
            name: getTranslated('visitors', context)!,
            value: '${summary.visitors}',
            icon: Icons.person_outline_rounded),
        LavkooFigure(
            name: getTranslated('sessions', context)!, value: '${summary.sessions}', icon: Icons.touch_app_outlined),
      ]).animateSectionEntrance(index: 1),
      LavkooGroupWidget(
        title: getTranslated('from_a_look_to_an_order', context)!,
        child: Column(children: [
          for (final (String name, int amount, Color color) in <(String, int, Color)>[
            ('product_views', summary.productViews, palette.primary),
            ('cart_adds', summary.cartAdds, palette.warning),
            ('orders', summary.orders, palette.success),
          ])
            _StepWidget(
              name: getTranslated(name, context)!,
              amount: amount,
              most: <int>[summary.productViews, summary.cartAdds, summary.orders, 1]
                  .reduce((int a, int b) => a > b ? a : b),
              color: color,
            ),
          if (summary.productViews > 0)
            LavkooFactWidget(
              name: getTranslated('view_to_cart_rate', context)!,
              value: '${(summary.cartAddRate * 100).toStringAsFixed(1)}%',
              isStrong: true,
            ),
        ]),
      ).animateSectionEntrance(index: 2),
      if (analytics.products.isEmpty)
        LavkooEmptyWidget(
          scene: LavkooScene.shelf,
          title: getTranslated('no_product_was_viewed', context)!,
        )
      else
        LavkooRowsWidget(title: getTranslated('most_viewed_products', context), children: [
          for (final (int index, AnalyticsProductModel product) in analytics.products.indexed)
            LavkooRowWidget(
              leading: SizedBox(
                width: 24,
                child: Text('${index + 1}',
                    textAlign: TextAlign.center,
                    style: robotoBold.copyWith(fontSize: 15, color: palette.mutedText)),
              ),
              title: product.name ?? '#${product.productId}',
              note: '${getTranslated('visitors', context)}: ${product.visitors} · '
                  '${getTranslated('cart_adds', context)}: ${product.cartAdds}',
              trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                Text('${product.views}', style: robotoBold.copyWith(fontSize: 16, color: palette.primary)),
                Text(getTranslated('views', context)!,
                    style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
              ]),
            ),
        ]).animateSectionEntrance(index: 3),
    ];
  }
}

/// How many came as far as this step, against the step most of them reached.
class _StepWidget extends StatelessWidget {
  final String name;
  final int amount;
  final int most;
  final Color color;
  const _StepWidget({required this.name, required this.amount, required this.most, required this.color});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text(name, style: robotoRegular.copyWith(fontSize: 14, color: palette.text))),
          Text('$amount', style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: amount / most,
            minHeight: 8,
            color: color,
            backgroundColor: palette.surfaceAlt,
          ),
        ),
      ]),
    );
  }
}
