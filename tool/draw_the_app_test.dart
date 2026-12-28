import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';
import 'package:syriacosmeticsmanger/features/maintenance/maintenance_screen.dart';
import 'package:syriacosmeticsmanger/features/update/screen/update_screen.dart';
import 'package:syriacosmeticsmanger/features/language/screens/change_language_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/product_variation_selection_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_print_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/add_new_customer_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/hold_order_page.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/control_tower/screens/control_tower_screen.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/security_sheets.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/status_change_botomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/security/screens/security_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/request_payout_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/payouts_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/submit_document_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/analytics_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/scorecard_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/widgets/add_emergency_contact_widget.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/screens/emergency_contact_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_details_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/delivery_man_collect_cash_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/order_change_log_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/collect_cash_from_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_review_list_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_earning_list_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_order_history_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_details_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_list_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart'
    hide DeliveryMan;
import 'package:syriacosmeticsmanger/features/chat/screens/chat_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_view_screen.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/finance_control/screens/finance_control_screen.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/di_container.dart';
import 'package:syriacosmeticsmanger/features/bank_info/screens/bank_info_screen.dart';
import 'package:syriacosmeticsmanger/features/bank_info/screens/bank_editing_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_update_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/add_payment_info_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_edit_dialog_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/product_report_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/stock_report_screen.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/screens/transaction_screen.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_details_widget.dart';
import 'package:syriacosmeticsmanger/features/action_center/screens/action_center_screen.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/forget_password_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/otp_verification_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/registration_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/info_field_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/reset_password_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/screens/automation_screen.dart';
import 'package:syriacosmeticsmanger/features/barcode/screens/bar_code_generator_screen.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/screens/brand_claims_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_edit_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_jobs_screen.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/inbox_screen.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/screens/clearance_sale_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/add_new_coupon_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/coupon_list_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/widgets/setup_steps_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/home/screens/home_page_screen.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/sales_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/screens/inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_list_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/screens/edit_product_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_view_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/cookies_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/order_report_screen.dart';
import 'package:syriacosmeticsmanger/features/restock/screens/restock_list_screen.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/product_filter_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/returns_screen.dart';
import 'package:syriacosmeticsmanger/features/review/screens/product_review_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/setting_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/verification_screen.dart'
    as seller_center;
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_add_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_list_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/widgets/choose_shipping_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/category_wise_shipping_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/shipping_main_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/product_wise_shipping_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/screens/vat_management_screen.dart';
import 'package:syriacosmeticsmanger/features/vat_management/screens/vat_report_screen.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/tax_detail_bottom_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/vat_filter_bottomsheet.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_screen.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/features/wallet/screens/wallet_screen.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../test/served_world/a_phone_of_the_tests.dart';
import '../test/served_world/served_world.dart';
import 'answers_from_a_folder.dart';

/// Draws the pages of the whole app, in the look and the language asked for, for somebody who has to approve how it looks.
///
/// It is not a test of anything and `flutter test` does not run it, because it stands outside `test/`. By hand, against a served world:
///
///     LOOK=dark LANGUAGE=en PICTURES=/some/folder SERVED_WORLD_ADDRESS=http://127.0.0.1:8811 flutter test \
///       --dart-define=SHOP_ADDRESS=http://127.0.0.1:8811 --dart-define=GCC_STOREFRONTS_ENABLED=true tool/draw_the_app_test.dart
///
/// `ONLY=home,orders` draws those pages alone.
/// `SELLER_EMAIL` and `SELLER_PASSWORD` sign in as somebody else than the shop of a served world, to see the pages with the figures of a full test shop.
/// `TALL=2400` draws a longer screen, to see a whole page at once, and `WIDTH=360` a narrower phone.
/// `STILL=1` draws them as somebody sees them who asked their phone for less movement.
/// `ANSWERS=/some/folder` lets some requests be answered by files, see [AnswersFromAFolder].
final Size _phone = Size(double.parse(Platform.environment['WIDTH'] ?? '392'),
    double.parse(Platform.environment['TALL'] ?? '850'));

final Map<String, String> _asked = Platform.environment;

