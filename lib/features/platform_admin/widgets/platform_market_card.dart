import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/awning_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_doorway.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_sales_block.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One market as a shop of the street: its awning is out while the market is open, and in its window stand what it sold, how
/// its orders go and what its shelves lack.
///
/// Every figure is the market's own and nothing here is added to another market's. The one money figure is
/// [PlatformSalesBlock].
class PlatformMarketCard extends StatelessWidget {
  final PlatformMarketOverview overview;

  /// What the platform says about the market itself; null until it has been read.
  final PlatformMarketModel? market;

  /// Opens the alerts of this market. Null where they cannot be opened from here: the counts are then only read.
  final VoidCallback? onOpenAlerts;

  const PlatformMarketCard(
      {super.key, required this.overview, this.market, this.onOpenAlerts});

  /// How far the shop begins under the top of its awning, and how much of it the awning covers when it is out and when not.
  static const double _roof = 6;
  static const double _underTheCloth = 66;
  static const double _underTheRoll = 26;

  @override
  Widget build(BuildContext context) {
    final PlatformMarketModel? facts = market;

    return Stack(children: <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(
            AwningWidget.overTheSides, _roof, AwningWidget.overTheSides, 0),
        child: LavkooPaneWidget(
          padding: EdgeInsets.fromLTRB(
              16, overview.active ? _underTheCloth : _underTheRoll, 16, 18),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Door(
                  code: overview.market,
                  isOpen: overview.active,
                  currency: overview.storefrontCurrency,
                  legalEntity: facts?.legalEntity,
                  tradeName: facts?.legalEntityTradeName,
                ),
                const SizedBox(height: 14),
                _Standings(isOpen: overview.active, facts: facts),
                const SizedBox(height: 10),
                _AlertCounts(counts: overview.alerts, onOpen: onOpenAlerts),
                const _Between(),
                PlatformSalesBlock(
                    sales: overview.figures.sales, company: facts?.legalEntity),
                const _Between(),
                PlatformFiguresBlock(figures: overview.figures),
              ]),
        ),
      ),
      Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AwningWidget(isOut: overview.active)),
    ]);
  }
}

/// The door of the shop with its flag, the name of the market and the company that sells in it.
///
/// The company is on the card because a market is a selling company and not only a country (GCC-20 AC2): the figures under it
/// are that company's books, and an owner reading six cards has to be able to tell whose. The name it trades under is a second
/// name for the same company, so it is read under the registered one and never in its place.
class _Door extends StatelessWidget {
  const _Door(
      {required this.code,
      required this.isOpen,
      this.currency,
      this.legalEntity,
      this.tradeName});

  final String code;
  final bool isOpen;
  final String? currency;
  final String? legalEntity;
  final String? tradeName;

  @override
  Widget build(BuildContext context) {
    final String? entity = legalEntity;
    final String? trade = tradeName == entity ? null : tradeName;
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: <Widget>[
      PlatformDoorway.of(code, isLit: isOpen, width: 48),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(PlatformAdminTexts.marketName(context, code),
                  style: LavkooType.words(20, FontWeight.w800, palette.text)),
              if (entity != null)
                LavkooNameText(entity,
                    style: LavkooType.note
                        .copyWith(height: 1.45, color: palette.mutedText)),
              if (trade != null)
                Text(
                    '${getTranslated('platform_admin_trading_as', context)!} $trade',
                    style: LavkooType.note
                        .copyWith(height: 1.45, color: palette.mutedText)),
            ]),
      ),
      if (currency != null) ...<Widget>[
        const SizedBox(width: 10),
        Text(currency!,
            style:
                LavkooType.figure(14, weight: 600, color: palette.mutedText)),
      ],
    ]);
  }
}

/// Whether what a market needs is there: open, with its documents, with its shops on.
class _Standings extends StatelessWidget {
  const _Standings({required this.isOpen, required this.facts});

  final bool isOpen;
  final PlatformMarketModel? facts;

