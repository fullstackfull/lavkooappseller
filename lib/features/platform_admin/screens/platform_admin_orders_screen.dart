import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_export_panel.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_order_acts_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_order_step_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_order_tile.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One market's orders, newest first: the list behind the counts on its card.
///
/// Everything this screen has in common with the other drill-downs -- one market
/// at a time, the shell's own window, a page at a time, and what to say while
/// each of those is missing -- is [PlatformAdminMarketDrilldown]. What is this
/// screen's own is the rows, the two sentences, and the one way off the platform
/// these rows have: [PlatformAdminExportPanel], which draws nothing at all
/// unless the grant holds `export`.
class PlatformAdminOrdersScreen extends StatelessWidget {
  const PlatformAdminOrdersScreen({super.key});

  /// Where an order has ended there is no step left to take.
  static const Set<String> _ended = <String>{'delivered', 'canceled', 'failed', 'returned'};

  @override
  Widget build(BuildContext context) {
    final PlatformAdminOperationsController? operations = context.read<PlatformAdminParts?>()?.operations;

    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        return PlatformAdminMarketDrilldown(
          controller: controller,
          place: PlatformAlertPlace.orders,
          failure: controller.ordersFailure,
          hasList: controller.hasOrderList,
          needOneMarket: controller.ordersNeedOneMarket,
          onLoad: controller.loadOrders,
          onLoadMore: controller.loadMoreOrders,
          haveMore: controller.ordersHaveMore,
          loadingMore: controller.isLoadingMoreOrders,
          window: controller.ordersWindow,
          generatedAt: controller.ordersGeneratedAt,
          chooseOneMarket:
              getTranslated('platform_admin_orders_one_market', context)!,
          nothingHere: getTranslated('platform_admin_no_orders', context)!,
          // The file is of every order of the window, so it is not offered over the
          // orders one alert counted.
          header: controller.narrowingOf(PlatformAlertPlace.orders) == null
              ? PlatformAdminExportPanel(controller: controller)
              : null,
          emptyScene: LavkooScene.parcelOpen,
          rows: platformOrdersByDay(
            context,
            controller.orders,
            (PlatformOrderModel order, bool isLast) => PlatformOrderTile(
              order: order,
              isLast: isLast,
              onMove: (operations?.may(PlatformCapability.orderSteps) ??
                          false) &&
                      !_ended.contains(order.status)
                  ? () => showPlatformOrderSteps(context,
                      part: operations!, orderId: order.id)
                  : null,
              onSettle: operations != null &&
                      PlatformOrderDeed.openTo(operations).isNotEmpty &&
                      !_ended.contains(order.status)
                  ? () => showPlatformOrderDeeds(context,
                      part: operations, orderId: order.id)
                  : null,
            ),
          ),
        );
      },
    );
  }
}
