import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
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
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_trends_stage.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_waiting_work.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The state of the markets the admin is allowed to see, over a window of days, counted by the server when the screen asked:
/// what was ordered and sold and how it went day by day, what waits for a hand, and a card for each market.
///
/// The market chosen here is the market of every screen of the shell. The figures
/// of one market are never added to another's, and what each sold is written in
/// its own currency.
class PlatformAdminOverviewScreen extends StatelessWidget {
  /// Opens the alerts of a market. Without it the alert counts of a card are only read.
  final ValueChanged<String>? onOpenAlerts;

  /// The days of the window. Without them, or with a server that does not tell them, the page begins with what waits.
  final PlatformAdminTrendsController? trends;

  /// Where the work that waits is done, for what the grant lets this person open.
  final Map<PlatformWork, VoidCallback> doors;

  const PlatformAdminOverviewScreen(
      {super.key, this.onOpenAlerts, this.trends, this.doors = const <PlatformWork, VoidCallback>{}});

  Future<void> _load(PlatformAdminController controller, {bool force = false}) => Future.wait<void>(<Future<void>>[
        controller.loadOverview(force: force),
        if (trends != null) trends!.load(force: force),
      ]);

  @override
  Widget build(BuildContext context) {
    final PlatformAdminController controller = context.watch<PlatformAdminController>();
    final PlatformOverviewModel? overview = controller.overview;
    final PlatformAdminFailure? failure = controller.overviewFailure;

    return RefreshIndicator(
      onRefresh: () => _load(controller, force: true),
      color: Theme.of(context).cardColor,
      backgroundColor: Theme.of(context).primaryColor,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (controller.isRestricted) ...[
            PlatformAdminNote(
                text: getTranslated('platform_admin_restricted_view', context)!, icon: Icons.visibility_outlined),
            const SizedBox(height: 14),
          ],
          PlatformMarketSelector(controller: controller, onChanged: () => _load(controller)),
          const SizedBox(height: 14),
          _WindowSelector(controller: controller, onChanged: () => _load(controller)),
          const SizedBox(height: 10),
          if (overview != null && controller.hasOverview) _provenance(overview),
          if (failure != null && controller.hasOverview) ...[
            const SizedBox(height: Dimensions.paddingSizeSmall),
            PlatformAdminFailureBanner(failure: failure),
          ],
          const SizedBox(height: 16),
          ..._body(context, controller, overview, failure),
        ],
      ),
    );
  }

  /// The days are told once: by the stage, where it is about the same ones.
  Widget _provenance(PlatformOverviewModel overview) => trends == null
      ? _Provenance(overview: overview)
      : ListenableBuilder(
          listenable: trends!,
          builder: (BuildContext context, _) => _Provenance(
            overview: overview,
            isWindowTold: trends!.isAwaited || (trends!.trends?.window.isSameAs(overview.window) ?? false),
          ),
        );

  List<Widget> _body(BuildContext context, PlatformAdminController controller, PlatformOverviewModel? overview,
      PlatformAdminFailure? failure) {
    if (overview != null && controller.hasOverview) {
      return _figures(context, controller, overview);
    }
    if (failure != null) {
      return [
        SizedBox(
          height: 320,
          child: PlatformAdminFailureView(
            failure: failure,
            onRetry: () => _load(controller, force: true),
            onBackToAllMarkets: () {
              controller.selectMarket(PlatformMarketCode.all);
              _load(controller);
            },
          ),
        ),
      ];
    }
    return [
      if (_hasStage) ...const [
        LavkooBonesWidget(of: LavkooBones.stage, height: _stageHeight, padding: EdgeInsets.zero),
        SizedBox(height: _between),
      ],
      if (doors.isNotEmpty) ...const [
        LavkooBonesWidget(height: LavkooWaitingWidget.height, padding: EdgeInsets.zero),
        SizedBox(height: _between),
      ],
      const LavkooBonesWidget(height: 360, padding: EdgeInsets.zero),
    ];
  }

  bool get _hasStage => trends != null && (trends!.isAwaited || trends!.trends != null);

  static const double _between = 14;
  static const double _stageHeight = 330;

  List<Widget> _figures(BuildContext context, PlatformAdminController controller, PlatformOverviewModel overview) {
    if (overview.markets.isEmpty) {
      return [
        PlatformAdminEmpty(text: getTranslated('platform_admin_no_markets', context)!),
      ];
    }

    return [
      if (trends != null)
        ListenableBuilder(
            listenable: trends!, builder: (BuildContext context, _) => _stage(context, controller, overview)),
      if (doors.isNotEmpty) ...[
        PlatformWaitingWork(overview: overview, doors: doors),
        const SizedBox(height: _between),
      ],
      if (trends != null)
        ListenableBuilder(
            listenable: trends!, builder: (BuildContext context, _) => _marketByMarket(context, controller, overview)),
      for (final PlatformMarketOverview market in overview.markets) ...[
        PlatformMarketCard(
          overview: market,
          market: controller.marketInfo(market.market),
          onOpenAlerts: _alertsOpener(controller, market),
        ),
        const SizedBox(height: _between),
      ],
      if (overview.unattributed != null) PlatformUnattributedCard(unattributed: overview.unattributed!),
      const SizedBox(height: Dimensions.paddingSizeLarge),
    ];
  }

  Widget _stage(BuildContext context, PlatformAdminController controller, PlatformOverviewModel overview) {
    if (!_hasStage) return const SizedBox.shrink();

    final PlatformTrends? read = trends!.trends;
    final String market = controller.market;
    return Padding(
      padding: const EdgeInsets.only(bottom: _between),
      child: read == null
          ? const LavkooBonesWidget(of: LavkooBones.stage, height: _stageHeight, padding: EdgeInsets.zero)
          : PlatformTrendsStage(
              trends: read,
              market: read.marketOf(market),
              homeCurrency: overview.marketOf(market)?.storefrontCurrency),
    );
  }

  /// The markets beside each other, where there is more than one to compare.
  Widget _marketByMarket(
      BuildContext context, PlatformAdminController controller, PlatformOverviewModel overview) {
    final List<PlatformMarketTrend> markets = trends!.trends?.markets ?? const <PlatformMarketTrend>[];
    if (markets.length < 2) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 24),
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
  VoidCallback? _alertsOpener(PlatformAdminController controller, PlatformMarketOverview market) {
    final ValueChanged<String>? open = onOpenAlerts;
    if (open == null || market.alerts.total == 0 || !controller.canOpenMarket(market.market)) return null;

    return () => open(market.market);
  }
}

