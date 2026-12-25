import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/screens/restock_list_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/analytics_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/seller_center_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/scorecard_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/tier_badge_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Where the shop stands, first thing on the home tab: what may be withdrawn, the health tier, the
/// verification and the open SLA breaches; one touch opens the full scorecard. What waits for the
/// seller stands right under it.
class SellerCenterCardWidget extends StatelessWidget {
  const SellerCenterCardWidget({super.key, this.onOpenOrders});

  /// Goes to the orders once the new ones are asked for.
  final VoidCallback? onOpenOrders;

  @override
  Widget build(BuildContext context) {
    return Consumer<SellerCenterController>(
      builder: (BuildContext context, SellerCenterController sellerCenter, _) {
        final SellerCenterOverviewModel? overview = sellerCenter.overview;
        if (overview == null) return const SizedBox();

        final SellerActivitiesModel? activities = sellerCenter.activities;

        return Column(children: <Widget>[
          LavkooNightPanelWidget(
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ScorecardScreen())),
            child: _Standing(overview: overview),
          ),
          if (activities?.hasAny ?? false)
            _Waiting(activities: activities!, onOpenOrders: onOpenOrders),
        ]);
      },
    );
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

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Expanded(
              child: Text(shop ?? getTranslated('seller_center', context)!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeLarge, color: palette.text)),
            ),
            const SizedBox(width: 12),
            TierBadgeWidget(tier: overview.performance?.tier ?? 'new'),
          ]),
          const SizedBox(height: 22),
          Text(getTranslated('withdrawable_balance', context)!,
              style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: palette.mutedText)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            // A dash where the server refused to add two currencies: a refusal is never drawn as 0.00,
            // which is a figure a seller acts on (K-04.2). The payouts screen says why in full.
            child: Text(
                overview.finance?.withdrawable == null
                    ? '—'
                    : PriceConverter.convertPrice(
                        context, overview.finance!.withdrawable),
                style: robotoBold.copyWith(
                    fontSize: 34, height: 1.25, color: palette.text)),
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: palette.accent.withValues(alpha: .3)),
          const SizedBox(height: 14),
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
                  ? palette.error
                  : palette.success,
            ),
            Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
              Text(getTranslated('seller_center', context)!,
                  style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeSmall, color: palette.text)),
              const SizedBox(width: 6),
              Icon(Icons.arrow_forward_rounded, size: 18, color: palette.accent),
            ]),
          ]),
        ]);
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
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated(title, context)!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: LavkooPalette.of(context).mutedText)),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeLarge, color: color)),
          ]),
    );
  }
}

/// New orders and what customers wait for to come back in stock. It is not there on a day with neither.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.activities, required this.onOpenOrders});

  final SellerActivitiesModel activities;
  final VoidCallback? onOpenOrders;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(children: <Widget>[
        if (activities.newOrderCount > 0)
          _WaitingRow(
            icon: Icons.shopping_bag_outlined,
            count: activities.newOrderCount,
            label: getTranslated('new_orders_waiting', context),
            onTap: onOpenOrders == null
                ? null
                : () {
                    context.read<OrderController>().setIndex(context, 1);
                    onOpenOrders!();
                  },
          ),
        if (activities.restockProductCount > 0)
          _WaitingRow(
            icon: Icons.move_to_inbox_outlined,
            count: activities.restockProductCount,
            label: getTranslated('products_await_restock', context),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const RestockListScreen())),
          ),
      ]),
    );
  }
}

class _WaitingRow extends StatelessWidget {
  const _WaitingRow(
      {required this.icon,
      required this.count,
      required this.label,
      required this.onTap});

  final IconData icon;
  final int count;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      onTap: onTap,
      corner: LavkooShape.inner,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: palette.accent.withValues(alpha: .7),
      child: Row(children: <Widget>[
        Icon(icon, size: 22, color: palette.primary),
        const SizedBox(width: 12),
        Text('$count',
            style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(label ?? '',
              style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault, color: palette.text)),
        ),
        if (onTap != null)
          Icon(Icons.arrow_forward_rounded, size: 18, color: palette.mutedText),
      ]),
    );
  }
}
