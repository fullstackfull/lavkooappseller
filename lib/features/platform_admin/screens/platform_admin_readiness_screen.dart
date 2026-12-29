import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_doorway.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_selector.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_staircase.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
                      scene: LavkooScene.door,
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
    final List<PlatformReadinessRequirement> missing = requirements
        .where((PlatformReadinessRequirement each) => !each.isMet)
        .toList();
    final bool isReady = missing.isEmpty;

    return <Widget>[
      PlatformStaircase(
        climbed: requirements.length - missing.length,
        steps: requirements.length,
        door:
            PlatformDoorway.of(part.session.market, isLit: isReady, width: 50),
      ),
      const SizedBox(height: 16),
      Text(
        isReady
            ? getTranslated('platform_admin_readiness_complete', context)!
            : '${getTranslated('platform_admin_readiness_missing', context)!}: ${missing.length}',
        style: LavkooType.words(19, FontWeight.w800, palette.text)
            .copyWith(height: 1.45),
      ),
      const SizedBox(height: 14),
      if (!isReady)
        LavkooPaneWidget(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(children: <Widget>[
            for (final PlatformReadinessRequirement requirement in missing)
              _Requirement(requirement),
          ]),
        ),
      const SizedBox(height: 10),
      for (final PlatformReadinessRequirement requirement in requirements)
        if (requirement.isMet)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Requirement(requirement),
          ),
    ];
  }
}

/// One thing the market needs before it opens, and whether it has it.
class _Requirement extends StatelessWidget {
  const _Requirement(this.requirement);

  final PlatformReadinessRequirement requirement;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isMet = requirement.isMet;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: <Widget>[
        Icon(isMet ? Icons.check_circle : Icons.circle_outlined,
            size: 24, color: isMet ? palette.successMark : palette.accent),
        const SizedBox(width: 13),
        Expanded(
          child: Text(PlatformAdminTexts.readiness(context, requirement.name),
              style: LavkooType.words(
                      isMet ? 14.5 : 16,
                      isMet ? FontWeight.w500 : FontWeight.w700,
                      isMet ? palette.secondText : palette.text)
                  .copyWith(height: 1.4)),
        ),
        const SizedBox(width: 10),
        Text(
            getTranslated(
                isMet
                    ? 'platform_admin_requirement_met'
                    : 'platform_admin_requirement_missing',
                context)!,
            style: LavkooType.small
                .copyWith(color: isMet ? palette.success : palette.warning)),
      ]),
    );
  }
}
