import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One market, as the platform owner reads it: whether it is open and legally
/// ready, what its orders are doing, what waits, what was asked back, what is
/// short, what is wrong, and the one thing that is not reported.
///
/// Every figure is the market's own. Nothing here is added to another market's,
/// and there is no money on it: where sales would be, the card says why not.
class PlatformMarketCard extends StatelessWidget {
  final PlatformMarketOverview overview;

  /// What the platform says about the market itself; null until it has been read.
  final PlatformMarketModel? market;

  /// Opens the alerts of this market. Null where they cannot be opened from here:
  /// the counts are then only read.
  final VoidCallback? onOpenAlerts;

  const PlatformMarketCard({super.key, required this.overview, this.market, this.onOpenAlerts});

  @override
  Widget build(BuildContext context) {
    final PlatformMarketModel? facts = market;

    return ReportCardWidget(
      children: [
        _Header(
          code: overview.market,
          currency: overview.storefrontCurrency,
          legalEntity: facts?.legalEntity,
          tradeName: facts?.legalEntityTradeName,
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _statusTag(context, overview.active, getTranslated('platform_admin_market_active', context)!,
              getTranslated('platform_admin_market_inactive', context)!),
          if (facts != null) ...[
            _statusTag(context, facts.legalReady, getTranslated('platform_admin_legal_ready', context)!,
                getTranslated('platform_admin_legal_not_ready', context)!),
            if (!facts.storefrontEnabled)
              _tag(context, getTranslated('platform_admin_storefronts_off', context)!, Theme.of(context).hintColor),
          ],
        ]),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        PlatformFiguresBlock(figures: overview.figures),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        _AlertCounts(counts: overview.alerts, onOpen: onOpenAlerts),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        PlatformSalesNote(sales: overview.figures.sales),
      ],
    );
  }

  Widget _statusTag(BuildContext context, bool isGood, String good, String bad) =>
      _tag(context, isGood ? good : bad, isGood ? LavkooPalette.of(context).success : LavkooPalette.of(context).warning,
          icon: isGood ? Icons.check_circle_outline : Icons.error_outline);
}

/// The figures a market and the bucket of orders without a market have in common.
///
/// The stock lines read in one order on purpose: what is at zero or low, what went
/// PAST zero (a subset of zero, and the sharper reading of the same products),
/// what is promised to orders and not yet shipped, and how a pooled stock is
/// divided. The last two are drawn only when the platform records them at all --
/// a zero there would say nothing is held when the truth is that nothing is
/// recorded -- and a note says so when either is missing.
///
/// Every value here is a whole count of products or units. There is no money on
/// this card: see [PlatformSalesNote] for the one thing that is not reported.
class PlatformFiguresBlock extends StatelessWidget {
  final PlatformFigures figures;

  const PlatformFiguresBlock({super.key, required this.figures});