/// All markets, or one of the markets the server lists for this admin. It is the
/// same choice on every screen that has one, so it is made once and kept. However
/// many markets there are, it stays one row and leaves the screen to the figures.
class PlatformMarketSelector extends StatelessWidget {
  final PlatformAdminController controller;

  /// What the screen asks for again once the choice has been made.
  final VoidCallback onChanged;

  const PlatformMarketSelector({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return LavkooChoicesWidget<String>(
      padding: EdgeInsets.zero,
      clipBehavior: Clip.none,
      chosen: controller.market,
      choices: {
        PlatformMarketCode.all: PlatformAdminTexts.allMarkets(context, restricted: controller.isRestricted),
        for (final String code in controller.marketCodes) code: PlatformAdminTexts.marketName(context, code),
      },
      onChosen: (String market) {
        controller.selectMarket(market);
        onChanged();
      },
    );
  }
}

class _WindowSelector extends StatelessWidget {
  final PlatformAdminController controller;
  final VoidCallback onChanged;

  const _WindowSelector({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return LavkooSegmentsWidget<int>(
      // Until the choice is made the server counts its own window, and the one that
      // matches what it says it counted is lit. Where it counted another, none is.
      chosen: controller.windowDays ?? controller.overview?.window?.days,
      segments: {
        for (final int days in PlatformWindows.choices) days: PlatformAdminTexts.windowLabel(context, days),
      },
      onChosen: (int days) {
        controller.selectWindow(days);
        onChanged();
      },
    );
  }
}

/// What the figures are about and how old they are: the days they count, and when.
class _Provenance extends StatelessWidget {
  final PlatformOverviewModel overview;
  final bool isWindowTold;

  const _Provenance({required this.overview, this.isWindowTold = false});

  @override
  Widget build(BuildContext context) {
    final PlatformWindowModel? window = overview.window;
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle style = LavkooType.note.copyWith(height: 1.5, color: palette.mutedText);
    final bool isSaved = overview.freshness.cached;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (window != null && !isWindowTold) Text(PlatformAdminTexts.windowSummary(context, window), style: style),
      if (window != null && window.clamped) Text(getTranslated('platform_admin_window_cut', context)!, style: style),
      Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
          Icon(isSaved ? Icons.circle_outlined : Icons.circle,
              size: 9, color: isSaved ? palette.mutedText : palette.successMark),
          Text(PlatformAdminTexts.howCounted(context, overview.freshness),
              style: LavkooType.label.copyWith(color: palette.secondText)),
        ]),
        if (overview.generatedAt != null)
          Text(PlatformAdminTexts.updatedAt(context, overview.generatedAt!), style: style),
      ]),
    ]);
  }
}
