import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_doorway.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What one market runs on, as a board of lamps (L-09). A lamp burns where something waits for somebody, and the figures of that
/// part then stand under the board; a touch shows those of any other part, or puts them away.
///
/// The parts are never added together, and no figure is called bad: the thresholds belong to whoever is watching. Under each
/// figure stands the server's sentence about what it counts. Of webhooks nothing is drawn for a server that counts none.
class PlatformHealthCard extends StatefulWidget {
  final PlatformMarketHealth health;

  /// What each figure means, keyed by its path, as the server sent it.
  final Map<String, String> means;

  const PlatformHealthCard(
      {super.key, required this.health, this.means = const <String, String>{}});

  @override
  State<PlatformHealthCard> createState() => _PlatformHealthCardState();
}

class _PlatformHealthCardState extends State<PlatformHealthCard> {
  /// The parts that were touched: shown though nothing waits there, or put away though something does.
  final Set<String> _touched = <String>{};

  bool _isShown(_Part part) => part.waits != _touched.contains(part.name);

  void _touch(_Part part) => setState(() {
        if (!_touched.remove(part.name)) _touched.add(part.name);
      });

  @override
  Widget build(BuildContext context) {
    final List<_Part> parts = _partsOf(context, widget.health);
    final List<_Part> shown = parts.where(_isShown).toList();

    return LavkooPaneWidget(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Head(health: widget.health, means: widget.means),
            const SizedBox(height: 18),
            _Board(parts: parts, isShown: _isShown, onTouch: _touch),
            LavkooGrowWidget(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final _Part part in shown)
                      _Figures(part: part, means: widget.means),
                  ]),
            ),
          ]),
    );
  }

  static List<_Part> _partsOf(
      BuildContext context, PlatformMarketHealth health) {
    final PlatformWebhookHealth? webhooks = health.webhooks;
    final DateTime? posted = health.books.lastPostedAt;

    return <_Part>[
      _Part(
        name: getTranslated('platform_admin_health_part_payments', context)!,
        icon: Icons.payments_outlined,
        counts: <_Count>[
          _Count(getTranslated('platform_admin_stuck_payments', context)!,
              health.payments.stuckAttempts, 'payments.stuck_attempts'),
          _Count(
              getTranslated('platform_admin_reconciliation_breaks', context)!,
              health.payments.reconciliationBreaks,
              'payments.reconciliation_breaks'),
        ],
      ),
      _Part(
        name: getTranslated('platform_admin_sales_channels', context)!,
        icon: Icons.storefront_outlined,
        counts: <_Count>[
          _Count(getTranslated('platform_admin_failing', context)!,
              health.channels.failingResources,
              'integrations.channels.failing_resources'),
          _Count(getTranslated('platform_admin_late', context)!,
              health.channels.lateResources,
              'integrations.channels.late_resources'),
          _Count.of(getTranslated('platform_admin_accounts', context)!,
              health.channels.accounts),
        ],
        last: _lastSuccess(context, health.channels.lastSuccessAt),
      ),
      _Part(
        name: getTranslated('platform_admin_carriers', context)!,
        icon: Icons.local_shipping_outlined,
        counts: <_Count>[
          _Count(getTranslated('platform_admin_failing', context)!,
              health.carriers.failingCapabilities,
              'integrations.carriers.failing_capabilities'),
          _Count(getTranslated('platform_admin_late', context)!,
              health.carriers.lateCapabilities,
              'integrations.carriers.late_capabilities'),
          _Count.of(getTranslated('platform_admin_connections', context)!,
              health.carriers.connections),
        ],
        last: _lastSuccess(context, health.carriers.lastSuccessAt),
      ),
      if (webhooks != null)
        _Part(
          name: getTranslated('platform_admin_health_part_webhooks', context)!,
          icon: Icons.webhook_rounded,
          counts: <_Count>[
            _Count(
                getTranslated('platform_admin_failed_webhook_events', context)!,
                webhooks.failedEvents,
                'integrations.webhooks.failed_events'),
            _Count(
                getTranslated('platform_admin_failed_carrier_events', context)!,
                webhooks.failedCarrierEvents,
                'integrations.webhooks.failed_carrier_events'),
            _Count(
                getTranslated('platform_admin_failed_payment_events', context)!,
                webhooks.failedPaymentEvents,
                'integrations.webhooks.failed_payment_events'),
            _Count(
                getTranslated(
                    'platform_admin_failed_shop_deliveries', context)!,
                webhooks.failedShopDeliveries,
                'integrations.webhooks.failed_shop_deliveries'),
          ],
        ),
      _Part(
        name: getTranslated('platform_admin_books', context)!,
        icon: Icons.account_balance_outlined,
        counts: <_Count>[
          _Count(
              getTranslated(
                  'platform_admin_postings_needing_a_person', context)!,
              health.books.postingsNeedingAPerson,
              'integrations.books.postings_needing_a_person'),
          _Count(getTranslated('platform_admin_overdue_postings', context)!,
              health.books.overduePostings,
              'integrations.books.overdue_postings'),
          _Count.of(getTranslated('platform_admin_queued_postings', context)!,
              health.books.queuedPostings,
              path: 'integrations.books.queued_postings'),
        ],
        last: posted == null
            ? getTranslated('platform_admin_never_posted', context)!
            : '${getTranslated('platform_admin_last_posted', context)!}: ${PlatformAdminTexts.moment(posted)}',
      ),
      _Part(
        name: getTranslated('platform_admin_issues', context)!,
        icon: Icons.gpp_maybe_outlined,
        counts: <_Count>[
          _Count(getTranslated('platform_admin_open_shop_issues', context)!,
              health.issues.openShopIssues, 'issues.open_shop_issues'),
          _Count(getTranslated('platform_admin_pending_approvals', context)!,
              health.issues.pendingApprovals, 'issues.pending_approvals'),
        ],
      ),
    ];
  }

  static String _lastSuccess(BuildContext context, DateTime? at) => at == null
      ? getTranslated('platform_admin_never_succeeded', context)!
      : '${getTranslated('platform_admin_last_success', context)!}: ${PlatformAdminTexts.moment(at)}';
}

