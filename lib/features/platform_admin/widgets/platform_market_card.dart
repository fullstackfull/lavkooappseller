import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_code_disc.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_sales_block.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// One market, as the platform owner reads it: whether it is open and legally
/// ready, what it sold, what its orders are doing, what waits, what was asked
/// back, what is short and what is wrong.
///
/// Every figure is the market's own and nothing here is added to another
/// market's. The one money figure is [PlatformSalesBlock].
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

    return LavkooCardWidget(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Header(
          code: overview.market,
          isOpen: overview.active,
          currency: overview.storefrontCurrency,
          legalEntity: facts?.legalEntity,
          tradeName: facts?.legalEntityTradeName,
        ),
        const SizedBox(height: 14),
        Wrap(spacing: 16, runSpacing: 8, children: [
          _Standing(
              isReady: overview.active,
              ready: getTranslated('platform_admin_market_active', context)!,
              notYet: getTranslated('platform_admin_market_inactive', context)!),
          if (facts != null) ...[
            _Standing(
                isReady: facts.legalReady,
                ready: getTranslated('platform_admin_legal_ready', context)!,
                notYet: getTranslated('platform_admin_legal_not_ready', context)!),
            if (!facts.storefrontEnabled)
              Text(getTranslated('platform_admin_storefronts_off', context)!,
                  style: LavkooType.note.copyWith(color: LavkooPalette.of(context).mutedText)),
          ],
        ]),
        const SizedBox(height: 18),
        PlatformSalesBlock(sales: overview.figures.sales, company: facts?.legalEntity),
        const _Hairline(),
        PlatformFiguresBlock(figures: overview.figures),
        const _Hairline(),
        _AlertCounts(counts: overview.alerts, onOpen: onOpenAlerts),
      ]),
    );
  }
}

/// Whether a thing a market needs is there: a mark and the words for it. What is not there yet is no fault, and waits.
class _Standing extends StatelessWidget {
  final bool isReady;
  final String ready;
  final String notYet;