  @override
  Widget build(BuildContext context) {
    final PlatformMarketModel? known = facts;

    return Wrap(spacing: 16, runSpacing: 8, children: <Widget>[
      _Standing(
          isReady: isOpen,
          words: isOpen
              ? getTranslated('platform_admin_market_active', context)!
              : getTranslated('platform_admin_market_inactive', context)!),
      if (known != null) ...<Widget>[
        _Standing(
            isReady: known.legalReady,
            words: known.legalReady
                ? getTranslated('platform_admin_legal_ready', context)!
                : getTranslated('platform_admin_legal_not_ready', context)!),
        if (!known.storefrontEnabled)
          Text(getTranslated('platform_admin_storefronts_off', context)!,
              style: LavkooType.note
                  .copyWith(color: LavkooPalette.of(context).mutedText)),
      ],
    ]);
  }
}

/// A mark and the words for it. What is not there yet is no fault, and waits.
class _Standing extends StatelessWidget {
  const _Standing({required this.isReady, required this.words});

  final bool isReady;
  final String words;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      LavkooStateMark(isReady ? LavkooState.delivered : LavkooState.waiting,
          size: 16),
      const SizedBox(width: 7),
      Flexible(
        child: Text(words,
            style: LavkooType.words(14, FontWeight.w700,
                    isReady ? palette.text : palette.warning)
                .copyWith(height: 1.35)),
      ),
    ]);
  }
}

class _Between extends StatelessWidget {
  const _Between();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: LavkooDottedLineWidget(),
      );
}

/// The figures a market and the bucket of orders without a market have in common.
///
/// The bottles of the shelf read in one order on purpose: what is at zero or low, what went PAST zero (a subset of zero, and
/// the sharper reading of the same products), what is promised to orders and not yet shipped, and how a pooled stock is
/// divided. The last two are drawn only when the platform records them at all -- a zero there would say nothing is held when
/// the truth is that nothing is recorded -- and a note says so when either is missing.
///
/// Every value here is a whole count of products or units, and none is money.
class PlatformFiguresBlock extends StatelessWidget {
  final PlatformFigures figures;

  const PlatformFiguresBlock({super.key, required this.figures});

  @override
  Widget build(BuildContext context) {
    final PlatformReservedStock? held = figures.reserved;
    final PlatformStockAllocation? pooled = figures.allocation;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OrdersOnTheirWay(figures: figures),
          const SizedBox(height: 16),
          _FigureTiles(children: <Widget>[
            _figure(
                context,
                getTranslated('platform_admin_stock_zero', context)!,
                figures.stockZero,
                wantsAHand: true,
                bottle: LavkooLevel.gone),
            _figure(
                context,
                getTranslated('platform_admin_stock_low', context)!,
                figures.stockLow,
                bottle: LavkooLevel.low),
            _figure(
                context,
                getTranslated('platform_admin_stock_oversold', context)!,
                figures.stockOversold,
                wantsAHand: true),
            if (figures.stockOversold > 0)
              _figure(
                  context,
                  getTranslated(
                      'platform_admin_stock_oversold_units', context)!,
                  figures.stockOversoldUnits,
                  wantsAHand: true),
            if (held != null) ...<Widget>[
              _figure(
                  context,
                  getTranslated(
                      'platform_admin_stock_reserved_holds', context)!,
                  held.holds),
              _figure(
                  context,
                  getTranslated(
                      'platform_admin_stock_reserved_units', context)!,
                  held.units),
            ],
            if (pooled != null) ...<Widget>[
              _figure(
                  context,
                  getTranslated('platform_admin_stock_pools', context)!,
                  pooled.pools),
              if (pooled.short > 0) ...<Widget>[
                _figure(
                    context,
                    getTranslated('platform_admin_stock_pools_short', context)!,
                    pooled.short),
                _figure(
                    context,
                    getTranslated(
                        'platform_admin_stock_pools_short_units', context)!,
                    pooled.shortUnits),
              ],
            ],
          ]),
          if (held == null || pooled == null) ...<Widget>[
            const SizedBox(height: 8),
            PlatformFigureNote(
                text: getTranslated(
                    'platform_admin_stock_inventory_not_recorded', context)!),
          ],
        ]);
  }

  static Widget _figure(BuildContext context, String label, int count,
          {bool wantsAHand = false, LavkooLevel? bottle}) =>
      PlatformFigureRow(
        isTile: true,
        label: label,
        value: '$count',
        tone:
            wantsAHand && count > 0 ? LavkooPalette.of(context).warning : null,
        mark: bottle == null
            ? null
            : LavkooBottleWidget(
                bottle: LavkooBottle.square,
                level: bottle == LavkooLevel.low ? .24 : 0,
                state: bottle,
                height: 38),
      );
}

