import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/action_center_widgets.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';

/// One issue in the tower, with what can be done about it.
///
/// Carries two things the Action Center's card does not: how many records it is
/// about, and whether the platform promoted it because nobody answered. A
/// severity that changed on its own has to say so, or a seller sees a problem
/// they remember as medium sitting under "critical" with no explanation.
class IssueCardWidget extends StatelessWidget {
  final IssueModel issue;
  final bool isUpdating;
  final VoidCallback? onTap;
  final ValueChanged<String>? onStatus;

  const IssueCardWidget({
    super.key,
    required this.issue,
    this.isUpdating = false,
    this.onTap,
    this.onStatus,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color color = InsightSeverity.color(context, issue.severity);

    return LavkooCardWidget(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsetsDirectional.fromSTEB(14, 12, onStatus == null ? 14 : 2, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SeverityMarkWidget(severity: issue.severity),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated(issue.title, context) ?? issue.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
            if (issue.body?.isNotEmpty ?? false)
              Text(issue.body!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: 13.5, height: 1.5, color: palette.mutedText)),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: [
              // The number that turns "1 issue" into something actionable.
              if (issue.affectedCount > 1)
                LavkooPillWidget(
                    text: '${getTranslated('affected', context)}: ${issue.affectedCount}', color: color),
              if (issue.impact != null && issue.impact! > 0)
                LavkooPillWidget(
                    text: issue.impactCurrency == null
                        ? PriceConverter.convertPrice(context, issue.impact)
                        : '${issue.impactCurrency} ${PriceConverter.amountOfCurrency(context, issue.impact!, issue.impactCurrency!)}',
                    color: color),
              if (issue.dueAt != null)
                LavkooPillWidget(
                  text: issue.isOverdue
                      ? getTranslated('overdue', context)!
                      : '${getTranslated('due', context)} ${DayNames.day(context, issue.dueAt)}',
                  color: issue.isOverdue ? palette.error : palette.mutedText,
                ),
              // Promoted because nobody answered it, said plainly.
              if (issue.wasEscalated)
                LavkooPillWidget(text: getTranslated('escalated', context)!, color: palette.warning),
              if (issue.status != 'open')
                LavkooPillWidget(
                    text: getTranslated('issue_status_${issue.status}', context) ?? issue.status,
                    color: palette.primary),
            ]),
          ]),
        ),
        if (onStatus != null)
          isUpdating
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : PopupMenuButton<String>(
                  onSelected: onStatus,
                  tooltip: getTranslated('update_status', context),
                  icon: Icon(Icons.more_vert_rounded, size: 21, color: palette.mutedText),
                  itemBuilder: (context) => [
                    // Only what a seller may set. Resolution is the detector's to declare, and
                    // offering it here would make the list a matter of opinion.
                    for (final String status in ['acknowledged', 'in_progress', 'waiting', 'open'])
                      PopupMenuItem<String>(
                        value: status,
                        child: Text(getTranslated('issue_status_$status', context) ?? status),
                      ),
                  ],
                ),
      ]),
    );
  }
}

/// What the day has brought so far, beside the day before it.
///
/// A change against a day with nothing in it is not written at all, because the
/// server sends null there and inventing one on the client would undo the point
/// of it being null.
class TowerDayWidget extends StatelessWidget {
  final DailyBriefingModel briefing;
  const TowerDayWidget({super.key, required this.briefing});