  const _Standing({required this.isReady, required this.ready, required this.notYet});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(mainAxisSize: MainAxisSize.min, children: [
      LavkooStateMark(isReady ? LavkooState.delivered : LavkooState.waiting, size: 16),
      const SizedBox(width: 7),
      Flexible(
        child: Text(isReady ? ready : notYet,
            style: LavkooType.words(13.5, FontWeight.w700, isReady ? palette.text : palette.warning)
                .copyWith(height: 1.35)),
      ),
    ]);
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Divider(height: 1),
      );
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
/// Every value here is a whole count of products or units, and none is money.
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

    final Color waits = LavkooPalette.of(context).warning;

    Widget figure(String label, int count, {bool wantsAHand = false}) => PlatformFigureRow(
        isTile: true,
        label: label,
        value: '$count',
        tone: wantsAHand && count > 0 ? waits : null);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      PlatformFigureRow(
          label: getTranslated('platform_admin_orders_in_window', context)!,
          value: '${orders.total}',
          emphasised: true),
      if (statuses.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final MapEntry<String, int> status in statuses)
              _OrdersOfAState(status: status.key, count: status.value),
          ],
        ),
      ],
      if (latestAt != null) ...[
        const SizedBox(height: 8),
        PlatformFigureRow(
            label: getTranslated('platform_admin_latest_order', context)!, value: PlatformAdminTexts.moment(latestAt)),
      ],
      const SizedBox(height: 10),
      _FigureTiles(children: [
        figure(getTranslated('platform_admin_pending_fulfilment', context)!, figures.pendingFulfilment, wantsAHand: true),
        figure(getTranslated('platform_admin_refund_requests', context)!, figures.refundRequests),
        figure(getTranslated('platform_admin_refund_requests_pending', context)!, figures.refundRequestsPending, wantsAHand: true),
        figure(getTranslated('platform_admin_stock_zero', context)!, figures.stockZero, wantsAHand: true),
        figure(getTranslated('platform_admin_stock_low', context)!, figures.stockLow),
        figure(getTranslated('platform_admin_stock_oversold', context)!, figures.stockOversold, wantsAHand: true),
        if (figures.stockOversold > 0)
          figure(getTranslated('platform_admin_stock_oversold_units', context)!, figures.stockOversoldUnits, wantsAHand: true),
        if (held != null) ...[
          figure(getTranslated('platform_admin_stock_reserved_holds', context)!, held.holds),
          figure(getTranslated('platform_admin_stock_reserved_units', context)!, held.units),
        ],
        if (pooled != null) ...[
          figure(getTranslated('platform_admin_stock_pools', context)!, pooled.pools),
          if (pooled.short > 0) ...[
            figure(getTranslated('platform_admin_stock_pools_short', context)!, pooled.short),
            figure(getTranslated('platform_admin_stock_pools_short_units', context)!, pooled.shortUnits),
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

/// How many orders stand at one place of their way, with the mark that place has everywhere in the app.
class _OrdersOfAState extends StatelessWidget {
  final String status;
  final int count;

  const _OrdersOfAState({required this.status, required this.count});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        LavkooStateMark(LavkooState.ofOrder(status), size: 16),
        const SizedBox(width: 7),
        Flexible(
          child: Text('${PlatformAdminTexts.orderStatus(context, status)} $count',
              style: LavkooType.words(13.5, FontWeight.w600, LavkooPalette.of(context).secondText)),
        ),
      ]);
}

/// Figures side by side, two to a line, and one to a line where the letters are too large for that.
class _FigureTiles extends StatelessWidget {
  final List<Widget> children;

  const _FigureTiles({required this.children});

  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    final bool isLarge = MediaQuery.textScalerOf(context).scale(10) > 13;

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final int across = isLarge || room.maxWidth < 260 ? 1 : (room.maxWidth > 560 ? 3 : 2);
      final double width = ((room.maxWidth - _gap * (across - 1)) / across).floorToDouble();

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (int first = 0; first < children.length; first += across)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (int index = first; index < first + across && index < children.length; index++) ...[
                  if (index > first) const SizedBox(width: _gap),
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
    final Color ink = LavkooPalette.of(context).mutedText;

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 3), child: Icon(Icons.info_outline, size: 15, color: ink)),
      const SizedBox(width: 7),
      Expanded(child: Text(text, style: LavkooType.small.copyWith(height: 1.45, color: ink))),
    ]);
  }
}

/// A label and a figure on one line. The label wraps, where the reports' row cuts
/// it short, because at a large text size a cut label is a figure nobody can name.
class PlatformFigureRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasised;

  /// The figure before its name, to stand among others.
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

    if (isTile) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 34),
            child: LavkooFigureText(value, size: 24, weight: 300, color: tone ?? palette.text),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(label,
                style: LavkooType.words(13, tone == null ? FontWeight.w500 : FontWeight.w700, tone ?? palette.secondText)
                    .copyWith(height: 1.3)),
          ),
        ]),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
          crossAxisAlignment: emphasised ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Text(label,
                  style: emphasised
                      ? LavkooType.label.copyWith(height: 1.4, color: palette.text)
                      : LavkooType.small.copyWith(height: 1.4, color: palette.mutedText)),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              flex: 5,
              child: emphasised
                  ? Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: LavkooFigureText(value, size: 30, color: tone ?? palette.text),
                    )
                  : Text(value,
                      textAlign: TextAlign.end,
                      style: LavkooType.words(14, FontWeight.w700, tone ?? palette.text).copyWith(height: 1.35)),
            ),
          ]),
    );
  }
}

/// The orders that belong to no single market, kept apart from every market's own.
class PlatformUnattributedCard extends StatelessWidget {
  final PlatformUnattributedOverview unattributed;

