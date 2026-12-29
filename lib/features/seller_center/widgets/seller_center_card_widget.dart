import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/screens/restock_list_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/analytics_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/seller_center_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/scorecard_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/tier_badge_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where the shop stands with the marketplace: what may be withdrawn, how it does, whether it is
/// verified and which limits it has passed; one touch opens the full scorecard. The new orders and what
/// customers wait for stand under it.
class SellerCenterCardWidget extends StatelessWidget {
  const SellerCenterCardWidget({super.key, this.onOpenOrders});

  /// Goes to the orders once the new ones are asked for.
  final VoidCallback? onOpenOrders;

  @override
  Widget build(BuildContext context) {
    final SellerCenterController sellerCenter =
        context.watch<SellerCenterController>();
    final SellerCenterOverviewModel? overview = sellerCenter.overview;
    if (overview == null) return const SizedBox();

    final SellerActivitiesModel? activities = sellerCenter.activities;
    final int newOrders = activities?.newOrderCount ?? 0;
    final int awaited = activities?.restockProductCount ?? 0;

    return Column(children: <Widget>[
      LavkooSectionTitleWidget(
          title: getTranslated('seller_center', context)!,
          trailing: TierBadgeWidget(tier: overview.performance?.tier ?? 'new')),
      LavkooCardWidget(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: EdgeInsets.zero,
        child: Column(children: <Widget>[
          _Standing(overview: overview),
          if (newOrders > 0) ...<Widget>[
            const Divider(height: 1, indent: 18, endIndent: 18),
            _Waiting(
              count: newOrders,
              label: getTranslated('new_orders_waiting', context),
              onTap: onOpenOrders == null
                  ? null
                  : () {
                      context.read<OrderController>().setIndex(context, 1);
                      onOpenOrders!();
                    },
            ),
          ],
          if (awaited > 0) ...<Widget>[
            const Divider(height: 1, indent: 18, endIndent: 18),
            _Waiting(
              count: awaited,
              label: getTranslated('products_await_restock', context),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const RestockListScreen())),
            ),
          ],
        ]),
      ),
    ]);
  }
}

class _Standing extends StatelessWidget {
  const _Standing({required this.overview});

  final SellerCenterOverviewModel overview;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? shop = context.select<ShopController, String?>(
        (ShopController shops) => shops.shopModel?.name);
    final List<String> balances = _balances(context);

    return LavkooPressWidget(
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ScorecardScreen())),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(children: <Widget>[
              Expanded(
                child: Text(shop ?? getTranslated('seller_center', context)!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.label.copyWith(color: palette.text)),
              ),
              const SizedBox(width: 12),
              Icon(Icons.chevron_right_rounded,
                  size: 20, color: palette.mutedText),
            ]),
            if (balances.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              for (final String balance in balances)
                LavkooFigureText(balance,
                    size: 28, color: palette.text, markColor: palette.warning),
              const SizedBox(height: 2),
              Text(getTranslated('withdrawable_balance', context)!,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ],
            const SizedBox(height: 16),
            Row(children: <Widget>[
              _Fact(
                title: 'verification',
                value: getTranslated(
                        overview.verificationStatus ?? 'unverified', context) ??
                    '',
                color: _verificationColor(palette, overview.verificationStatus),
              ),
              _Fact(
                title: 'open_sla_breaches',
                value: '${overview.openSlaBreachCount}',
                color: overview.openSlaBreachCount > 0
                    ? palette.warning
                    : palette.success,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  /// The one figure, or each currency's own where the server refuses to add two (K-04.2). None is made
  /// up: a refusal is never drawn as 0.00, which is a figure a seller acts on.
  List<String> _balances(BuildContext context) {
    final SellerFinanceModel? finance = overview.finance;
    if (finance?.withdrawable != null) {
      return <String>[
        PriceConverter.convertPrice(context, finance!.withdrawable),
      ];
    }
    return <String>[
      for (final CurrencyFiguresModel held
          in finance?.balancesByCurrency ?? const <CurrencyFiguresModel>[])
        if (held['withdrawable'] != null)
          PriceConverter.amountOfBalance(
              context, held['withdrawable']!, <String>[held.currencyCode]),
    ];
  }

  Color _verificationColor(LavkooPalette palette, String? status) =>
      switch (status) {
        'verified' || 'not_required' => palette.success,
        'pending' => palette.warning,
        'rejected' => palette.error,
        _ => palette.text,
      };
}

class _Fact extends StatelessWidget {
  const _Fact({required this.title, required this.value, required this.color});

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooFigureText(value, size: 17, weight: 500, color: color),
              const SizedBox(height: 2),
              Text(getTranslated(title, context)!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.note.copyWith(
                      color: LavkooPalette.of(context).mutedText)),
            ],
          ),
        ),
      );
}

/// New orders, or what customers wait for to come back in stock.
class _Waiting extends StatelessWidget {
  const _Waiting(
      {required this.count, required this.label, required this.onTap});

  final int count;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(children: <Widget>[
            LavkooFigureText(count.grouped, size: 22, color: palette.warning),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label ?? '',
                  style: LavkooType.label.copyWith(color: palette.text)),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded,
                  size: 20, color: palette.mutedText),
          ]),
        ),
      ),
    );
  }
}