  @override
  Widget build(BuildContext context) {
    return LavkooNightPanelWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooMainFigureWidget(
            name: getTranslated('revenue_today', context)!,
            value: _sold(context),
            trailing: _change(context, briefing.revenueChange),
          ),
          Divider(height: 28, color: palette.border),
          Row(children: [
            Expanded(
              child: Text(getTranslated('orders_today', context)!,
                  style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText)),
            ),
            if (_change(context, briefing.ordersChange) case final Widget change) ...[
              change,
              const SizedBox(width: 10),
            ],
            Text('${briefing.orders}', style: robotoBold.copyWith(fontSize: 20, color: palette.text)),
          ]),
        ]);
      }),
    );
  }

  /// What was sold today: one amount, or one for each currency where the server does not add them.
  String _sold(BuildContext context) {
    final double? revenue = briefing.revenue;
    if (revenue != null) return PriceConverter.convertPrice(context, revenue);

    return briefing.revenueByCurrency
        .map((CurrencyFiguresModel sold) =>
            PriceConverter.amountOfBalance(context, sold['revenue'] ?? 0, <String>[sold.currencyCode]))
        .join('\n');
  }

  Widget? _change(BuildContext context, double? percent) {
    if (percent == null) return null;
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPillWidget(
      about: getTranslated('beside_yesterday', context),
      text: '\u2066${percent > 0 ? '+' : ''}${percent.toStringAsFixed(percent.abs() < 10 ? 1 : 0)}%\u2069',
      color: percent == 0 ? palette.mutedText : (percent > 0 ? palette.success : palette.error),
    );
  }
}

/// What waits for the seller, in numbers that were counted.
class TowerWaitingWidget extends StatelessWidget {
  final DailyBriefingModel briefing;
  const TowerWaitingWidget({super.key, required this.briefing});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LavkooRowsWidget(title: getTranslated('waiting_for_you', context), children: [
        for (final (String name, int count, IconData icon, Color color) in <(String, int, IconData, Color)>[
          ('awaiting_shipment', briefing.awaitingShipment, Icons.local_shipping_outlined, palette.primary),
          ('sla_at_risk', briefing.slaAtRisk, Icons.timer_outlined, palette.error),
          ('returns_to_answer', briefing.returnsToAnswer, Icons.assignment_return_outlined, palette.primary),
          ('low_stock_products', briefing.lowStockProducts, Icons.inventory_2_outlined, palette.primary),
        ])
          LavkooRowWidget(
            icon: icon,
            title: getTranslated(name, context)!,
            trailing: Text('$count',
                style: robotoBold.copyWith(fontSize: 17, color: count > 0 ? color : palette.mutedText)),
          ),
        LavkooRowWidget(
          icon: Icons.account_balance_wallet_outlined,
          title: getTranslated('withdrawable_balance', context)!,
          // A dash where the server refused to add two currencies, and the reason under it: a zero here is a
          // figure a seller acts on (K-04.2).
          trailing: Text(
              briefing.withdrawable == null ? '—' : PriceConverter.convertPrice(context, briefing.withdrawable),
              style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
        ),
      ]),
      if (briefing.totalsRefused)
        LavkooNoticeWidget(
          icon: Icons.info_outline_rounded,
          color: palette.error,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(getTranslated(briefing.totalsRefusedBecause!, context) ?? briefing.totalsRefusedBecause!),
            for (final CurrencyFiguresModel group in briefing.balanceByCurrency)
              LavkooFactWidget(
                name: group.currencyCode,
                value: group['withdrawable'] == null
                    ? '—'
                    : PriceConverter.amountOfCurrency(context, group['withdrawable']!, group.currencyCode),
              ),
          ]),
        ),
    ]);
  }
}

/// How each domain is doing, at a glance.
class DomainHealthWidget extends StatelessWidget {
  final List<DomainHealthModel> health;
  const DomainHealthWidget({super.key, required this.health});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooRowsWidget(title: getTranslated('system_health', context), children: [
      for (final DomainHealthModel domain in health)
        LavkooRowWidget(
          leading: SizedBox(
            width: 24,
            child: Icon(
              switch (domain.state) {
                'critical' => Icons.error_outline_rounded,
                'degraded' || 'watch' => Icons.warning_amber_rounded,
                _ => Icons.check_circle_outline_rounded,
              },
              size: 21,
              color: switch (domain.state) {
                'critical' => palette.error,
                'degraded' || 'watch' => palette.warning,
                _ => palette.success,
              },
            ),
          ),
          title: getTranslated('domain_${domain.domain}', context) ?? domain.domain,
          trailing: domain.open > 0
              ? Text('${getTranslated('open_issues', context)}: ${domain.open}',
                  style: robotoMedium.copyWith(fontSize: 13.5, color: palette.mutedText))
              : null,
        ),
    ]);
  }
}
