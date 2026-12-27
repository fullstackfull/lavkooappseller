import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Every answer the shop gave about paying for the platform's discounts, the last one first. Nothing here is ever changed.
class PlatformOffersHistoryScreen extends StatefulWidget {
  const PlatformOffersHistoryScreen({super.key, required this.controller});

  final PlatformOffersController controller;

  @override
  State<PlatformOffersHistoryScreen> createState() =>
      _PlatformOffersHistoryScreenState();
}

class _PlatformOffersHistoryScreenState
    extends State<PlatformOffersHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => widget.controller.loadHistory());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('history_of_your_answers', context)),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (BuildContext context, _) {
          final List<OfferDecisionModel>? history = widget.controller.history;
          if (history == null && !widget.controller.isHistoryLoading) {
            return LavkooEmptyWidget(
              scene: LavkooScene.candleOut,
              title: getTranslated('something_went_wrong', context) ?? '',
              action: OutlinedButton(
                  onPressed: widget.controller.loadHistory,
                  child: Text(getTranslated('retry', context) ?? '')),
            );
          }
          if (history == null) {
            return const LavkooBonesWidget(
                height: 120,
                count: 5,
                padding: EdgeInsets.fromLTRB(16, 8, 16, 16));
          }
          if (history.isEmpty) {
            return LavkooEmptyWidget(
                scene: LavkooScene.hourglass,
                title: getTranslated('your_shop_gave_no_answer_yet', context) ??
                    '');
          }

          return RefreshIndicator(
            onRefresh: widget.controller.loadHistory,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: history.length +
                  (widget.controller.hasOlderDecisions ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int index) => index <
                      history.length
                  ? _DecisionCard(decision: history[index])
                  : OutlinedButton(
                      onPressed: widget.controller.isHistoryLoading
                          ? null
                          : () => widget.controller
                              .loadHistory(isFromTheStart: false),
                      child: Text(
                          getTranslated('show_older_answers', context) ?? ''),
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({required this.decision});

  final OfferDecisionModel decision;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(
        fontSize: 13, height: 1.5, color: palette.mutedText);
    final bool isStanding = decision.source == 'standing';
    final String kind = isStanding
        ? getTranslated('agree_beforehand', context) ?? ''
        : PlatformOfferWords.kindOf(context, isASet: decision.source == 'set');

    return LavkooCardWidget(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: <Widget>[
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(decision.title ?? decision.code ?? kind,
                        style: robotoBold.copyWith(
                            fontSize: 15, height: 1.4, color: palette.text)),
                  ),
                  const SizedBox(width: 10),
                  LavkooPillWidget(
                    text: getTranslated(
                            switch (decision.decision) {
                              'accepted' => 'offer_agreed',
                              'refused' => 'offer_refused',
                              _ => 'offer_ended',
                            },
                            context) ??
                        '',
                    color: decision.decision == 'accepted'
                        ? palette.success
                        : palette.mutedText,
                  ),
                ]),
            if (decision.title != null)
              Text(
                  <String>[kind, if (decision.code != null) decision.code!]
                      .join(' · '),
                  style: quiet),
            if (isStanding)
              Text(
                <String>[
                  '${getTranslated('the_most_your_shop_pays_of_a_discount', context)}: ${plainNumber(decision.shopPercent)}%',
                  if (decision.discountPercentUpTo != null)
                    '${getTranslated('the_largest_discount', context)}: ${plainNumber(decision.discountPercentUpTo)}%',
                  if (decision.until != null)
                    '${getTranslated('until', context)}: ${DayNames.day(context, decision.until)}',
                ].join('\n'),
                style: quiet.copyWith(color: palette.text),
              )
            else
              Text(PlatformOfferWords.shareOf(context, decision.shopPercent),
                  style: quiet.copyWith(color: palette.text)),
            Text(PlatformOfferWords.whoAnswered(context, decision.answered),
                style: quiet),
          ]),
    );
  }
}