  const PlatformUnattributedCard({super.key, required this.unattributed});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.help_outline, size: 24, color: palette.mutedText),
          const SizedBox(width: 12),
          Expanded(
            child: Text(getTranslated('platform_admin_unattributed_title', context)!,
                style: LavkooType.title.copyWith(color: palette.text)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(getTranslated('platform_admin_unattributed_explanation', context)!,
            style: LavkooType.note.copyWith(height: 1.5, color: palette.mutedText)),
        const SizedBox(height: 18),
        PlatformSalesBlock(sales: unattributed.figures.sales),
        const _Hairline(),
        PlatformFiguresBlock(figures: unattributed.figures),
      ]),
    );
  }
}

class _Header extends StatelessWidget {
  final String code;
  final bool isOpen;
  final String? currency;

  /// The company that sells in this market, as the platform answered it; null
  /// until the market itself has been read, and on a platform that names none.
  ///
  /// It is on the card because a market is a selling company and not only a
  /// country (GCC-20 AC2): the figures under it are that company's books, and
  /// an owner reading six cards has to be able to tell whose. It is drawn as a
  /// name and never beside a figure.
  final String? legalEntity;

  /// The name that company trades under, where the platform records one that is
  /// not the registered name. A second name for the same company, so it is read
  /// under the registered one, labelled as the configuration and report cards
  /// label it, and never in its place; where it IS the registered name there is
  /// nothing to add and the line is not drawn.
  final String? tradeName;

  const _Header({required this.code, required this.isOpen, this.currency, this.legalEntity, this.tradeName});

  @override
  Widget build(BuildContext context) {
    final String? entity = legalEntity;
    final String? trade = tradeName == entity ? null : tradeName;

    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: [
      PlatformCodeDisc(code, isOpen: isOpen),
      const SizedBox(width: 13),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(PlatformAdminTexts.marketName(context, code),
              style: LavkooType.words(19, FontWeight.w800, palette.text)),
          if (entity != null)
            LavkooNameText(entity, style: LavkooType.note.copyWith(height: 1.45, color: palette.mutedText)),
          if (trade != null)
            Text('${getTranslated('platform_admin_trading_as', context)!} $trade',
                style: LavkooType.small.copyWith(height: 1.45, color: palette.mutedText)),
        ]),
      ),
      if (currency != null) ...[
        const SizedBox(width: 10),
        Text(currency!, style: LavkooType.figure(13.5, weight: 600, color: palette.mutedText)),
      ],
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
        const LavkooStateMark(LavkooState.delivered, size: 16),
        const SizedBox(width: 7),
        Expanded(
          child: Text(getTranslated('platform_admin_alerts_none', context)!,
              style: LavkooType.note.copyWith(color: LavkooPalette.of(context).mutedText)),
        ),
      ]);
    }

    final Widget tags = Wrap(spacing: 14, runSpacing: 8, children: [
      for (final (String severity, int count) in <(String, int)>[
        (PlatformSeverity.critical, counts.critical),
        (PlatformSeverity.warning, counts.warning),
        (PlatformSeverity.info, counts.info),
      ])
        if (count > 0) _AlertsOfASeverity(severity: severity, count: count),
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(children: [
              Expanded(child: tags),
              Icon(Icons.chevron_right, color: LavkooPalette.of(context).mutedText),
            ]),
          ),
        ),
      ),
    );
  }
}

class _AlertsOfASeverity extends StatelessWidget {
  final String severity;
  final int count;

  const _AlertsOfASeverity({required this.severity, required this.count});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        LavkooUrgencyMark(PlatformSeverityStyle.urgency(severity), icon: PlatformSeverityStyle.icon(severity), size: 28),
        const SizedBox(width: 8),
        Flexible(
          child: Text('${PlatformAdminTexts.severity(context, severity)} $count',
              style: LavkooType.words(13.5, FontWeight.w700, PlatformSeverityStyle.color(context, severity))),
        ),
      ]);
}
