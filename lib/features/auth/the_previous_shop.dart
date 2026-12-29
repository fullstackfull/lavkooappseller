import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/action_center/controllers/action_center_controller.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/notification/controllers/notification_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/statement/controllers/statement_controller.dart';

/// Forgets what the shop signed in before had on its screens. The controllers live as long as the app, and a phone passes from one
/// shop to another without the app being closed.
void forgetThePreviousShop(BuildContext context) {
  Provider.of<OrderController?>(context, listen: false)?.forgetOrders();
  Provider.of<NotificationController?>(context, listen: false)
      ?.clearNotifications();
  Provider.of<SellerAnalyticsController?>(context, listen: false)
      ?.clearEarningStatistics();
  Provider.of<ShopFiguresController?>(context, listen: false)?.forget();
  Provider.of<SellerCenterController?>(context, listen: false)
      ?.clearLoadedData();
  Provider.of<ActionCenterController?>(context, listen: false)?.clearInsights();
  Provider.of<StatementController?>(context, listen: false)?.clearStatement();
  Provider.of<ProductController?>(context, listen: false)
    ?..clearStockLimitStatus()
    ..clearPosProducts();
}
