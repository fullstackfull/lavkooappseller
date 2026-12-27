import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/seller_center_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/status_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/tier_badge_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The full performance scorecard — the same metrics and health tier the
/// admin sees, so the seller always knows where they stand and why.
class ScorecardScreen extends StatefulWidget {
  const ScorecardScreen({super.key});

  @override
  State<ScorecardScreen> createState() => _ScorecardScreenState();
}

class _ScorecardScreenState extends State<ScorecardScreen> {
  @override
  void initState() {
    if (Provider.of<SellerCenterController>(context, listen: false).overview == null) {
      Provider.of<SellerCenterController>(context, listen: false).getSellerCenterOverview();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('seller_center', context)),
      body: RefreshIndicator(
        onRefresh: () {
          final SellerCenterController sellerCenter = Provider.of<SellerCenterController>(context, listen: false);

          // First load (or a failed one) needs the whole overview; after that a pull only refreshes the
          // performance metrics.
          return sellerCenter.overview == null
              ? sellerCenter.getSellerCenterOverview()
              : sellerCenter.getScorecard();
        },
        child: Consumer<SellerCenterController>(builder: (context, sellerCenter, _) {
          final ScorecardModel? scorecard = sellerCenter.scorecard;

          if (scorecard == null) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [LavkooUnreadWidget(
                why: sellerCenter.whyNotRead('overview'),
                again: sellerCenter.getSellerCenterOverview,
                waiting: const LavkooBonesWidget(height: 120, count: 5, padding: EdgeInsets.all(16)),
              )],
            );
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: _parts(context, sellerCenter, scorecard),
          );
        }),
      ),
    );
  }

  List<Widget> _parts(BuildContext context, SellerCenterController sellerCenter, ScorecardModel scorecard) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return [
      LavkooNightPanelWidget(
        margin: const EdgeInsets.only(bottom: 12),
        child: LavkooMainFigureWidget(
          name: getTranslated('performance', context)!,
          value: getTranslated('tier_${scorecard.tier}', context) ?? scorecard.tier,
          note: getTranslated('performance_note', context),
          trailing: Builder(
            builder: (BuildContext context) => Icon(Icons.monitor_heart_outlined,
                size: 28, color: TierBadgeWidget.tierColor(context, scorecard.tier)),
          ),
        ),
      ).animateSectionEntrance(index: 0),
      LavkooFiguresWidget(figures: [
        LavkooFigure(
            name: getTranslated('total_orders', context)!,
            value: '${scorecard.ordersTotal}',
            icon: Icons.receipt_long_outlined),
        LavkooFigure(
            name: getTranslated('rating', context)!,
            value: scorecard.avgRating != null ? scorecard.avgRating!.toStringAsFixed(1) : '—',
            icon: Icons.star_outline_rounded),
        LavkooFigure(
            name: getTranslated('reviews', context)!,
            value: '${scorecard.reviewCount}',
            icon: Icons.rate_review_outlined),
      ]).animateSectionEntrance(index: 1),
      // The record a suspension would rest on, so a seller learns about a breach before somebody acts on it.
      if (scorecard.openBreaches.isNotEmpty)
        LavkooNoticeWidget(
          icon: Icons.warning_amber_rounded,
          title: getTranslated('lines_you_are_currently_over', context),
          color: palette.error,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final SlaBreachModel breach in scorecard.openBreaches)
              // The measurement beside the line it crossed. A breach without its threshold is an accusation;
              // with it, a task.
              Text('${getTranslated(breach.metric, context) ?? breach.metric}: '
                  '${_asMetric(breach.metric, breach.actualValue)}'
                  ' / ${_asMetric(breach.metric, breach.threshold)}'),
          ]),
        ).animateSectionEntrance(index: 2),
      LavkooGroupWidget(
        title: getTranslated('rates', context)!,
        child: Column(children: [
          // Fulfilment has no ceiling: it is the one rate a seller wants high.
          _RateRowWidget(
              title: 'fulfillment_rate', rate: scorecard.fulfillmentRate, color: palette.success),
          for (final (String metric, double rate) in <(String, double)>[
            ('cancellation_rate', scorecard.cancellationRate),
            ('return_rate', scorecard.returnRate),
            ('refund_rate', scorecard.refundRate),
          ])
            _RateRowWidget(
              title: metric,
              rate: rate,
              ceiling: scorecard.ceilingFor(metric),
              color: _riskColor(context, scorecard, metric, rate),
            ),
        ]),
      ).animateSectionEntrance(index: 3),
      _outcomes(context, scorecard).animateSectionEntrance(index: 4),
      LavkooRowsWidget(children: [
        LavkooRowWidget(
          icon: Icons.gavel_rounded,
          title: getTranslated('moderation_strikes', context)!,
          color: scorecard.moderationStrikes > 0 ? palette.error : null,
          trailing: Text('${scorecard.moderationStrikes}',
              style: robotoBold.copyWith(
                  fontSize: 16, color: scorecard.moderationStrikes > 0 ? palette.error : palette.text)),
        ),
        LavkooRowWidget(
          icon: Icons.verified_user_outlined,
          title: getTranslated('verification', context)!,
          trailing: StatusPillWidget(
              status: sellerCenter.overview?.verificationStatus ?? scorecard.kycStatus ?? 'unverified'),
        ),
      ]).animateSectionEntrance(index: 5),
    ];
  }

  /// What became of the orders, as one whole and its parts.
  Widget _outcomes(BuildContext context, ScorecardModel scorecard) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<(String, int, Color)> outcomes = [
      ('delivered', scorecard.delivered, palette.success),
      ('canceled', scorecard.canceled, palette.error),
      ('returned', scorecard.returned, palette.warning),
      ('failed', scorecard.failed, palette.mutedText),
    ];

    return LavkooGroupWidget(
      title: getTranslated('what_became_of_your_orders', context)!,
      child: Column(children: [
        LavkooSplitBarWidget(parts: [for (final (_, int amount, Color color) in outcomes) (amount, color)]),
        const SizedBox(height: 10),
        for (final (String name, int amount, Color color) in outcomes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(getTranslated(name, context)!,
                    style: robotoRegular.copyWith(fontSize: 14, color: palette.text)),
              ),
              Text('$amount', style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
            ]),
          ),
      ]),
    );
  }

  /// Colour a rate against the marketplace's published ceiling, never against a number written into this
  /// screen: with no published ceiling the rate is drawn plainly.
  Color _riskColor(BuildContext context, ScorecardModel scorecard, String metric, double rate) {
    final LavkooPalette palette = LavkooPalette.of(context);

    // The server's own verdict wins where it has one. It evaluates on the same metrics but with the rounding
    // and the grace the policy actually applies, so a client that recomputed the comparison could disagree
    // with the breach the platform just opened.
    if (scorecard.isOverTheLine(metric)) return palette.error;

    final double? ceiling = scorecard.ceilingFor(metric);
    if (ceiling == null || ceiling <= 0) return palette.success;
    if (rate > ceiling) return palette.error;

    // Approaching is worth a warning: the point of showing the line is that a seller can stop short of it.
    return rate >= ceiling * .8 ? palette.warning : palette.success;
  }

  /// A metric in the units it is actually in: every SLA line but one is a rate; the rating is a rating.
  String _asMetric(String metric, double value) =>
      metric.endsWith('_rating') ? value.toStringAsFixed(2) : '${(value * 100).toStringAsFixed(1)}%';
}

class _RateRowWidget extends StatelessWidget {
  final String title;
  final double rate;
  final Color color;

  /// The marketplace's published limit, or null when it has not published one.
  final double? ceiling;
  const _RateRowWidget({required this.title, required this.rate, required this.color, this.ceiling});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(getTranslated(title, context)!,
                style: robotoRegular.copyWith(fontSize: 14.5, color: palette.text)),
          ),
          // The ceiling in words, because the bar alone cannot say where the line is.
          if (ceiling != null && ceiling! > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Text('${getTranslated('ceiling_is', context)} ${(ceiling! * 100).toStringAsFixed(1)}%',
                  style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
            ),
          Text('${(rate * 100).toStringAsFixed(1)}%', style: robotoBold.copyWith(fontSize: 15.5, color: color)),
        ]),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            // Scaled to the ceiling rather than to 100%, so a bar that looks full means "at the line".
            value: _fill(),
            minHeight: 8,
            backgroundColor: palette.surfaceAlt,
            color: color,
          ),
        ),
      ]),
    );
  }

  double _fill() =>
      (ceiling == null || ceiling! <= 0 ? rate : rate / ceiling!).clamp(0, 1).toDouble();
}