/// The orders of these days: how many, where on their way they stand, and what of them still wants a hand.
class _OrdersOnTheirWay extends StatelessWidget {
  const _OrdersOnTheirWay({required this.figures});

  final PlatformFigures figures;

  @override
  Widget build(BuildContext context) {
    final PlatformOrderFigures orders = figures.orders;
    final DateTime? latestAt = orders.latestAt;
    final Color waits = LavkooPalette.of(context).warning;
    final List<MapEntry<String, int>> statuses = orders.byStatus.entries
        .where((MapEntry<String, int> entry) => entry.value > 0)
        .toList();

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PlatformFigureRow(
              label: getTranslated('platform_admin_orders_in_window', context)!,
              value: '${orders.total}',
              emphasised: true),
          if (statuses.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(spacing: 16, runSpacing: 8, children: <Widget>[
              for (final MapEntry<String, int> status in statuses)
                _OrdersOfAState(status: status.key, count: status.value),
            ]),
          ],
          const SizedBox(height: 12),
          PlatformFigureRow(
              label:
                  getTranslated('platform_admin_pending_fulfilment', context)!,
              value: '${figures.pendingFulfilment}',
              tone: figures.pendingFulfilment > 0 ? waits : null),
          PlatformFigureRow(
              label: getTranslated('platform_admin_refund_requests', context)!,
              value: '${figures.refundRequests}'),
          PlatformFigureRow(
              label: getTranslated(
                  'platform_admin_refund_requests_pending', context)!,
              value: '${figures.refundRequestsPending}',
              tone: figures.refundRequestsPending > 0 ? waits : null),
          if (latestAt != null)
            PlatformFigureRow(
                label: getTranslated('platform_admin_latest_order', context)!,
                value: PlatformAdminTexts.moment(latestAt)),
        ]);
  }
}

/// How many orders stand at one place of their way, with the mark that place has everywhere in the app.
class _OrdersOfAState extends StatelessWidget {
  final String status;
  final int count;

  const _OrdersOfAState({required this.status, required this.count});

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        LavkooStateMark(LavkooState.ofOrder(status), size: 16),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
              '${PlatformAdminTexts.orderStatus(context, status)} $count',
              style: LavkooType.words(
                  14, FontWeight.w600, LavkooPalette.of(context).secondText)),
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
      final int across =
          isLarge || room.maxWidth < 260 ? 1 : (room.maxWidth > 560 ? 3 : 2);
      final double width =
          ((room.maxWidth - _gap * (across - 1)) / across).floorToDouble();

      return Wrap(spacing: _gap, runSpacing: 6, children: <Widget>[
        for (final Widget child in children)
          SizedBox(width: width, child: child),
      ]);
    });
  }
}

/// A line of small print under the figures: why one of them is missing, or what is not reported at all. Never a figure itself.
class PlatformFigureNote extends StatelessWidget {
  final String text;

  const PlatformFigureNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Text(text,
      style: LavkooType.note
          .copyWith(height: 1.5, color: LavkooPalette.of(context).mutedText));
}