/// For the pages that are opened with a product in hand.
const Map<String, dynamic> _aProduct = <String, dynamic>{
  'id': 1,
  'name': 'سيروم فيتامين سي للإشراقة 30 مل',
  'code': 'LVK001',
  'product_type': 'physical',
  'unit_price': 89,
  'purchase_price': 50,
  'shipping_cost': 0,
  'tax': 0,
  'discount': 0,
  'discount_type': 'flat',
  'current_stock': 4,
  'minimum_order_qty': 1,
  'request_status': 1,
  'status': 1,
};

Product get _product => Product.fromJson(_aProduct);

final Map<String, Widget Function()> _pages = <String, Widget Function()>{
  'language': () => const ChooseLanguageScreen(),
  'update': () => const UpdateScreen(),
  'maintenance': () => const MaintenanceScreen(),
  'text-page': () => HtmlViewScreen(
      page: BusinessPageModel(
          title: 'سياسة الاسترجاع',
          description:
              '<h3>المدة</h3><p>يمكن طلب الاسترجاع خلال المدة المحددة في الطلب.</p><h3>الحالة</h3><p>يُقبل المنتج بحالته الأصلية ومع عبوته.</p>')),
  'order-details': () => const OrderDetailsScreen(orderId: 1105),
  'orders-filter': () => _sheet(const OrderListFilterBottomSheet()),
  'products-filter': () => _sheet(const ProductFilterBottomSheet()),
  'product-actions': () =>
      _sheet(ProductActionsWidget(product: _product, onStock: () {})),
  'stock': () => const StockOutProductScreen(),
  'restock-filter': () => _sheet(const ProductFilterDialog()),
  'pos-cart': () => const PosScreen(),
  'pos-kinds': () => _sheet(Builder(
      builder: (BuildContext context) => CartBottomSheetWidget(
          product: _withKinds(
              Provider.of<ProductController>(context, listen: false)
                  .posProductModel!
                  .products!
                  .first)))),
  'pos-held': () => const _HeldBills(),
  'pos-customer': () => const CustomerSearchScreen(),
  'pos-new-customer': () => const AddNewCustomerScreen(),
  'invoice': () => const InVoiceScreen(orderId: 1105),
  'invoice-print': () => Scaffold(
      body: Builder(
          builder: (BuildContext context) => InVoicePrintScreen(
              shopModel:
                  Provider.of<ShopController>(context, listen: false).shopModel,
              invoice:
                  Provider.of<CartController>(context, listen: false).invoice,
              orderId: 1105,
              discountProduct: 0,
              couponDiscountProduct: 0,
              extraDiscountAmount: 0,
              tax: 0,
              total: 275,
              subTotal: 275))),
  'add-product': () => const AddProductTabView(fromHome: false),
  'wallet': () => const WalletScreen(),
  'shop': () => const ShopScreen(),
  'profile': () => const ProfileScreen(),
  'settings': () => const SettingsScreen(),
  'notifications': () => const NotificationScreen(),
  'inbox': () => const InboxScreen(),
  'refunds': () => const RefundScreen(fromNotification: false),
  'coupons': () => const CouponListScreen(),
  'coupon-form': () => const AddNewCouponScreen(),
  'product-details': () => ProductDetailsScreen(productModel: _product),
  'top-selling': () => const ProductListScreen(title: 'top_selling_products'),
  'most-popular': () =>
      const ProductListScreen(isPopular: true, title: 'most_popular_products'),
  'returns': () => const ReturnsScreen(),
  'restock': () => const RestockListScreen(),
  'clearance-sale': () => const ClearanceSaleScreen(),
  'reviews': () => const ProductReviewScreen(),
  'inventory': () => const InventoryScreen(),
  'barcode': () => BarCodeGenerateScreen(product: _product),
  'bulk-jobs': () => const BulkJobsScreen(),
  'bulk-edit': () => const BulkEditScreen(),
  'brands': () => const BrandClaimsScreen(),
  'automation': () => const AutomationScreen(),
  'order-edit': () => EditProductScreen(orderDetails: <OrderDetailsModel>[
        OrderDetailsModel.fromJson(<String, dynamic>{
          'id': 1,
          'order_id': 1105,
          'product_id': _aProduct['id'],
          'product_details': _aProduct,
          'product_all_status': _aProduct,
          'qty': 2,
          'price': 89,
          'tax': 0,
          'discount': 0,
          'variant': '',
          'current_stock': 4,
          'current_price': 89,
        })
      ]),
  'shipping': () => const ShippingMainScreen(),
  'delivery': () => const DeliveryManSetupScreen(),
  'order-report': () => const OrderReportScreen(),
  'statement': () => const StatementScreen(),
  'action-center': () => const ActionCenterScreen(),
  'withdraw': () => _sheet(const CustomEditDialogWidget(totalEarning: 8450)),
  'transactions': () => const TransactionScreen(),
  'transaction': () => _sheet(TransactionDetailsWidget(
      transactionModel: TransactionModel(
          id: 41,
          amount: 600,
          approved: 0,
          createdAt: '2026-12-20T09:30:00.000000Z'))),
  'product-report': () => const ProductReportScreen(),
  'stock-report': () => const StockReportScreen(),
  'money-control': () => const FinanceControlScreen(),
  'bank': () => const BankInfoScreen(),
  'bank-edit': () => BankEditingScreen(sellerModel: ProfileInfoModel()),
  'shop-payment': () => const ShopScreen(tabIndex: 1),
  'shop-other': () => const ShopScreen(tabIndex: 2),
  'shop-edit': () => const ShopUpdateScreen(),
  'my-profile': () => const ProfileScreenView(),
  'conversation': () =>
      ChatScreen(userId: 5, name: 'نورة العتيبي', chat: Chat(userId: 5)),
  'notice': () => _sheet(const NotificationDialog(
      title: 'Theme', subTitle: '2026-12-20T10:00:00Z')),
  'payment-add': () => const AddPaymentInfoScreen(),
  'riders': () => const DeliveryManListScreen(),
  'rider-add': () => const AddNewDeliveryManScreen(),
  'rider': () => DeliveryManDetailsScreen(deliveryMan: _rider),
  'rider-orders': () =>
      _RiderTab(child: DeliveryManOrderListScreen(deliveryMan: _rider)),
  'rider-earnings': () =>
      _RiderTab(child: DeliveryManEarningListWidget(deliveryMan: _rider)),
  'rider-reviews': () =>
      _RiderTab(child: DeliveryManReviewListWidget(deliveryMan: _rider)),
  'rider-cash': () =>
      _RiderTab(child: CollectedCashFromDeliveryManScreen(deliveryMan: _rider)),
  'rider-log': () => _sheet(const OrderChangeLogWidget(orderId: 1105)),
  'rider-collect': () => _sheet(const CollectedCashFromDeliveryManDialog(
      deliveryManId: 1, totalCashInHand: 1250)),
  'rider-withdraws': () => const DeliveryManWithdrawScreen(),
  'rider-withdraw': () => WithdrawDetailsScreen(
      withdraw: Withdraws(
          id: 7,
          amount: 80,
          approved: 0,
          createdAt: '2026-12-17T12:00:00.000000Z'),
      index: 0),
  'contacts': () => const EmergencyContactScreen(),
  'shipping-order': () => const OrderWiseShippingScreen(),
  'shipping-category': () => const CategoryWiseShippingScreen(),
  'shipping-product': () => const ProductWiseShippingWidget(),
  'shipping-choose': () => _sheet(const ChooseShippingDialogWidget()),
  'shipping-add': () => _sheet(const OrderWiseShippingAddScreen()),
  'vat': () => const VatManagementScreen(),
  'vat-report': () => const VatReportScreen(),
  'vat-filter': () => _sheet(const VatFilterBottomSheet()),
  'vat-order': () => _sheet(TaxDetailBottomSheetWidget(
      orderModel: OrderTransactions(
          orderId: 1105,
          tax: 45,
          taxType: 'order_wise',
          createdAt: '2026-12-20T09:30:00.000000Z',
          vatAmountFormats: VatAmountFormats(allVatGroups: <AllVatGroups>[
            AllVatGroups(groupName: 'ضريبة الطلب', data: <TaxItem>[
              TaxItem(
                  name: 'ضريبة القيمة المضافة',
                  taxAmount: 45,
                  taxRate: 15,
                  totalAmount: 45)
            ]),
          ])))),
  'scorecard': () => const ScorecardScreen(),
  'analytics': () => const AnalyticsScreen(),
  'verification': () => const seller_center.VerificationScreen(),
  'verification-send': () => _sheet(const SubmitDocumentSheetWidget()),
  'payouts': () => const PayoutsScreen(),
  'payout-ask': () => _sheet(RequestPayoutSheetWidget(
      payouts: PayoutOverviewModel(
          withdrawable: 598,
          payoutEligible: true,
          payoutCurrencies: const <String>['SAR', 'USD']))),
  'security': () => const SecurityScreen(),
  'security-roles': () => const SecurityScreen(part: 'roles'),
  'security-keys': () => const SecurityScreen(part: 'keys'),
  'security-log': () => const SecurityScreen(part: 'log'),
  'security-person': () => _SecuritySheet(open: showStaffSheet),
  'security-role': () => _SecuritySheet(open: showRoleSheet),
  'security-key': () => _SecuritySheet(open: showKeySheet),
  'security-address': () => _SecuritySheet(open: showWebhookSheet),
  'shop-pause': () => _sheet(StatusChangeBottomSheetWidget(
      title: 'إغلاق المتجر',
      subtitle: 'لن يتمكن العملاء من الشراء منك حتى تفتحه.',
      onYesPressed: () {},
      onNoPressed: () {})),
  'control-tower': () => const ControlTowerScreen(),
  'contact-add': () => _sheet(const AddEmergencyContactWidget()),
};

