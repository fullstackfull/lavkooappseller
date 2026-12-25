import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The seller's health tier (new / good / watch / at_risk) as a coloured pill, so it reads the same
/// everywhere.
class TierBadgeWidget extends StatelessWidget {
  final String tier;
  const TierBadgeWidget({super.key, required this.tier});

  static Color tierColor(BuildContext context, String tier) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return switch (tier) {
      'good' => palette.success,
      'watch' => palette.warning,
      'at_risk' => palette.error,
      _ => palette.mutedText,
    };
  }

  @override
  Widget build(BuildContext context) =>
      LavkooPillWidget(text: getTranslated('tier_$tier', context) ?? tier, color: tierColor(context, tier));
}
