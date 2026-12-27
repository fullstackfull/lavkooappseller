import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/statement/domain/services/statement_service_interface.dart';
import 'package:syriacosmeticsmanger/features/statement/controllers/statement_controller.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/services/return_service_interface.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/returns_screen.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/domain/services/brand_claim_service_interface.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/controllers/brand_claim_controller.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/screens/brand_claims_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/services/bulk_job_service_interface.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/controllers/bulk_job_controller.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_jobs_screen.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/services/automation_service_interface.dart';
import 'package:syriacosmeticsmanger/features/automation/controllers/automation_controller.dart';
import 'package:syriacosmeticsmanger/features/automation/screens/automation_screen.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/services/control_tower_service_interface.dart';
import 'package:syriacosmeticsmanger/features/control_tower/controllers/control_tower_controller.dart';
import 'package:syriacosmeticsmanger/features/control_tower/screens/control_tower_screen.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/services/inventory_service_interface.dart';
import 'package:syriacosmeticsmanger/features/inventory/controllers/inventory_controller.dart';
import 'package:syriacosmeticsmanger/features/inventory/screens/inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/services/finance_control_service_interface.dart';
import 'package:syriacosmeticsmanger/features/finance_control/controllers/finance_control_controller.dart';
import 'package:syriacosmeticsmanger/features/finance_control/screens/finance_control_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/services/refund_service_interface.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/services/seller_center_service_interface.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/payouts_screen.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/services/vat_service_interface.dart';
import 'market_selector/support/market_support.dart' show controllerOn;
import 'support/a_page_with_words.dart';

mixin _NoAnswer {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<ApiResponse>.value(
      ApiResponse.withError('no_internet_connection'));
}

class _StatementDown with _NoAnswer implements StatementServiceInterface {}

class _ReturnDown with _NoAnswer implements ReturnServiceInterface {}

class _BrandClaimDown with _NoAnswer implements BrandClaimServiceInterface {}

class _BulkJobDown with _NoAnswer implements BulkJobServiceInterface {}

class _AutomationDown with _NoAnswer implements AutomationServiceInterface {}

class _ControlTowerDown
    with _NoAnswer
    implements ControlTowerServiceInterface {}

class _InventoryDown with _NoAnswer implements InventoryServiceInterface {}

class _FinanceControlDown
    with _NoAnswer
    implements FinanceControlServiceInterface {}

class _RefundDown with _NoAnswer implements RefundServiceInterface {}

class _VatDown with _NoAnswer implements VatServiceInterface {}

class _OrderDown with _NoAnswer implements OrderServiceInterface {}

class _SellerCenterDown
    with _NoAnswer
    implements SellerCenterServiceInterface {}

void main() {
  // A build with the markets lit names the market of the seller above the lists that show money.
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    GetIt.instance.registerSingleton<SellerMarketController>(
        controllerOn(await SharedPreferences.getInstance()));
  });
  tearDown(() => GetIt.instance.unregister<SellerMarketController>());

  final Map<Widget, SingleChildWidget Function()> pages =
      <Widget, SingleChildWidget Function()>{
    const StatementScreen(): () => ChangeNotifierProvider<StatementController>(
        create: (_) =>
            StatementController(statementServiceInterface: _StatementDown())),
    const ReturnsScreen(): () => ChangeNotifierProvider<ReturnController>(
        create: (_) => ReturnController(returnServiceInterface: _ReturnDown())),
    const BrandClaimsScreen(): () =>
        ChangeNotifierProvider<BrandClaimController>(
            create: (_) => BrandClaimController(
                brandClaimServiceInterface: _BrandClaimDown())),
    const BulkJobsScreen(): () => ChangeNotifierProvider<BulkJobController>(
        create: (_) =>
            BulkJobController(bulkJobServiceInterface: _BulkJobDown())),
    const AutomationScreen(): () =>
        ChangeNotifierProvider<AutomationController>(
            create: (_) => AutomationController(
                automationServiceInterface: _AutomationDown())),
    const ControlTowerScreen(): () =>
        ChangeNotifierProvider<ControlTowerController>(
            create: (_) => ControlTowerController(
                controlTowerServiceInterface: _ControlTowerDown())),
    const InventoryScreen(): () => ChangeNotifierProvider<InventoryController>(
        create: (_) =>
            InventoryController(inventoryServiceInterface: _InventoryDown())),
    const FinanceControlScreen(): () =>
        ChangeNotifierProvider<FinanceControlController>(
            create: (_) => FinanceControlController(
                financeControlServiceInterface: _FinanceControlDown())),
    const RefundScreen(fromNotification: false): () =>
        MultiProvider(providers: <SingleChildWidget>[
          ChangeNotifierProvider<VatController>(
              create: (_) => VatController(vatServiceInterface: _VatDown())),
          ChangeNotifierProvider<RefundController>(
              create: (_) =>
                  RefundController(refundServiceInterface: _RefundDown()))
        ]),
    const OrderScreen(): () => ChangeNotifierProvider<OrderController>(
        create: (_) => OrderController(orderServiceInterface: _OrderDown())),
    const PayoutsScreen(): () => ChangeNotifierProvider<SellerCenterController>(
        create: (_) => SellerCenterController(
            sellerCenterServiceInterface: _SellerCenterDown())),
  };

  pages.forEach((Widget page, SingleChildWidget Function() provider) {
    testWidgets(
        '${page.runtimeType} says why it could not be read, and asks again',
        (WidgetTester tester) async {
      await openWithWords(tester, page,
          locale: const Locale('en', 'US'),
          providers: <SingleChildWidget>[provider()]);
      // The lists of the orders and of the refunds are asked for by the home page.
      final BuildContext context = tester.element(find.byWidget(page));
      if (page is OrderScreen)
        await context
            .read<OrderController>()
            .getOrderList(context, 1, 'all', null);
      if (page is RefundScreen && context.mounted)
        await context.read<RefundController>().getRefundList(context);
      await tester.pump(const Duration(seconds: 5));

      expect(find.text('No internet connection'), findsWidgets);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.textContaining('0.00'), findsNothing);

      await tester.tap(find.text('Retry'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Retry'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      expect(tester.takeException(), isNull);
    });
  });
}