final DeliveryMan _rider = DeliveryMan(
    id: 1, fName: 'سالم', lName: 'الحربي', isOnline: 1, rating: [], orders: []);

/// A sheet that rises from the foot of a page, drawn on its own.
Widget _sheet(Widget sheet) => Scaffold(
    body: Align(
        alignment: Alignment.bottomCenter,
        child: BottomSheet(
            enableDrag: false, onClosing: () {}, builder: (_) => sheet)));

void main() {
  final LiveTestWidgetsFlutterBinding binding = LiveTestWidgetsFlutterBinding()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets(' ', (WidgetTester tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await binding.setSurfaceSize(_phone);
    addTearDown(() => binding.setSurfaceSize(null));
    HttpOverrides.global = OnlyThisMachine();
    await beAPhone(binding);
    final bool isEnglish = _asked['LANGUAGE'] == 'en';
    if (_asked['STILL'] == '1') {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
    }
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.theme: _asked['LOOK'] == 'dark',
      AppConstants.languageCode: isEnglish ? 'en' : 'ar',
      AppConstants.countryCode: isEnglish ? 'US' : 'SY',
    });
    // ignore: invalid_use_of_visible_for_testing_member
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    await Firebase.initializeApp();

    final _APainter painter = _APainter(tester);
    await app.main();
    FlutterError.onError = painter.remember;
    await painter.waitFor(find.byType(LoginScreen));
    final String? answers = _asked['ANSWERS'];
    if (answers != null) {
      sl<DioClient>().dio!.interceptors.insert(0, AnswersFromAFolder(answers));
    }
    await painter.wait(1500);
    await painter.keep('login');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('groons.web.app/print'),
        (MethodCall call) async => switch (call.method) {
              'connectionstatus' => true,
              'pairedbluetooths' => <String>['Till printer#00:11:22:33:44:55'],
              _ => false,
            });
    await tester.enterText(find.byType(TextField).at(0),
        _asked['SELLER_EMAIL'] ?? 'seller-one@example.test');
    await tester.enterText(find.byType(TextField).at(1),
        _asked['SELLER_PASSWORD'] ?? 'password-of-the-test');
    await painter.open('forgotten', const ForgotPasswordScreen());
    await painter.open(
        'code', const VerificationScreen('+000 000 000', session: null));
    await painter.open('new-password',
        const ResetPasswordWidget(mobileNumber: '+000 000 000', otp: '123456'));
    await painter.open('registration', const RegistrationScreen());
    await painter.open(
        'registration-shop',
        Scaffold(
            appBar: AppBar(),
            body: const InfoFieldVIewWidget(isShopInfo: true)));
    await tester.tap(
        find.byKey(const ValueKey<String>('login')).evaluate().isEmpty
            ? find.text(isEnglish ? 'Log In' : 'تسجيل الدخول').last
            : find.byKey(const ValueKey<String>('login')));
    await painter.waitFor(find.byType(DashboardScreen));
    await painter.wait(6000);
    await painter.closeTheNotice();
    await painter.keep('home');
    for (final String part in <String>['home-below', 'home-3', 'home-4']) {
      if (!painter.wants(part)) continue;
      await tester.drag(
          find.byType(CustomScrollView).first, const Offset(0, -620));
      await painter.wait(1200);
      await painter.keep(part);
    }

    for (final (String, void Function(BuildContext)) sheet
        in <(String, void Function(BuildContext))>[
      ('sales', openTheSales),
      ('setup', openTheSetupSteps),
    ]) {
      if (!painter.wants(sheet.$1)) continue;
      sheet.$2(tester.element(find.byType(HomePageScreen)));
      await painter.wait(3500);
      await painter.keep(sheet.$1);
      navigatorKey.currentState!.pop();
      await painter.wait(900);
    }

    final Finder tabs = find.byType(LavkooNavBarWidget);
    final Rect bar = tester.getRect(tabs.first);
    for (final (int, String) tab in <(int, String)>[
      (1, 'orders'),
      (2, 'pos'),
      (3, 'products'),
      (4, 'more'),
    ]) {
      if (!painter.wants(tab.$2) &&
          !(tab.$2 == 'pos' && painter.wantsAny('pos-'))) {
        continue;
      }
      final double along = (tab.$1 + .5) / 5;
      await tester.tapAt(Offset(
          bar.left + bar.width * (isEnglish ? along : 1 - along),
          bar.center.dy));
      await painter.wait(3500);
      if (tab.$2 == 'pos') {
        final Finder products = find.byIcon(Icons.add_circle);
        final int offered = products.evaluate().length;
        for (int product = 0; product < offered && product < 2; product++) {
          await tester.tap(products.at(product), warnIfMissed: false);
          await painter.wait(600);
        }
        await painter.wait(3500);
      }
      await painter.keep(tab.$2);
    }
    for (final MapEntry<String, Widget Function()> page in _pages.entries) {
      await painter.open(page.key, page.value());
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}

