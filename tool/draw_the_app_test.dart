import 'dart:io';
import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/action_center/screens/action_center_screen.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/forget_password_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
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
import 'package:syriacosmeticsmanger/features/dashboard/widgets/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/inventory/screens/inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_list_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/screens/edit_product_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_view_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/cookies_widget.dart';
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
import 'package:syriacosmeticsmanger/features/shipping/screens/shipping_main_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_screen.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/features/wallet/screens/wallet_screen.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../test/served_world/a_phone_of_the_tests.dart';
import '../test/served_world/served_world.dart';

/// Draws the pages of the whole app, in the look and the language asked for, for somebody who has to approve how it looks.
///
/// It is not a test of anything and `flutter test` does not run it, because it stands outside `test/`. By hand, against a served world:
///
///     LOOK=dark LANGUAGE=en PICTURES=/some/folder SERVED_WORLD_ADDRESS=http://127.0.0.1:8811 flutter test \
///       --dart-define=SHOP_ADDRESS=http://127.0.0.1:8811 --dart-define=GCC_STOREFRONTS_ENABLED=true tool/draw_the_app_test.dart
///
/// `ONLY=home,orders` draws those pages alone.
/// `TALL=2400` draws a longer screen, to see a whole page at once.
final Size _phone =
    Size(392, double.parse(Platform.environment['TALL'] ?? '850'));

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
  'order-details': () => const OrderDetailsScreen(orderId: 1105),
  'orders-filter': () => _sheet(const OrderListFilterBottomSheet()),
  'products-filter': () => _sheet(const ProductFilterBottomSheet()),
  'stock': () => const StockOutProductScreen(),
  'restock-filter': () => _sheet(const ProductFilterDialog()),
  'pos-cart': () => const PosScreen(),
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
};

/// A sheet that rises from the foot of a page, drawn on its own.
Widget _sheet(Widget sheet) => Scaffold(
    body: Align(
        alignment: Alignment.bottomCenter,
        child: BottomSheet(
            enableDrag: false, onClosing: () {}, builder: (_) => sheet)));

void main() {
  final LiveTestWidgetsFlutterBinding binding = LiveTestWidgetsFlutterBinding()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('the pages of the app', (WidgetTester tester) async {
    tester.view.physicalSize = _phone * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await binding.setSurfaceSize(_phone);
    addTearDown(() => binding.setSurfaceSize(null));
    HttpOverrides.global = OnlyThisMachine();
    await beAPhone(binding);
    final bool isEnglish = _asked['LANGUAGE'] == 'en';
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
    await painter.wait(1500);
    await painter.keep('login');
    await tester.enterText(
        find.byType(TextField).at(0), 'seller-one@example.test');
    await tester.enterText(
        find.byType(TextField).at(1), 'password-of-the-test');
    await painter.open('forgotten', const ForgotPasswordScreen());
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

    final Finder tabs = find.byType(LavkooNavBarWidget);
    final Rect bar = tester.getRect(tabs.first);
    for (final (int, String) tab in <(int, String)>[
      (1, 'orders'),
      (2, 'pos'),
      (3, 'products'),
      (4, 'more'),
    ]) {
      if (!painter.wants(tab.$2)) continue;
      final double along = (tab.$1 + .5) / 5;
      await tester.tapAt(Offset(
          bar.left + bar.width * (isEnglish ? along : 1 - along),
          bar.center.dy));
      await painter.wait(3500);
      await painter.keep(tab.$2);
    }
    for (final MapEntry<String, Widget Function()> page in _pages.entries) {
      await painter.open(page.key, page.value());
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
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

  /// The notice of a product that runs low, which lies over the foot of the first page.
  Future<void> closeTheNotice() async {
    final Finder close = find.descendant(
        of: find.byType(CookiesWidget), matching: find.byType(InkWell));
    if (close.evaluate().isEmpty) return;
    await tester.tap(close.first, warnIfMissed: false);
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
  }
}