  @override
  Widget build(BuildContext context) {
    final PlatformOrderFigures orders = figures.orders;
    final PlatformReservedStock? held = figures.reserved;
    final PlatformStockAllocation? pooled = figures.allocation;
    final List<MapEntry<String, int>> statuses =
        orders.byStatus.entries.where((MapEntry<String, int> entry) => entry.value > 0).toList();
    final DateTime? latestAt = orders.latestAt;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PlatformFigureRow(
          label: getTranslated('platform_admin_orders_in_window', context)!,
          value: '${orders.total}',
          emphasised: true),
      if (statuses.isNotEmpty) ...[
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Wrap(
          spacing: Dimensions.paddingSizeExtraSmall,
          runSpacing: Dimensions.paddingSizeExtraSmall,
          children: statuses
              .map((MapEntry<String, int> status) => _tag(
                  context,
                  '${PlatformAdminTexts.orderStatus(context, status.key)} ${status.value}',
                  Theme.of(context).primaryColor))
              .toList(),
        ),
      ],
      const SizedBox(height: 10),
      if (latestAt != null)
        PlatformFigureRow(
            label: getTranslated('platform_admin_latest_order', context)!, value: PlatformAdminTexts.moment(latestAt)),
      const SizedBox(height: 6),
      _FigureTiles(children: [
      PlatformFigureRow(isTile: true, 
          label: getTranslated('platform_admin_pending_fulfilment', context)!, value: '${figures.pendingFulfilment}', tone: figures.pendingFulfilment > 0 ? LavkooPalette.of(context).warning : null),
      PlatformFigureRow(isTile: true, 
          label: getTranslated('platform_admin_refund_requests', context)!, value: '${figures.refundRequests}'),
      PlatformFigureRow(isTile: true, 
          label: getTranslated('platform_admin_refund_requests_pending', context)!,
          value: '${figures.refundRequestsPending}', tone: figures.refundRequestsPending > 0 ? LavkooPalette.of(context).warning : null),
      PlatformFigureRow(isTile: true, label: getTranslated('platform_admin_stock_zero', context)!, value: '${figures.stockZero}', tone: figures.stockZero > 0 ? LavkooPalette.of(context).error : null),
      PlatformFigureRow(isTile: true, label: getTranslated('platform_admin_stock_low', context)!, value: '${figures.stockLow}'),
      PlatformFigureRow(isTile: true, 
          label: getTranslated('platform_admin_stock_oversold', context)!, value: '${figures.stockOversold}', tone: figures.stockOversold > 0 ? LavkooPalette.of(context).error : null),
      if (figures.stockOversold > 0)
        PlatformFigureRow(isTile: true, 
            label: getTranslated('platform_admin_stock_oversold_units', context)!,
            value: '${figures.stockOversoldUnits}', tone: figures.stockOversoldUnits > 0 ? LavkooPalette.of(context).error : null),
      if (held != null) ...[
        PlatformFigureRow(isTile: true, label: getTranslated('platform_admin_stock_reserved_holds', context)!, value: '${held.holds}'),
        PlatformFigureRow(isTile: true, label: getTranslated('platform_admin_stock_reserved_units', context)!, value: '${held.units}'),
      ],
      if (pooled != null) ...[
        PlatformFigureRow(isTile: true, label: getTranslated('platform_admin_stock_pools', context)!, value: '${pooled.pools}'),
        if (pooled.short > 0) ...[
          PlatformFigureRow(isTile: true, 
              label: getTranslated('platform_admin_stock_pools_short', context)!, value: '${pooled.short}'),
          PlatformFigureRow(isTile: true, 
              label: getTranslated('platform_admin_stock_pools_short_units', context)!,
              value: '${pooled.shortUnits}'),
        ],
      ],
      ]),
      if (held == null || pooled == null) ...[
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        PlatformFigureNote(text: getTranslated('platform_admin_stock_inventory_not_recorded', context)!),
      ],
    ]);
  }
}

/// Figures side by side, two to a line, and one to a line where the letters are too large for that.
class _FigureTiles extends StatelessWidget {
  final List<Widget> children;

  const _FigureTiles({required this.children});

  @override
  Widget build(BuildContext context) {
    final bool isLarge = MediaQuery.textScalerOf(context).scale(10) > 13;

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final int across = isLarge || room.maxWidth < 260 ? 1 : (room.maxWidth > 560 ? 3 : 2);
      final double width = ((room.maxWidth - 6 * (across - 1)) / across).floorToDouble();

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (int first = 0; first < children.length; first += across)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (int index = first; index < first + across && index < children.length; index++) ...[
                  if (index > first) const SizedBox(width: 6),
                  SizedBox(width: width, child: children[index]),
                ],
              ]),
            ),
          ),
      ]);
    });
  }
}

/// A line of small print under the figures: why one of them is missing, or what
/// is not reported at all. Never a figure itself.
class PlatformFigureNote extends StatelessWidget {
  final String text;

  const PlatformFigureNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.info_outline, size: Dimensions.iconSizeSmall, color: Theme.of(context).hintColor),
      const SizedBox(width: Dimensions.paddingSizeExtraSmall),
      Expanded(
        child: Text(
          text,
          style: robotoRegular.copyWith(fontSize: 12.5, color: Theme.of(context).hintColor),
        ),
      ),
    ]);
  }
}

/// A label and a figure on one line. The label wraps, where the reports' row cuts
/// it short, because at a large text size a cut label is a figure nobody can name.
class PlatformFigureRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasised;

  /// Drawn as a small slab, the figure large beside its name, to stand among others.
  final bool isTile;

  /// The colour of a figure that asks for somebody; the words beside it say the same without it.
  final Color? tone;

  const PlatformFigureRow(
      {super.key,
      required this.label,
      required this.value,
      this.emphasised = false,
      this.isTile = false,
      this.tone});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Widget name = Text(label, style: robotoRegular.copyWith(fontSize: 13, height: 1.4, color: palette.mutedText));

    if (isTile) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: const BoxConstraints(minHeight: 48),
        decoration: BoxDecoration(
          color: (tone ?? palette.surfaceAlt).withValues(alpha: tone == null ? .55 : .08),
          borderRadius: BorderRadius.circular(LavkooShape.inner),
        ),
        child: Row(children: [
          Text(value, style: robotoBold.copyWith(fontSize: 20, height: 1.2, color: tone ?? palette.text)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: palette.mutedText)),
          ),
        ]),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
          crossAxisAlignment: emphasised ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: name),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              flex: 5,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: robotoBold.copyWith(
                    fontSize: emphasised ? 24 : 14.5,
                    color: tone ?? (emphasised ? palette.primary : palette.text)),
              ),
            ),
          ]),
    );
  }
}

