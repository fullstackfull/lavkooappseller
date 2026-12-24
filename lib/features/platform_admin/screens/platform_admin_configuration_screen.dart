import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_configuration_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What ONE market is configured to be.
///
/// The second drill-down with no rows, after the one that says whether a market
/// can deliver: this answer is a state, so it carries no page and no window and
/// its whole content is the panel above the rows. It keeps the market selector,
/// the provenance line, the failure handling and the pull-to-refresh of its
/// siblings because those belong to being a drill-down and not to being a list.
class PlatformAdminConfigurationScreen extends StatelessWidget {
  const PlatformAdminConfigurationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final PlatformConfigurationState? configuration =
            controller.configuration;

        return PlatformAdminMarketDrilldown(
          controller: controller,
          failure: controller.configurationFailure,
          hasList: controller.hasConfiguration,
          needOneMarket: controller.configurationNeedOneMarket,
          onLoad: controller.loadConfiguration,
          window: null,
          generatedAt: configuration?.generatedAt,
          header: configuration == null
              ? null
              : PlatformConfigurationCard(configuration: configuration),
          chooseOneMarket: getTranslated(
              'platform_admin_configuration_one_market', context)!,
          // No `nothingHere` and no rows: how a market is set up is never empty,
          // so a sentence about holding nothing would sit over a complete answer.
          rows: const <Widget>[],
        );
      },
    );
  }
}