/// The first product of the till, as if it were sold in colours and sizes.
Product _withKinds(Product product) => Product.fromJson(<String, dynamic>{
      ...jsonDecode(jsonEncode(product.toJson())) as Map<String, dynamic>,
      'colors': <Map<String, String>>[
        <String, String>{'name': 'Forest', 'code': '#053522'},
        <String, String>{'name': 'Rose', 'code': '#D9A3AD'},
        <String, String>{'name': 'Ivory', 'code': '#F7F4EA'},
      ],
      'choice_options': <Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'choice_1',
          'title': 'Size',
          'options': <String>['30 ml', '50 ml', '100 ml'],
        },
      ],
      'variation': <dynamic>[],
      'digital_variation': null,
    });

class _HeldBills extends StatefulWidget {
  const _HeldBills();

  @override
  State<_HeldBills> createState() => _HeldBillsState();
}

class _HeldBillsState extends State<_HeldBills> {
  @override
  void initState() {
    super.initState();
    final CartController cart =
        Provider.of<CartController>(context, listen: false);
    for (final String name in <String>['نورة العتيبي', 'Sara Ali']) {
      cart.customerCartList.add(TemporaryCartListModel(
          userId: name.length,
          userIndex: name.length,
          customerName: name,
          phoneNumber: '+000 000 001',
          cart: cart.currentCartModel?.cart));
    }
  }