/// One lamp of the board: its figures, and when it last went well.
class _Part {
  const _Part(
      {required this.name,
      required this.icon,
      required this.counts,
      this.last});

  final String name;
  final IconData icon;
  final List<_Count> counts;
  final String? last;

  bool get waits => counts.any((_Count count) => count.waits);
}

/// A figure, and the path the server explains it by.
class _Count {
  const _Count(this.name, this.value, this.path) : _wantsSomebody = true;

  /// A figure that only describes the part, and lights no lamp.
  const _Count.of(this.name, this.value, {this.path}) : _wantsSomebody = false;

  final String name;
  final int value;
  final String? path;
  final bool _wantsSomebody;

  bool get waits => _wantsSomebody && value > 0;
}

/// Which market the board is of, or that its rows belong to none.
class _Head extends StatelessWidget {
  const _Head({required this.health, required this.means});

  final PlatformMarketHealth health;
  final Map<String, String> means;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? market = health.market;
    final String? note = market == null
        ? PlatformAdminTexts.meaning(context, 'unattributed', means)
        : health.legalEntity;

    return Row(children: <Widget>[
      if (market == null)
        const PlatformAdminEmblem(icon: Icons.help_outline_rounded)
      else
        PlatformDoorway.of(market, isLit: health.needsAttention),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                  market == null
                      ? getTranslated('platform_admin_unattributed', context)!
                      : PlatformAdminTexts.marketName(context, market),
                  style: LavkooType.words(19, FontWeight.w800, palette.text)
                      .copyWith(height: 1.3)),
              if (note != null)
                LavkooNameText(note,
                    style: LavkooType.note
                        .copyWith(height: 1.5, color: palette.secondText)),
            ]),
      ),
    ]);
  }
}

class _Board extends StatelessWidget {
  const _Board(
      {required this.parts, required this.isShown, required this.onTouch});

  final List<_Part> parts;
  final bool Function(_Part part) isShown;
  final ValueChanged<_Part> onTouch;

  static const int _inARow = 3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints given) => Wrap(
          runSpacing: 14,
          children: <Widget>[
            for (final _Part part in parts)
              SizedBox(
                width: given.maxWidth / _inARow,
                child: _Lamp(
                    part: part,
                    isShown: isShown(part),
                    onTap: () => onTouch(part)),
              ),
          ],
        ),
      );
}

/// A lamp of the board with the name of what it watches.
class _Lamp extends StatelessWidget {
  const _Lamp({required this.part, required this.isShown, required this.onTap});

  final _Part part;
  final bool isShown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool burns = part.waits;

    return Semantics(
      button: true,
      expanded: isShown,
      hint: getTranslated(
          burns ? 'platform_admin_lamp_on' : 'platform_admin_lamp_off',
          context),
      child: InkWell(
        onTap: () {
          LavkooHaptics.selection();
          onTap();
        },
        borderRadius: BorderRadius.circular(LavkooShape.photo),
        child: Column(children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: burns ? null : palette.fill,
              gradient:
                  burns ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
              border: Border.all(
                  color: burns ? palette.accent : palette.strongBorder),
              boxShadow: <BoxShadow>[
                if (burns)
                  BoxShadow(
                      color: LavkooLight.sandLamp[1].withValues(alpha: .7),
                      blurRadius: 18),
              ],
            ),
            child: Icon(part.icon,
                size: 23, color:
                    burns ? LavkooLight.onSandLamp : palette.mutedText),
          ),
          const SizedBox(height: 7),
          Text(part.name,
              textAlign: TextAlign.center,
              style: LavkooType.words(
                      13,
                      burns ? FontWeight.w800 : FontWeight.w500,
                      burns ? palette.text : palette.secondText)
                  .copyWith(height: 1.3)),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: LavkooMotion.of(context).duration,
            curve: LavkooMotion.curve,
            width: isShown ? 26 : 0,
            height: 3,
            decoration: BoxDecoration(
                color: palette.accent, borderRadius: BorderRadius.circular(2)),
          ),
        ]),
      ),
    );
  }
}

/// The figures of one part under the board, each with what it counts.
class _Figures extends StatelessWidget {
  const _Figures({required this.part, required this.means});

  final _Part part;
  final Map<String, String> means;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
          border: Border(top: BorderSide(color: palette.border))),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(part.name,
                style: LavkooType.title
                    .copyWith(height: 1.4, color: palette.text)),
            for (final _Count count in part.counts) _figure(context, count),
            if (part.last != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(part.last!,
                    style: LavkooType.note
                        .copyWith(height: 1.5, color: palette.mutedText)),
              ),
          ]),
    );
  }

  Widget _figure(BuildContext context, _Count count) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? meaning = count.path == null
        ? null
        : PlatformAdminTexts.meaning(context, count.path!, means);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <
          Widget>[
        SizedBox(
          width: 54,
          child: LavkooFigureText(count.value.grouped,
              size: 27,
              weight: 300,
              color: count.waits ? palette.warning : palette.mutedText),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 5),
                Text(count.name,
                    style: LavkooType.words(
                            14.5,
                            count.waits ? FontWeight.w800 : FontWeight.w500,
                            palette.text)
                        .copyWith(height: 1.4)),
                if (meaning != null)
                  Text(meaning,
                      style: LavkooType.note
                          .copyWith(height: 1.5, color: palette.secondText)),
              ]),
        ),
      ]),
    );
  }
}
