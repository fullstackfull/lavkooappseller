import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_waiting_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_trends_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_rows.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_selector.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_trends_stage.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_waiting_work.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The street of the markets the admin is allowed to see: its doors, what waits for a hand today, what was ordered and sold day
/// by day, the markets beside each other, and a shop for each.
///
/// The market chosen here is the market of every screen of the shell. The figures of one market are never added to another's,
/// and what each sold is written in its own currency.
class PlatformAdminOverviewScreen extends StatelessWidget {
  /// Opens the alerts of a market. Without it the alert counts of a card are only read.
  final ValueChanged<String>? onOpenAlerts;

  /// The days of the window. Without them, or with a server that does not tell them, the page begins with what waits.
  final PlatformAdminTrendsController? trends;

  /// Where the work that waits is done, for what the grant lets this person open.
  final Map<PlatformWork, VoidCallback> doors;

  const PlatformAdminOverviewScreen(
      {super.key,
      this.onOpenAlerts,
      this.trends,
      this.doors = const <PlatformWork, VoidCallback>{}});

  static const double _between = 18;
  static const double _stageHeight = 330;

  Future<void> _load(PlatformAdminController controller,
          {bool force = false}) =>
      Future.wait<void>(<Future<void>>[
        controller.loadOverview(force: force),
        if (trends != null) trends!.load(force: force),
      ]);

  @override
  Widget build(BuildContext context) {
    final PlatformAdminController controller =
        context.watch<PlatformAdminController>();
    final PlatformOverviewModel? overview =
        controller.hasOverview ? controller.overview : null;
    final PlatformAdminFailure? failure = controller.overviewFailure;
    final LavkooPalette palette = LavkooPalette.of(context);

    return RefreshIndicator(
      onRefresh: () => _load(controller, force: true),
      color: palette.onPrimary,
      backgroundColor: palette.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        children: <Widget>[
          PlatformMarketSelector(
              controller: controller, onChanged: () => _load(controller)),
          const SizedBox(height: 14),
          if (controller.isRestricted) ...<Widget>[
            PlatformAdminNote(
                text: getTranslated('platform_admin_restricted_view', context)!,
                icon: Icons.visibility_outlined),
            const SizedBox(height: 14),
          ],
          if (failure != null && overview != null) ...<Widget>[
            PlatformAdminFailureBanner(failure: failure),
            const SizedBox(height: 14),
          ],
          if (doors.isNotEmpty && failure == null || overview != null)
            _waiting(overview),
          _WindowSelector(
              controller: controller, onChanged: () => _load(controller)),
          const SizedBox(height: 12),
          if (overview != null) ...<Widget>[
            _provenance(overview),
            const SizedBox(height: 14),
            ..._figures(context, controller, overview),
          ] else if (failure != null)
            _unread(controller, failure)
          else
            ..._bones(),
        ],
      ),
    );
  }

  /// What waits comes first, whatever the page goes on to tell.
  Widget _waiting(PlatformOverviewModel? overview) {
    if (doors.isEmpty || (overview?.markets.isEmpty ?? false)) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: _between),
      child: overview == null
          ? const LavkooBonesWidget(
              height: LavkooWaitingWidget.height, padding: EdgeInsets.zero)
          : PlatformWaitingWork(overview: overview, doors: doors),
    );
  }

  /// The days are told once: by the stage, where it is about the same ones.
  Widget _provenance(PlatformOverviewModel overview) => trends == null
      ? _Provenance(overview: overview)
      : ListenableBuilder(
          listenable: trends!,
          builder: (BuildContext context, _) => _Provenance(
            overview: overview,
            isWindowTold: trends!.isAwaited ||
                (trends!.trends?.window.isSameAs(overview.window) ?? false),
          ),
        );

  Widget _unread(
          PlatformAdminController controller, PlatformAdminFailure failure) =>
      SizedBox(
        height: 340,
        child: PlatformAdminFailureView(
          failure: failure,
          onRetry: () => _load(controller, force: true),
          onBackToAllMarkets: () {
            controller.selectMarket(PlatformMarketCode.all);
            _load(controller);
          },
        ),
      );

  List<Widget> _bones() => <Widget>[
        if (_hasStage) ...const <Widget>[
          LavkooBonesWidget(
              of: LavkooBones.stage,
              height: _stageHeight,
              padding: EdgeInsets.zero),
          SizedBox(height: _between),
        ],
        const LavkooBonesWidget(height: 360, padding: EdgeInsets.zero),
      ];

  bool get _hasStage =>
      trends != null && (trends!.isAwaited || trends!.trends != null);

  List<Widget> _figures(BuildContext context,
      PlatformAdminController controller, PlatformOverviewModel overview) {
    if (overview.markets.isEmpty) {
      return <Widget>[
        PlatformAdminEmpty(
            scene: LavkooScene.door,
            text: getTranslated('platform_admin_no_markets', context)!),
      ];
    }

    return <Widget>[
      if (trends != null)
        ListenableBuilder(
            listenable: trends!,
            builder: (BuildContext context, _) =>
                _stage(context, controller, overview)),
      if (trends != null)
        ListenableBuilder(
            listenable: trends!,
            builder: (BuildContext context, _) =>
                _marketByMarket(context, controller, overview)),
      for (final PlatformMarketOverview market
          in overview.markets) ...<Widget>[
        PlatformMarketCard(
          overview: market,
          market: controller.marketInfo(market.market),
          onOpenAlerts: _alertsOpener(controller, market),
        ),
        const SizedBox(height: _between),
      ],
      if (overview.unattributed != null)
        PlatformUnattributedCard(unattributed: overview.unattributed!),
      const SizedBox(height: 24),
    ];
  }

  Widget _stage(BuildContext context, PlatformAdminController controller,
      PlatformOverviewModel overview) {
    if (!_hasStage) return const SizedBox.shrink();

    final PlatformTrends? read = trends!.trends;
    final String market = controller.market;
    return Padding(
      padding: const EdgeInsets.only(bottom: _between),
      child: read == null
          ? const LavkooBonesWidget(
              of: LavkooBones.stage,
              height: _stageHeight,
              padding: EdgeInsets.zero)
          : PlatformTrendsStage(
              trends: read,
              market: read.marketOf(market),
              homeCurrency: overview.marketOf(market)?.storefrontCurrency),
    );
  }

  /// The markets beside each other, where there is more than one to compare.
  Widget _marketByMarket(BuildContext context,
      PlatformAdminController controller, PlatformOverviewModel overview) {
    final List<PlatformMarketTrend> markets =
        trends!.trends?.markets ?? const <PlatformMarketTrend>[];
    if (markets.length < 2) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 26),
      child: PlatformMarketRows(
        markets: markets,
        isOpen: (String market) => overview.marketOf(market)?.active ?? false,
        onChosen: (String market) {
          controller.selectMarket(market);
          _load(controller);
        },
      ),
    );
  }

  /// Alerts can be opened from a card that has some, for a market the viewer may see.
  VoidCallback? _alertsOpener(
      PlatformAdminController controller, PlatformMarketOverview market) {
    final ValueChanged<String>? open = onOpenAlerts;
    if (open == null ||
        market.alerts.total == 0 ||
        !controller.canOpenMarket(market.market)) {
      return null;
    }

    return () => open(market.market);
  }
}

