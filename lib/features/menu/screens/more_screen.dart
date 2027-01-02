import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/automation/screens/automation_screen.dart';
import 'package:syriacosmeticsmanger/features/bank_info/screens/bank_info_screen.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/screens/brand_claims_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_jobs_screen.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/inbox_screen.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/screens/clearance_sale_screen.dart';
import 'package:syriacosmeticsmanger/features/control_tower/screens/control_tower_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/coupon_list_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/finance_control/screens/finance_control_screen.dart';
import 'package:syriacosmeticsmanger/features/inventory/screens/inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/menu/domain/way_of_the_app.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/found_ways_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/purse_of_ways_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/road_of_ways_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/shelf_of_ways_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/sign_out_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/small_print_of_ways_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/who_is_here_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/window_of_ways_widget.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_screen.dart';
import 'package:syriacosmeticsmanger/features/product_questions/screens/product_questions_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_view_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/order_report_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/product_report_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/stock_report_screen.dart';
import 'package:syriacosmeticsmanger/features/restock/screens/restock_list_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/returns_screen.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/screens/shared_cards_screen.dart';
import 'package:syriacosmeticsmanger/features/review/screens/product_review_screen.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';
import 'package:syriacosmeticsmanger/features/security/screens/security_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/analytics_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/payouts_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/scorecard_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/verification_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/setting_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_selector_tile.dart';
import 'package:syriacosmeticsmanger/features/vat_management/screens/vat_report_screen.dart';
import 'package:syriacosmeticsmanger/features/wallet/screens/wallet_screen.dart';
import 'package:syriacosmeticsmanger/features/wholesale/screens/wholesale_screen.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// The "more" tab: a cabinet of the shop. Who is here stands on top; under it lie the ways out, by what one wants to do and most used
/// first, each kind in a place of its own shape, with a field that finds one of them by its name.
class MoreScreen extends StatefulWidget {
  /// Switches the dashboard to another tab (POS and product entries live
  /// there now, so those ways select a tab instead of pushing a route).
  final Function(int pageIndex)? onSelectTab;

  /// Whether the market tile is part of the screen: as the shop says when nothing is given.
  final bool? storefrontsEnabled;

  /// What the signed-in role may use; the controller of the app when none is given, and no limit at all when the container has
  /// none — a build whose role screens are off draws every entry, as this screen always did.
  final SellerPermissionController? permissionController;

  /// The platform's offers to the shop; those of the app when none are given. Their entry is drawn only while the platform offers any.
  final PlatformOffersController? platformOffers;

  const MoreScreen({
    super.key,
    this.onSelectTab,
    this.storefrontsEnabled,
    this.permissionController,
    this.platformOffers,
  });

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  final TextEditingController _find = TextEditingController();
  late final PlatformOffersController? _platformOffers =
      widget.platformOffers ??
          (GetIt.instance.isRegistered<PlatformOffersController>()
              ? GetIt.instance<PlatformOffersController>()
              : null);