  @override
  Widget build(BuildContext context) => const HoldOrderScreen();
}

class _APainter {
  _APainter(this.tester);

  final WidgetTester tester;
  final Set<String> _wrong = <String>{};
  final Set<String>? _only = _asked['ONLY']?.split(',').toSet();
  String _page = 'start';

  void remember(FlutterErrorDetails details) {
    if (_wrong
        .add('$_page: ${details.exceptionAsString().split('\n').first}')) {
      debugPrint('WRONG ${_wrong.last}');
    }
  }

  bool wants(String name) => _only?.contains(name) ?? true;

  bool wantsAny(String part) =>
      _only?.any((String name) => name.startsWith(part)) ?? true;

  Future<void> wait(int milliseconds) async {
    for (int past = 0; past < milliseconds; past += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      tester.takeException();
    }
  }

  Future<void> waitFor(Finder wanted) async {
    for (int past = 0; past < 200 && wanted.evaluate().isEmpty; past++) {
      await wait(100);
    }
  }

  /// The notice of a product that runs low, which stands on the first page.
  Future<void> closeTheNotice() async {
    final Finder close = find.descendant(
        of: find.byType(CookiesWidget), matching: find.byType(InkWell));
    if (close.evaluate().isEmpty) return;
    final ScrollPosition page = Scrollable.of(close.evaluate().first).position;
    await tester.ensureVisible(close.first);
    await wait(200);
    await keep('low-stock');
    await tester.tap(close.first, warnIfMissed: false);
    page.jumpTo(0);
    await wait(800);
  }

