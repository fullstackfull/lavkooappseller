import 'dart:convert';
import 'dart:io';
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
import 'package:syriacosmeticsmanger/features/auth/screens/otp_verification_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/registration_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/info_field_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/reset_password_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/inbox_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/coupon_list_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/widgets/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/product_filter_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_list_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/cookies_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/order_report_screen.dart';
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
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('groons.web.app/print'),
        (MethodCall call) async => switch (call.method) {
              'connectionstatus' => true,
              'pairedbluetooths' => <String>['Till printer#00:11:22:33:44:55'],
              _ => false,
            });
    await tester.enterText(
        find.byType(TextField).at(0), 'seller-one@example.test');
    await tester.enterText(
        find.byType(TextField).at(1), 'password-of-the-test');
    await painter.open('forgotten', const ForgotPasswordScreen());
    await painter.open(
        'code', const VerificationScreen('+966500000000', session: null));
    await painter.open(
        'new-password',
        const ResetPasswordWidget(
            mobileNumber: '+966500000000', otp: '123456'));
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
        for (final int product in <int>[0, 1]) {
          await tester.tap(find.byIcon(Icons.add_circle).at(product),
              warnIfMissed: false);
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
          phoneNumber: '+966500000001',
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