  static const double _betweenDrawers = 34;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _platformOffers?.load());
  }

  @override
  void dispose() {
    _find.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GetIt locator = GetIt.instance;
    final SellerPermissionController? permissions =
        widget.permissionController ??
            (locator.isRegistered<SellerPermissionController>()
                ? locator<SellerPermissionController>()
                : null);

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[permissions, _platformOffers]),
      builder: (BuildContext context, Widget? child) => _screen(
          permissions?.scope ?? const SellerPermissionScope.unrestricted(),
          permissions),
    );
  }

  Widget _screen(
      SellerPermissionScope scope, SellerPermissionController? permissions) {
    final SplashController splash = Provider.of<SplashController>(context);
    final bool isSellingAtTheTill = (splash.configModel?.hasTheTill ?? false) &&
        Provider.of<ProfileController>(context).userInfoModel?.posActive == 1;

    final List<WayOfTheApp> goods = _goods(scope, permissions);
    final List<WayOfTheApp> orders =
        _orders(scope, isSellingAtTheTill: isSellingAtTheTill);
    final List<WayOfTheApp> money = _money(scope);
    final List<WayOfTheApp> reports = _reports(scope);
    final List<WayOfTheApp> shop = _shop(scope);
    final List<WayOfTheApp> policies = _policies(splash.defaultBusinessPages);
    final bool isFinding = _find.text.trim().isNotEmpty;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('more', context), isBackButtonExist: false),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
            16, 8, 16, Dimensions.floatingNavClearance),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (!isFinding) ...<Widget>[
                WhoIsHereWidget(
                  onTap: () => _push(const ProfileScreenView()),
                  foot: widget.storefrontsEnabled ?? StorefrontConfig.enabled
                      ? const MarketSelectorTile()
                      : null,
                ),
                const SizedBox(height: 16),
              ],
              CustomSearchFieldWidget(
                controller: _find,
                hint: getTranslated('find_in_the_menu', context),
                prefix: Images.iconsSearch,
                iconPressed: () => FocusScope.of(context).unfocus(),
                onChanged: (String _) => setState(() {}),
              ),
              if (isFinding) ...<Widget>[
                const SizedBox(height: 20),
                FoundWaysWidget(
                    typed: _find.text,
                    ways: <String, List<WayOfTheApp>>{
                      'catalog_and_sales': goods,
                      'orders_and_operations': orders,
                      'finance_and_reports': <WayOfTheApp>[
                        ...money,
                        ...reports
                      ],
                      'shop_and_account': shop,
                      'app_and_policies': policies,
                    }),
              ] else ...<Widget>[
                if (goods.isNotEmpty)
                  _drawer('catalog_and_sales', ShelfOfWaysWidget(ways: goods)),
                if (orders.isNotEmpty)
                  _drawer(
                      'orders_and_operations', RoadOfWaysWidget(ways: orders)),
                if (money.isNotEmpty || reports.isNotEmpty)
                  _drawer('finance_and_reports',
                      PurseOfWaysWidget(money: money, reports: reports)),
                _drawer('shop_and_account', WindowOfWaysWidget(ways: shop)),
                if (policies.isNotEmpty)
                  _drawer('app_and_policies',
                      SmallPrintOfWaysWidget(ways: policies)),
                const SizedBox(height: 20),
                _wayOut(),
              ],
            ]),
      ),
    );
  }

  Widget _drawer(String name, Widget ways) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        const SizedBox(height: _betweenDrawers),
        Semantics(
          header: true,
          child: Text(getTranslated(name, context)!,
              style: LavkooType.words(
                  20, FontWeight.w800, LavkooPalette.of(context).text)),
        ),
        const SizedBox(height: 14),
        ways,
      ]);

  Widget _wayOut() {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(spacing: 14, children: <Widget>[
      const Divider(height: 1),
      TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: palette.error,
          minimumSize: const Size.fromHeight(LavkooShape.touch),
          textStyle: LavkooType.words(15, FontWeight.w700),
        ),
        onPressed: () => showLavkooSheet<void>(
            context, (_) => const SignOutConfirmationDialogWidget()),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: Text(getTranslated('logout', context)!),
      ),
      Text('${getTranslated('app_version', context)} ${AppVersion.current}',
          textAlign: TextAlign.center,
          style:
              LavkooType.note.copyWith(fontSize: 13, color: palette.mutedText)),
    ]);
  }

  List<WayOfTheApp> _goods(SellerPermissionScope scope,
          SellerPermissionController? permissions) =>
      <WayOfTheApp>[
        if (scope.allows(SellerScreen.products))
          _tab(Icons.inventory_2_outlined, 'products', 3),
        if (scope.allows(SellerScreen.addProduct))
          _page(Icons.add_box_outlined, 'add_product',
              (_) => const AddProductTabView(fromHome: false)),
        if (scope.allows(SellerScreen.inventory))
          _page(Icons.warehouse_outlined, 'inventory',
              (_) => const InventoryScreen()),
        if (scope.allows(SellerScreen.restock))
          _page(Icons.notifications_active_outlined, 'restock',
              (_) => const RestockListScreen()),
        if (scope.allows(SellerScreen.coupons))
          _page(Icons.confirmation_number_outlined, 'coupons',
              (_) => const CouponListScreen()),
        if ((_platformOffers?.isOffered ?? false) &&
            scope.allows(SellerScreen.platformOffers))
          _page(
              Icons.handshake_outlined,
              'offers_of_the_platform',
              (_) => PlatformOffersScreen(
                  controller: _platformOffers,
                  permissionController: permissions)),
        if (scope.allows(SellerScreen.clearanceSale))
          _page(Icons.local_offer_outlined, 'clearance_sale',
              (_) => const ClearanceSaleScreen()),
        if (scope.allows(SellerScreen.reviews))
          _page(Icons.star_outline_rounded, 'reviews',
              (_) => const ProductReviewScreen()),
        if (scope.allows(SellerScreen.reviews) &&
            (context.read<SplashController>().configModel?.offers('product_questions') ?? false))
          _page(Icons.help_outline_rounded, 'product_questions',
              (_) => const ProductQuestionsScreen()),
        if (scope.allows(SellerScreen.products) &&
            (context.read<SplashController>().configModel?.offers('sellers_have_wholesale_prices') ?? false))
          _page(
              Icons.price_change_outlined,
              'wholesale_prices',
              (_) => WholesaleScreen(
                  mayWrite: scope.allows(SellerScreen.addProduct))),
        if (scope.allows(SellerScreen.products) &&
            (context.read<SplashController>().configModel?.offers('product_cards') ?? false))
          _page(Icons.groups_2_outlined, 'products_others_sell_too',
              (_) => const SharedCardsScreen()),
        if (scope.allows(SellerScreen.brands))
          _page(Icons.copyright_rounded, 'brands',
              (_) => const BrandClaimsScreen()),
        if (scope.allows(SellerScreen.bulkOperations))
          _page(Icons.playlist_add_check_rounded, 'bulk_operations',
              (_) => const BulkJobsScreen()),
        if (scope.allows(SellerScreen.automation))
          _page(Icons.bolt_outlined, 'automation',
              (_) => const AutomationScreen()),
      ];

  List<WayOfTheApp> _orders(SellerPermissionScope scope,
          {required bool isSellingAtTheTill}) =>
      <WayOfTheApp>[
        if (isSellingAtTheTill && scope.allows(SellerScreen.pointOfSale))
          _tab(Icons.point_of_sale_rounded, 'pos', 2),
        if (scope.allows(SellerScreen.deliveryMan))
          _page(Icons.delivery_dining_outlined, 'deliveryman',
              (_) => const DeliveryManSetupScreen()),
        if (scope.allows(SellerScreen.inbox))
          _page(Icons.chat_bubble_outline_rounded, 'inbox',
              (_) => const InboxScreen()),
        if (scope.allows(SellerScreen.refund))
          _page(
              Icons.currency_exchange_rounded,
              'refund',
              (_) => const RefundScreen(
                  fromNotification: false, isBacButtonExist: true)),
        if (scope.allows(SellerScreen.returns))
          _page(Icons.assignment_return_outlined, 'returns',
              (_) => const ReturnsScreen()),
      ];

  List<WayOfTheApp> _money(SellerPermissionScope scope) => <WayOfTheApp>[
        if (scope.allows(SellerScreen.wallet))
          _page(Icons.account_balance_wallet_outlined, 'wallet',
              (_) => const WalletScreen()),
        if (scope.allows(SellerScreen.payouts))
          _page(
              Icons.payments_outlined, 'payouts', (_) => const PayoutsScreen()),
        if (scope.allows(SellerScreen.statement))
          _page(Icons.receipt_long_outlined, 'statement',
              (_) => const StatementScreen()),
        if (scope.allows(SellerScreen.bankInformation))
          _page(Icons.account_balance_outlined, 'bank_info',
              (_) => const BankInfoScreen()),
      ];

  List<WayOfTheApp> _reports(SellerPermissionScope scope) => <WayOfTheApp>[
        if (scope.allows(SellerScreen.analytics))
          _page(Icons.insights_rounded, 'analytics',
              (_) => const AnalyticsScreen()),
        if (scope.allows(SellerScreen.controlTower))
          _page(Icons.track_changes_rounded, 'control_tower',
              (_) => const ControlTowerScreen()),
        if (scope.allows(SellerScreen.orderReport))
          _page(Icons.list_alt_rounded, 'order_report',
              (_) => const OrderReportScreen()),
        if (scope.allows(SellerScreen.productReport))
          _page(Icons.bar_chart_rounded, 'product_report',
              (_) => const ProductReportScreen()),
        if (scope.allows(SellerScreen.stockReport))
          _page(Icons.stacked_bar_chart_rounded, 'stock_report',
              (_) => const StockReportScreen()),
        if (scope.allows(SellerScreen.moneyAndPricing))
          _page(Icons.price_change_outlined, 'money_and_pricing',
              (_) => const FinanceControlScreen()),
        if (scope.allows(SellerScreen.vatManagement))
          _page(Icons.percent_rounded, 'vat_management',
              (_) => const VatReportScreen()),
      ];

  List<WayOfTheApp> _shop(SellerPermissionScope scope) => <WayOfTheApp>[
        if (scope.allows(SellerScreen.myShop))
          _page(
              Icons.storefront_outlined, 'my_shop', (_) => const ShopScreen()),
        _page(
            Icons.settings_outlined, 'settings', (_) => const SettingsScreen()),
        if (scope.allows(SellerScreen.sellerCentre))
          _page(Icons.workspace_premium_outlined, 'seller_center',
              (_) => const ScorecardScreen()),
        if (scope.allows(SellerScreen.verification))
          _page(Icons.verified_user_outlined, 'verification',
              (_) => const VerificationScreen()),
        if (scope.allows(SellerScreen.securityCentre))
          _page(Icons.shield_outlined, 'security_centre',
              (_) => const SecurityScreen()),
      ];

  /// The pages the platform has written; one it has not written has no way to it.
  List<WayOfTheApp> _policies(List<BusinessPageModel>? written) {
    const Map<String, (IconData, String)> pages = <String, (IconData, String)>{
      'terms-and-conditions': (Icons.gavel_rounded, 'terms_and_condition'),
      'privacy-policy': (Icons.privacy_tip_outlined, 'privacy_policy'),
      'refund-policy': (Icons.policy_outlined, 'refund_policy'),
      'return-policy': (Icons.assignment_returned_outlined, 'return_policy'),
      'cancellation-policy': (Icons.event_busy_outlined, 'cancellation_policy'),
      'about-us': (Icons.info_outline_rounded, 'about_us'),
    };

    return <WayOfTheApp>[
      for (final MapEntry<String, (IconData, String)> page in pages.entries)
        if (_pageBySlug(page.key, written) case final BusinessPageModel text)
          _page(
              page.value.$1, page.value.$2, (_) => HtmlViewScreen(page: text)),
    ];
  }

  WayOfTheApp _page(IconData icon, String word, WidgetBuilder page) =>
      WayOfTheApp(
          icon: icon,
          word: getTranslated(word, context)!,
          onTap: () =>
              Navigator.push(context, MaterialPageRoute<void>(builder: page)));

  WayOfTheApp _tab(IconData icon, String word, int index) => WayOfTheApp(
      icon: icon,
      word: getTranslated(word, context)!,
      onTap: () => widget.onSelectTab?.call(index));

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  BusinessPageModel? _pageBySlug(
      String slug, List<BusinessPageModel>? pagesList) {
    for (final BusinessPageModel page
        in pagesList ?? const <BusinessPageModel>[]) {
      if (page.slug == slug) return page;
    }
    return null;
  }
}
