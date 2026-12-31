import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/seller_center_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/rate_tubes_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/standing_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/status_pill_widget.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The full performance scorecard — the same metrics and health tier the
/// admin sees, so the seller always knows where they stand and why.
/// How the shop stands with the marketplace: its standing as a stamp, how many of its orders it fulfils,
/// and the rates that have to stay under a line.
class ScorecardScreen extends StatefulWidget {
  const ScorecardScreen({super.key});

  @override
  State<ScorecardScreen> createState() => _ScorecardScreenState();
}

class _ScorecardScreenState extends State<ScorecardScreen> {
  @override
  void initState() {
    final SellerCenterController sellerCenter =
        context.read<SellerCenterController>();
    if (sellerCenter.overview == null) sellerCenter.getSellerCenterOverview();
    super.initState();
  }

  /// First load (or a failed one) needs the whole overview; after that a pull only refreshes the
  /// performance metrics.
  Future<void> _readAgain() {
    final SellerCenterController sellerCenter =
        context.read<SellerCenterController>();

    return sellerCenter.overview == null
        ? sellerCenter.getSellerCenterOverview()
        : sellerCenter.getScorecard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('seller_center', context)),
      body: RefreshIndicator(
        onRefresh: _readAgain,
        child: Consumer<SellerCenterController>(builder:
            (BuildContext context, SellerCenterController sellerCenter, _) {
          final ScorecardModel? scorecard = sellerCenter.scorecard;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 6, bottom: 32),
            children: scorecard == null
                ? <Widget>[
                    LavkooUnreadWidget(
                      why: sellerCenter.whyNotRead('overview'),
                      again: sellerCenter.getSellerCenterOverview,
                      waiting: const Column(children: <Widget>[
                        LavkooBonesWidget(of: LavkooBones.stage, height: 300),
                        LavkooBonesWidget(of: LavkooBones.niches, height: 200),
                        LavkooBonesWidget(of: LavkooBones.row, count: 3),
                      ]),
                    )
                  ]
                : _parts(context, sellerCenter, scorecard),
          );
        }),
      ),
    );
  }

  List<Widget> _parts(BuildContext context, SellerCenterController sellerCenter,
      ScorecardModel scorecard) {
    return <Widget>[
      StandingStageWidget(
          scorecard: scorecard,
          fulfilled: _asMetric('fulfillment_rate', scorecard.fulfillmentRate)),
      if (scorecard.openBreaches.isNotEmpty) _breaches(context, scorecard),
      LavkooSectionTitleWidget(title: getTranslated('rates', context)!),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: RateTubesWidget(rates: <LimitedRate>[
          for (final (String metric, double rate) in <(String, double)>[
            ('cancellation_rate', scorecard.cancellationRate),
            ('return_rate', scorecard.returnRate),
            ('refund_rate', scorecard.refundRate),
          ])
            _limited(context, scorecard, metric, rate),
        ]),
      ),
      LavkooSectionTitleWidget(
          title: getTranslated('what_became_of_your_orders', context)!,
          padding: const EdgeInsets.fromLTRB(20, 34, 20, 12)),
      _outcomes(context, scorecard),
      const SizedBox(height: 28),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: _record(context, sellerCenter, scorecard),
      ),
    ];
  }

  LimitedRate _limited(BuildContext context, ScorecardModel scorecard,
      String metric, double rate) {
    final double? ceiling = scorecard.ceilingFor(metric);

    return LimitedRate(
      name: metric,
      rate: rate,
      written: _asMetric(metric, rate),
      color: _riskColor(context, scorecard, metric, rate),
      isOver: scorecard.isOverTheLine(metric),
      ceiling: ceiling,
      ceilingWritten:
          (ceiling ?? 0) > 0 ? _asMetric(metric, ceiling!) : null,
    );
  }

  /// The record a suspension would rest on, so a seller learns about a breach before somebody acts on it.
  /// The measurement stands beside the line it crossed: without its threshold a breach is an accusation,
  /// with it a task.
  Widget _breaches(BuildContext context, ScorecardModel scorecard) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNoticeWidget(
      icon: Icons.warning_amber_rounded,
      title: getTranslated('lines_you_are_currently_over', context),
      color: palette.error,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child:
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        for (final SlaBreachModel breach in scorecard.openBreaches)
          LavkooFairLineWidget(
            words: Text(getTranslated(breach.metric, context) ?? breach.metric),
            figure: Text(
                lavkooApart(
                    '${_asMetric(breach.metric, breach.actualValue)} / ${_asMetric(breach.metric, breach.threshold)}'),
                style: LavkooType.figure(16,
                    weight: 560, color: palette.error)),
          ),
      ]),
    );
  }

  /// What became of the orders, as one whole and its parts.
  Widget _outcomes(BuildContext context, ScorecardModel scorecard) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<(String, int, Color)> outcomes = <(String, int, Color)>[
      ('delivered', scorecard.delivered, palette.successMark),
      ('returned', scorecard.returned, palette.accent),
      ('canceled', scorecard.canceled, palette.errorMark),
      ('failed', scorecard.failed, palette.mutedText),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: <Widget>[
        LavkooSplitBarWidget(height: 26, parts: <(int, Color)>[
          for (final (_, int amount, Color color) in outcomes) (amount, color)
        ]),
        const SizedBox(height: 16),
        LavkooTwoInARowWidget(children: <Widget>[
          for (final (String name, int amount, Color color) in outcomes)
            MergeSemantics(
              child: Row(children: <Widget>[
                Container(
                    width: 11,
                    height: 11,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(getTranslated(name, context)!,
                      style: LavkooType.label.copyWith(color: palette.text)),
                ),
                LavkooFigureText(amount.grouped, size: 22, color: palette.text),
              ]),
            ),
        ]),
      ]),
    );
  }

  Widget _record(BuildContext context, SellerCenterController sellerCenter,
      ScorecardModel scorecard) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool hasStrikes = scorecard.moderationStrikes > 0;

    return LavkooRowsWidget(margin: EdgeInsets.zero, children: <Widget>[
      LavkooRowWidget(
        icon: Icons.gavel_rounded,
        title: getTranslated('moderation_strikes', context)!,
        color: hasStrikes ? palette.error : null,
        trailing: LavkooFigureText(scorecard.moderationStrikes.grouped,
            size: 22, color: hasStrikes ? palette.error : palette.text),
      ),
      LavkooRowWidget(
        icon: Icons.verified_user_outlined,
        title: getTranslated('verification', context)!,
        trailing: StatusPillWidget(
            status: sellerCenter.overview?.verificationStatus ??
                scorecard.kycStatus ??
                'unverified'),
      ),
    ]);
  }

  /// Colour a rate against the marketplace's published ceiling, never against a number written into this
  /// screen: with no published ceiling the rate is drawn plainly.
  Color _riskColor(BuildContext context, ScorecardModel scorecard,
      String metric, double rate) {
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

  /// A metric in the units it is actually in: every line but one is a rate; the rating is a rating.
  String _asMetric(String metric, double value) => metric.endsWith('_rating')
      ? value.toStringAsFixed(2)
      : AmountInWords.percent((value * 100).toStringAsFixed(1), language: AmountInWords.languageOf(context));
}
