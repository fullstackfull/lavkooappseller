import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_health_card.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Whether the machinery of each market is working: the payment attempts that
/// never came back, and the integrations that have stopped syncing (L-09).
///
/// Counts and timestamps, which is all the server sends. Rows whose market the
/// platform does not record come last and say so, because a market that sold
/// nothing must never be made to look busy by another market's rows.
///
/// The sentence under each figure is the SERVER'S, not the app's: a stuck
/// payment attempt is not a failed one, and a channel resource and a carrier
/// capability are called failing by different tests. Writing those sentences
/// here would leave a stale explanation on the screen the day a definition
/// changes.
class PlatformAdminHealthScreen extends StatelessWidget {
  const PlatformAdminHealthScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final PlatformHealthModel? health = controller.health;

          return PlatformWatchedPage(
            controller: controller,
            load: controller.loadHealth,
            isRead: health != null,
            failure: controller.healthFailure,
            children: <Widget>[
              if (health != null) ..._markets(context, health),
            ],
          );
        },
      );

  static List<Widget> _markets(
          BuildContext context, PlatformHealthModel health) =>
      <Widget>[
        if (health.rows.isEmpty)
          PlatformAdminEmpty(
              text: getTranslated('platform_admin_no_health', context)!)
        else ...<Widget>[
          PlatformAgeWidget(
              at: health.generatedAt,
              isLive: !health.freshness.cached,
              isSaved: health.freshness.cached),
          const SizedBox(height: 12),
          for (final PlatformMarketHealth row in health.rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PlatformHealthCard(health: row, means: health.means),
            ),
        ],
      ];
}