/// Where sales would be, and why they are not.
class PlatformSalesNote extends StatelessWidget {
  final PlatformSalesFigure sales;

  const PlatformSalesNote({super.key, required this.sales});

  @override
  Widget build(BuildContext context) => PlatformFigureNote(text: PlatformAdminTexts.sales(context, sales));
}

/// The orders that belong to no single market, kept apart from every market's own.
class PlatformUnattributedCard extends StatelessWidget {
  final PlatformUnattributedOverview unattributed;

  const PlatformUnattributedCard({super.key, required this.unattributed});

  @override
  Widget build(BuildContext context) {
    return ReportCardWidget(
      children: [
        Row(children: [
          Icon(Icons.help_outline, size: Dimensions.iconSizeMedium, color: Theme.of(context).hintColor),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Expanded(
            child: Text(getTranslated('platform_admin_unattributed_title', context)!,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(
          getTranslated('platform_admin_unattributed_explanation', context)!,
          style: robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        PlatformFiguresBlock(figures: unattributed.figures),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        PlatformSalesNote(sales: unattributed.figures.sales),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final String code;
  final String? currency;

  /// The company that sells in this market, as the platform answered it; null
  /// until the market itself has been read, and on a platform that names none.
  ///
  /// It is on the card because a market is a selling company and not only a
  /// country (GCC-20 AC2): the figures under it are that company's books, and
  /// an owner reading six cards has to be able to tell whose. It is drawn as a
  /// name and never beside a figure, which is the rule the money note keeps.
  final String? legalEntity;

  /// The name that company trades under, where the platform records one that is
  /// not the registered name. A second name for the same company, so it is read
  /// under the registered one, labelled as the configuration and report cards
  /// label it, and never in its place; where it IS the registered name there is
  /// nothing to add and the line is not drawn.
  final String? tradeName;

  const _Header({required this.code, this.currency, this.legalEntity, this.tradeName});

  @override
  Widget build(BuildContext context) {
    final String? entity = legalEntity;
    final String? trade = tradeName == entity ? null : tradeName;

    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: [
      Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
        child: MediaQuery.withNoTextScaling(
          child: Text(code, style: robotoBold.copyWith(fontSize: 15, color: palette.onPrimary)),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(PlatformAdminTexts.marketName(context, code),
              style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
          if (entity != null)
            Text(entity, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.5, color: palette.mutedText)),
          if (trade != null)
            Text('${getTranslated('platform_admin_trading_as', context)!} $trade',
                style: robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText)),
        ]),
      ),
      if (currency != null)
        Text(currency!, style: robotoBold.copyWith(fontSize: 14, color: palette.mutedText)),
    ]);
  }
}

class _AlertCounts extends StatelessWidget {
  final PlatformAlertCounts counts;
  final VoidCallback? onOpen;

  const _AlertCounts({required this.counts, this.onOpen});

  @override
  Widget build(BuildContext context) {
    if (counts.total == 0) {
      return Row(children: [
        Icon(Icons.notifications_none_rounded, size: Dimensions.iconSizeSmall, color: Theme.of(context).hintColor),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Expanded(
          child: Text(getTranslated('platform_admin_alerts_none', context)!,
              style: robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor)),
        ),
      ]);
    }

    final Widget tags =
        Wrap(spacing: Dimensions.paddingSizeExtraSmall, runSpacing: Dimensions.paddingSizeExtraSmall, children: [
      for (final (String severity, int count) in <(String, int)>[
        (PlatformSeverity.critical, counts.critical),
        (PlatformSeverity.warning, counts.warning),
        (PlatformSeverity.info, counts.info),
      ])
        if (count > 0)
          _tag(context, '${PlatformAdminTexts.severity(context, severity)} $count',
              PlatformSeverityStyle.color(context, severity),
              icon: PlatformSeverityStyle.icon(severity)),
    ]);
    if (onOpen == null) return tags;

    return Semantics(
      button: true,
      hint: getTranslated('platform_admin_open_alerts', context),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          child: Row(children: [
            Expanded(child: tags),
            Icon(Icons.chevron_right, color: Theme.of(context).hintColor),
          ]),
        ),
      ),
    );
  }
}

/// A small label with a colour that says how it stands, and words that say it too.
Widget _tag(BuildContext context, String label, Color color, {IconData? icon}) => Container(
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeOrder),
      decoration:
          BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(Dimensions.radiusPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: Dimensions.iconSizeSmall, color: color),
          const SizedBox(width: Dimensions.paddingSizeVeryTiny),
        ],
        Flexible(
            child: Text(label, style: robotoMedium.copyWith(fontSize: 12.5, color: color))),
      ]),
    );
