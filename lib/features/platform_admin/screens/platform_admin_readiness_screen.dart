import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What one market still lacks before it is sold in. It is read here and nothing on it is pressed: a market is opened
/// and closed at the panel.
class PlatformAdminReadinessScreen extends StatelessWidget {
  final PlatformAdminReadinessController part;

  const PlatformAdminReadinessScreen({super.key, required this.part});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[part, part.session]),
        builder: (BuildContext context, _) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return RefreshIndicator(
            onRefresh: () => part.load(force: true),
            color: palette.onPrimary,
            backgroundColor: palette.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: <Widget>[
                PlatformMarketSelector(
                    controller: part.session, onChanged: part.load),
                const SizedBox(height: 16),
                if (part.needsOneMarket)
                  PlatformAdminEmpty(
                      icon: Icons.public_rounded,
                      text: getTranslated(
                          'platform_admin_readiness_one_market', context)!)
                else
                  PlatformHeldView<List<PlatformReadinessRequirement>>(
                    held: part.requirements,
                    onRetry: () => part.load(force: true),
                    onBackToAllMarkets: () =>
                        part.session.selectMarket(PlatformMarketCode.all),
                    builder: _requirements,
                  ),
              ],
            ),
          );
        },
      );

  List<Widget> _requirements(
      BuildContext context, List<PlatformReadinessRequirement> requirements) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int missing = requirements
        .where((PlatformReadinessRequirement each) => !each.isMet)
        .length;

    return <Widget>[
      PlatformAdminNote(
        icon: missing == 0
            ? Icons.check_circle_outline
            : Icons.pending_actions_rounded,
        text: missing == 0
            ? getTranslated('platform_admin_readiness_complete', context)!
            : '${getTranslated('platform_admin_readiness_missing', context)!}: $missing',
      ),
      const SizedBox(height: 12),
      PlatformAdminPanel(
        child: Column(children: <Widget>[
          for (final PlatformReadinessRequirement requirement in requirements)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(children: <Widget>[
                Icon(
                  requirement.isMet
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color: requirement.isMet ? palette.success : palette.warning,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                      PlatformAdminTexts.readiness(context, requirement.name),
                      style: robotoMedium.copyWith(
                          fontSize: 14.5, height: 1.4, color: palette.text)),
                ),
                const SizedBox(width: 8),
                Text(
                  getTranslated(
                      requirement.isMet
                          ? 'platform_admin_requirement_met'
                          : 'platform_admin_requirement_missing',
                      context)!,
                  style: robotoRegular.copyWith(
                      fontSize: 13,
                      color: requirement.isMet
                          ? palette.success
                          : palette.warning),
                ),
              ]),
            ),
        ]),
      ),
    ];
  }
}
