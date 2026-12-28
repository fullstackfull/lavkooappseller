import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inventory_tile.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What one market's stock is promised to: held for orders, or divided between
/// channels, product by product.
///
/// It is the stock screen with the counts in place of the shelf, and it carries
/// NO window for the same reason. The one thing it does that the other three
/// drill-downs do not is say which halves of its own question this installation
/// keeps: an unkept half is named above the list, and no row shows a figure for
/// it. An empty list says WHY it is empty, because "this market holds nothing"
/// and "this platform keeps no such counts" are different answers and a reader
/// shown one for the other would act on it.
class PlatformAdminInventoryScreen extends StatelessWidget {
  const PlatformAdminInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final bool? holdsRecorded = controller.inventoryHoldsRecorded;
        final bool? poolsRecorded = controller.inventoryPoolsRecorded;

        return PlatformAdminMarketDrilldown(
          controller: controller,
          place: PlatformAlertPlace.inventory,
          failure: controller.inventoryFailure,
          hasList: controller.hasInventoryList,
          needOneMarket: controller.inventoryNeedOneMarket,
          onLoad: controller.loadInventory,
          onLoadMore: controller.loadMoreInventory,
          haveMore: controller.inventoryHaveMore,
          loadingMore: controller.isLoadingMoreInventory,
          window: null,
          generatedAt: controller.inventoryGeneratedAt,
          // Nothing is said about what is kept until the server has said it:
          // before the first answer both halves are unknown, not unkept.
          note: holdsRecorded == null || poolsRecorded == null
              ? null
              : PlatformAdminTexts.inventoryUnrecordedHalf(context,
                  holds: holdsRecorded, pools: poolsRecorded),
          chooseOneMarket:
              getTranslated('platform_admin_inventory_one_market', context)!,
          nothingHere: PlatformAdminTexts.inventoryEmpty(
              context, controller.inventoryReason),
          emptyScene: LavkooScene.bottleFull,
          rows: <Widget>[
            for (final PlatformInventoryRow row in controller.inventory)
              Padding(
                padding:
                    const EdgeInsets.only(bottom: 12),
                child: PlatformInventoryTile(row: row),
              ),
          ],
        );
      },
    );
  }
}