  Future<void> open(String name, Widget page) async {
    if (!wants(name)) return;
    _page = name;
    final NavigatorState navigator = navigatorKey.currentState!;
    navigator.push<void>(
        MaterialPageRoute<void>(builder: (BuildContext context) => page));
    await wait(2600);
    await keep(name);
    navigator.pop();
    await wait(500);
  }

  Future<void> keep(String name) async {
    _page = name;
    if (!wants(name)) return;
    final RenderView view = tester.binding.renderViews.first;
    final OffsetLayer layer = view.debugLayer! as OffsetLayer;
    final ui.Image picture = await layer.toImage(Offset.zero & _phone * 2);
    final ByteData? bytes =
        await picture.toByteData(format: ui.ImageByteFormat.png);
    File('${_asked['PICTURES'] ?? 'build/pictures'}/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    _tellWhatIsHardToRead(name, view);
  }

  /// Names what a picture is easily looked at without seeing: words that were shortened, and letters too small.
  void _tellWhatIsHardToRead(String name, RenderView view) {
    final Set<String> found = <String>{};
    void look(RenderObject object) {
      if (object is RenderParagraph) {
        final String words =
            object.text.toPlainText(includePlaceholders: false).trim();
        if (object.didExceedMaxLines) found.add('CUT $name: $words');
        final double size = _smallestLetter(object.text);
        final double least = _arabic.hasMatch(words) ? 12.5 : 11;
        if (size < least) found.add('SMALL $name: $words ($size)');
      }
      object.visitChildrenForSemantics(look);
    }

    look(view);
    found.forEach(debugPrint);
  }

  static final RegExp _arabic = RegExp('[\u0600-\u06FF]');

  double _smallestLetter(InlineSpan span, [double inherited = 14]) {
    if (span is! TextSpan) return double.infinity;
    final double size = span.style?.fontSize ?? inherited;
    return <double>[
      if (span.text?.trim().isNotEmpty ?? false) size,
      for (final InlineSpan part in span.children ?? const <InlineSpan>[])
        _smallestLetter(part, size),
    ].fold(double.infinity, math.min);
  }
}

/// A part of a delivery man's page on its own, with what the page asks for before it shows one.
class _RiderTab extends StatefulWidget {
  const _RiderTab({required this.child});

  final Widget child;

  @override
  State<_RiderTab> createState() => _RiderTabState();
}

class _RiderTabState extends State<_RiderTab> {
  @override
  void initState() {
    super.initState();
    Provider.of<DeliveryManController>(context, listen: false)
      ..getDeliveryManDetails(1)
      ..getDeliveryManOrderList(context, 1, 1, reload: false)
      ..getDeliveryManEarningList(context, 1, 1)
      ..getDeliveryManReviewList(context, 1, 1)
      ..getDeliveryCollectedCashList(context, 1, 1);
  }

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: SafeArea(child: widget.child));
}

/// The page of who can act as the shop with one of its sheets over it, once what the sheet offers has come.
class _SecuritySheet extends StatefulWidget {
  const _SecuritySheet({required this.open});

  final Future<void> Function(BuildContext context, SecurityController security)
      open;

  @override
  State<_SecuritySheet> createState() => _SecuritySheetState();
}

class _SecuritySheetState extends State<_SecuritySheet> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 1), () {
      if (mounted)
        widget.open(
            context, Provider.of<SecurityController>(context, listen: false));
    });
  }

  @override
  Widget build(BuildContext context) => const SecurityScreen(part: 'keys');
}
