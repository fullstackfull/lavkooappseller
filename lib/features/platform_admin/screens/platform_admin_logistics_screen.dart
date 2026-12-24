import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_logistics_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Whether ONE market can get a parcel to a customer, and what it would ship
/// with.
///
/// The drill-down with NO ROWS. Every other one under a market card is a list;
/// this answer is a state, so it carries no page and no window and its whole
/// content is the panel above the rows. It keeps the market selector, the
/// provenance line, the failure handling and the pull-to-refresh of its siblings
/// because those belong to being a drill-down and not to being a list.
class PlatformAdminLogisticsScreen extends StatelessWidget {
  const PlatformAdminLogisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final PlatformLogisticsState? logistics = controller.logistics;

        return PlatformAdminMarketDrilldown(
          controller: controller,
          failure: controller.logisticsFailure,
          hasList: controller.hasLogistics,
          needOneMarket: controller.logisticsNeedOneMarket,
          onLoad: controller.loadLogistics,
          window: null,
          generatedAt: logistics?.generatedAt,
          header: logistics == null
              ? null
              : PlatformLogisticsCard(logistics: logistics),
          chooseOneMarket:
              getTranslated('platform_admin_logistics_one_market', context)!,
          // No `nothingHere` and no rows: this answer is never empty, so a
          // sentence about holding nothing would be shown over a complete one.
          rows: const <Widget>[],
        );
      },
    );
  }
}
