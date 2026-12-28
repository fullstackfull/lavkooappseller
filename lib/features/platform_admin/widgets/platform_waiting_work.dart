import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_waiting_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Work that waits in the markets in view. The overview only counts it; the shell opens the place where it is done.
enum PlatformWork {
  alerts,
  criticalAlerts,
  warnings,
  fulfilment,
  refunds,
  soldOut;

  String words(BuildContext context) => switch (this) {
        PlatformWork.alerts =>
          getTranslated('platform_admin_alerts_waiting', context)!,
        PlatformWork.criticalAlerts =>
          getTranslated('platform_admin_severity_critical', context)!,
        PlatformWork.warnings =>
          getTranslated('platform_admin_severity_warning', context)!,
        PlatformWork.fulfilment =>
          getTranslated('platform_admin_pending_fulfilment', context)!,
        PlatformWork.refunds =>
          getTranslated('platform_admin_refund_requests_pending', context)!,
        PlatformWork.soldOut =>
          getTranslated('platform_admin_stock_zero', context)!,
      };
}

/// What waits for whoever watches over the markets, the first of it lit.
///
/// Of one market it is everything that can be done there. Over several it is their alerts alone, because no other figure of
/// one market is ever added to another's.
class PlatformWaitingWork extends StatelessWidget {
  const PlatformWaitingWork(
      {super.key, required this.overview, required this.doors});

  final PlatformOverviewModel overview;

  /// How the work is opened, for what the grant lets this person open.
  final Map<PlatformWork, VoidCallback> doors;

  int _count(PlatformAlertCounts counts, PlatformWork work) => switch (work) {
        PlatformWork.criticalAlerts => counts.critical,
        PlatformWork.warnings => counts.warning,
        _ => counts.total,
      };

  Map<PlatformWork, int> get _counts {
    final PlatformMarketOverview? only = overview.markets.singleOrNull;
    if (only != null) {
      return <PlatformWork, int>{
        PlatformWork.alerts: only.alerts.total,
        PlatformWork.fulfilment: only.figures.pendingFulfilment,
        PlatformWork.refunds: only.figures.refundRequestsPending,
        PlatformWork.soldOut: only.figures.stockZero,
      };
    }

    return <PlatformWork, int>{
      for (final PlatformWork work in <PlatformWork>[
        PlatformWork.alerts,
        PlatformWork.criticalAlerts,
        PlatformWork.warnings,
      ])
        work: overview.markets.fold(
            0,
            (int sum, PlatformMarketOverview market) =>
                sum + _count(market.alerts, work)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final Map<PlatformWork, int> counts = _counts
      ..removeWhere((PlatformWork work, int count) => !doors.containsKey(work));
    if (counts.isEmpty) return const SizedBox.shrink();

    final List<PlatformWork> waiting = <PlatformWork>[
      ...counts.keys.where((PlatformWork work) => counts[work]! > 0),
      ...counts.keys.where((PlatformWork work) => counts[work] == 0),
    ];
    final PlatformWork first = waiting.first;
    if (counts[first] == 0) {
      return LavkooNothingWaitsWidget(
          margin: EdgeInsets.zero,
          words: getTranslated('platform_admin_nothing_waits', context)!);
    }

    return LavkooWaitingWidget(
      margin: EdgeInsets.zero,
      figure: '${counts[first]}',
      words: first.words(context),
      onTap: doors[first]!,
      after: <LavkooCountPillWidget>[
        for (final PlatformWork work in waiting.skip(1).take(2))
          LavkooCountPillWidget(
            figure: '${counts[work]}',
            words: work.words(context),
            color: counts[work]! > 0 ? LavkooPalette.of(context).warning : null,
            onTap: doors[work],
          ),
      ],
    );
  }
}
