import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ring_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/seller_center_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/tier_badge_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The standing of a shop, stamped, beside the part of its orders that it brought to their end.
class StandingStageWidget extends StatelessWidget {
  const StandingStageWidget(
      {super.key, required this.scorecard, required this.fulfilled});

  final ScorecardModel scorecard;

  /// The one rate a shop wants high, written.
  final String fulfilled;

  @override
  Widget build(BuildContext context) {
    return LavkooStageWidget(
      litBy: scorecard.tier,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);
        final Color color = TierBadgeWidget.tierColor(context, scorecard.tier);

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooStageNameWidget(getTranslated('performance', context)!,
                  buttons: 0, note: getTranslated('performance_note', context)),
              const SizedBox(height: 20),
              Row(children: <Widget>[
                LavkooRingWidget(
                  size: 146,
                  part: scorecard.fulfillmentRate,
                  isOfConcern:
                      scorecard.tier == 'watch' || scorecard.tier == 'at_risk',
                  spoken:
                      '${getTranslated('fulfillment_rate', context)} $fulfilled',
                  child:
                      Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                    LavkooFigureText(fulfilled, size: 32, color: palette.text),
                    Text(getTranslated('fulfillment_rate', context)!,
                        style:
                            LavkooType.note.copyWith(color: palette.mutedText)),
                  ]),
                ),
                Expanded(
                  child: Center(
                    child: LavkooStampWidget(
                      words: getTranslated('tier_${scorecard.tier}', context) ??
                          scorecard.tier,
                      icon: _markOf(scorecard.tier),
                      color: color,
                      size: 112,
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              LavkooFactWidget(
                  name: getTranslated('total_orders', context)!,
                  value: '${scorecard.ordersTotal}'),
              LavkooFactWidget(
                name:
                    '${getTranslated('rating', context)} (${getTranslated('reviews', context)}: ${scorecard.reviewCount})',
                valueWidget: scorecard.avgRating == null
                    ? LavkooFigureText('\u2014',
                        size: 16.5, color: palette.text)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: <Widget>[
                            LavkooStarsWidget(rating: scorecard.avgRating!),
                            LavkooFigureText(
                                scorecard.avgRating!.toStringAsFixed(1),
                                size: 16.5,
                                weight: 450,
                                color: palette.text),
                          ]),
              ),
            ]);
      }),
    );
  }

  static IconData _markOf(String tier) => switch (tier) {
        'good' => Icons.verified_outlined,
        'watch' => Icons.visibility_outlined,
        'at_risk' => Icons.warning_amber_rounded,
        _ => Icons.storefront_outlined,
      };
}