/// A label and a figure on one line. The label wraps, where the reports' row cuts it short, because at a large text size a cut
/// label is a figure nobody can name.
class PlatformFigureRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasised;

  /// The figure before its name, to stand among others.
  final bool isTile;

  /// What the figure counts, drawn before it.
  final Widget? mark;

  /// The colour of a figure that asks for somebody; the words beside it say the same without it.
  final Color? tone;

  const PlatformFigureRow(
      {super.key,
      required this.label,
      required this.value,
      this.emphasised = false,
      this.isTile = false,
      this.mark,
      this.tone});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return isTile ? _tile(palette) : _line(palette);
  }

  Widget _tile(LavkooPalette palette) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(children: <Widget>[
          if (mark != null) ...<Widget>[mark!, const SizedBox(width: 10)],
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 22),
            child: LavkooFigureText(value,
                size: 25, weight: 300, color: tone ?? palette.text),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                style: LavkooType.words(
                        13.5,
                        tone == null ? FontWeight.w500 : FontWeight.w700,
                        tone ?? palette.secondText)
                    .copyWith(height: 1.3)),
          ),
        ]),
      );

  /// A figure steps down rather than break onto a second line; words may.
  Widget _value(LavkooPalette palette) {
    final bool isAFigure = value.length < 26 && value.contains(RegExp(r'\d'));
    final Text written = Text(value,
        softWrap: !isAFigure,
        textAlign: TextAlign.end,
        style: LavkooType.words(14.5, FontWeight.w700, tone ?? palette.text)
            .copyWith(height: 1.35));

    return isAFigure
        ? FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: written)
        : written;
  }

  Widget _line(LavkooPalette palette) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
            crossAxisAlignment: emphasised
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                flex: 6,
                child: Text(label,
                    style: emphasised
                        ? LavkooType.label
                            .copyWith(height: 1.4, color: palette.text)
                        : LavkooType.note
                            .copyWith(height: 1.4, color: palette.secondText)),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: emphasised
                    ? Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: LavkooFigureText(value,
                            size: 32, color: tone ?? palette.text),
                      )
                    : _value(palette),
              ),
            ]),
      );
}

/// The orders that belong to no single market: a parcel without an address, kept apart from every market's own.
class PlatformUnattributedCard extends StatelessWidget {
  final PlatformUnattributedOverview unattributed;

  const PlatformUnattributedCard({super.key, required this.unattributed});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      margin: const EdgeInsets.symmetric(horizontal: AwningWidget.overTheSides),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(children: <Widget>[
              Expanded(
                child: Text(
                    getTranslated(
                        'platform_admin_unattributed_title', context)!,
                    style: LavkooType.title
                        .copyWith(height: 1.35, color: palette.text)),
              ),
              Icon(Icons.help_outline_rounded, size: 30, color: palette.accent),
            ]),
            const SizedBox(height: 6),
            Text(
                getTranslated(
                    'platform_admin_unattributed_explanation', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.mutedText)),
            const _Between(),
            PlatformSalesBlock(sales: unattributed.figures.sales),
            const _Between(),
            PlatformFiguresBlock(figures: unattributed.figures),
          ]),
    );
  }
}

/// How many alerts of each kind the market has, and the way to them.
class _AlertCounts extends StatelessWidget {
  final PlatformAlertCounts counts;
  final VoidCallback? onOpen;

  const _AlertCounts({required this.counts, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    if (counts.total == 0) {
      return Row(children: <Widget>[
        const LavkooStateMark(LavkooState.delivered, size: 16),
        const SizedBox(width: 7),
        Expanded(
          child: Text(getTranslated('platform_admin_alerts_none', context)!,
              style: LavkooType.note.copyWith(color: palette.mutedText)),
        ),
      ]);
    }

    final Widget lamps = Wrap(spacing: 16, runSpacing: 8, children: <Widget>[
      for (final (String severity, int count) in <(String, int)>[
        (PlatformSeverity.critical, counts.critical),
        (PlatformSeverity.warning, counts.warning),
        (PlatformSeverity.info, counts.info),
      ])
        if (count > 0) _AlertsOfASeverity(severity: severity, count: count),
    ]);
    if (onOpen == null) return lamps;

    return Semantics(
      button: true,
      hint: getTranslated('platform_admin_open_alerts', context),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(LavkooShape.input),
          child: Ink(
            decoration: BoxDecoration(
              color: palette.fill,
              borderRadius: BorderRadius.circular(LavkooShape.input),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(children: <Widget>[
                Expanded(child: lamps),
                Icon(Icons.chevron_right, color: palette.mutedText),
              ]),
            ),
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
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        LavkooUrgencyMark(PlatformSeverityStyle.urgency(severity),
            icon: PlatformSeverityStyle.icon(severity), size: 28),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
              '${PlatformAdminTexts.severity(context, severity)} $count',
              style: LavkooType.words(14, FontWeight.w700,
                  PlatformSeverityStyle.color(context, severity))),
        ),
      ]);
}