class _WindowSelector extends StatelessWidget {
  final PlatformAdminController controller;
  final VoidCallback onChanged;

  const _WindowSelector({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) => LavkooSegmentsWidget<int>(
        // Until the choice is made the server counts its own window, and the one that matches what it says it counted is lit.
        // Where it counted another, none is.
        chosen: controller.windowDays ?? controller.overview?.window?.days,
        segments: <int, String>{
          for (final int days in PlatformWindows.choices)
            days: PlatformAdminTexts.windowLabel(context, days),
        },
        onChosen: (int days) {
          controller.selectWindow(days);
          onChanged();
        },
      );
}

/// What the figures are about and how old they are: the days they count, and when.
class _Provenance extends StatelessWidget {
  final PlatformOverviewModel overview;
  final bool isWindowTold;

  const _Provenance({required this.overview, this.isWindowTold = false});

  @override
  Widget build(BuildContext context) {
    final PlatformWindowModel? window = overview.window;
    final TextStyle style = LavkooType.note
        .copyWith(height: 1.5, color: LavkooPalette.of(context).mutedText);
    final bool isSaved = overview.freshness.cached;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (window != null && !isWindowTold)
            Text(PlatformAdminTexts.windowSummary(context, window),
                style: style),
          if (window != null && window.clamped)
            Text(getTranslated('platform_admin_window_cut', context)!,
                style: style),
          PlatformAgeWidget(
              at: overview.generatedAt, isLive: !isSaved, isSaved: isSaved),
        ]);
  }
}
