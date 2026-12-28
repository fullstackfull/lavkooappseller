import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';
import 'package:syriacosmeticsmanger/features/automation/screens/automation_screen.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/screens/brand_claims_screen.dart';
import 'package:syriacosmeticsmanger/features/security/screens/security_screen.dart';
import 'package:syriacosmeticsmanger/features/finance_control/screens/finance_control_screen.dart';
import 'package:syriacosmeticsmanger/features/control_tower/screens/control_tower_screen.dart';
import 'package:syriacosmeticsmanger/features/statement/screens/statement_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/returns_screen.dart';
import 'package:syriacosmeticsmanger/features/inventory/screens/inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_jobs_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/bank_info/screens/bank_info_screen.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/inbox_screen.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/screens/clearance_sale_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/coupon_list_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/sign_out_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/screens/platform_offers_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_view_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/restock/screens/restock_list_screen.dart';
import 'package:syriacosmeticsmanger/features/review/screens/product_review_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/analytics_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/order_report_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/product_report_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/screens/stock_report_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/payouts_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/scorecard_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/verification_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/setting_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_selector_tile.dart';
import 'package:syriacosmeticsmanger/features/vat_management/screens/vat_management_screen.dart';
import 'package:syriacosmeticsmanger/features/wallet/screens/wallet_screen.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The "more" tab of the unified shell — the old menu bottom sheet's entries,
/// grouped into sections, with a field that finds one of them by its name.
class MoreScreen extends StatefulWidget {
  /// Switches the dashboard to another tab (POS and product entries live
  /// there now, so those tiles select a tab instead of pushing a route).
  final Function(int pageIndex)? onSelectTab;

  /// Whether the market tile is part of the screen: only in a build with storefronts on.
  final bool storefrontsEnabled;

  /// What the signed-in role may use; the controller of the app when none is given, and no limit at all when the container has
  /// none — a build whose role screens are off draws every entry, as this screen always did.
  final SellerPermissionController? permissionController;

  /// The platform's offers to the shop; those of the app when none are given. Their entry is drawn only while the platform offers any.
  final PlatformOffersController? platformOffers;

  const MoreScreen({
    super.key,
    this.onSelectTab,
    this.storefrontsEnabled = StorefrontConfig.enabled,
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
          context,
          permissions?.scope ?? const SellerPermissionScope.unrestricted(),
          permissions),
    );
  }

  Widget _screen(BuildContext context, SellerPermissionScope scope,
      SellerPermissionController? permissions) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('more', context), isBackButtonExist: false),
      body: Consumer2<SplashController, ProfileController>(
        builder: (context, splashController, profileProvider, _) {
          final ConfigModel? configModel = splashController.configModel;
          final bool isFinding = _find.text.trim().isNotEmpty;

          return ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
                16, 8, 16, Dimensions.floatingNavClearance),
            children: [
              _ProfileCard(
                  onTap: () => _push(context, const ProfileScreenView())),
              const SizedBox(height: 12),
              CustomSearchFieldWidget(
                controller: _find,
                hint: getTranslated('find_in_the_menu', context),
                prefix: Images.iconsSearch,
                iconPressed: () => FocusScope.of(context).unfocus(),
                onChanged: (String _) => setState(() {}),
              ),
              const SizedBox(height: 20),
              if (widget.storefrontsEnabled && !isFinding)
                const MarketSelectorTile(),
              _MenuSection(title: 'shop_and_account', find: _find.text, items: [
                if (scope.allows(SellerScreen.myShop))
                  _Entry(
                    icon: Icons.storefront_outlined,
                    title: getTranslated('my_shop', context),
                    onTap: () => _push(context, const ShopScreen()),
                  ),
                if (scope.allows(SellerScreen.sellerCentre))
                  _Entry(
                    icon: Icons.workspace_premium_outlined,
                    title: getTranslated('seller_center', context),
                    onTap: () => _push(context, const ScorecardScreen()),
                  ),
                if (scope.allows(SellerScreen.verification))
                  _Entry(
                    icon: Icons.verified_user_outlined,
                    title: getTranslated('verification', context),
                    onTap: () => _push(context, const VerificationScreen()),
                  ),
                if (scope.allows(SellerScreen.securityCentre))
                  _Entry(
                    icon: Icons.shield_outlined,
                    title: getTranslated('security_centre', context),
                    onTap: () => _push(context, const SecurityScreen()),
                  ),
                _Entry(
                  icon: Icons.settings_outlined,
                  title: getTranslated('settings', context),
                  onTap: () => _push(context, const SettingsScreen()),
                ),
              ]),
              _MenuSection(
                  title: 'catalog_and_sales',
                  find: _find.text,
                  items: [
                    if (scope.allows(SellerScreen.addProduct))
                      _Entry(
                        icon: Icons.add_box_outlined,
                        title: getTranslated('add_product', context),
                        onTap: () => _push(
                            context, const AddProductTabView(fromHome: false)),
                      ),
                    if (scope.allows(SellerScreen.products))
                      _Entry(
                        icon: Icons.inventory_2_outlined,
                        title: getTranslated('products', context),
                        onTap: () => widget.onSelectTab?.call(3),
                      ),
                    if (scope.allows(SellerScreen.inventory))
                      _Entry(
                        icon: Icons.warehouse_outlined,
                        title: getTranslated('inventory', context),
                        onTap: () => _push(context, const InventoryScreen()),
                      ),
                    if (scope.allows(SellerScreen.restock))
                      _Entry(
                        icon: Icons.notifications_active_outlined,
                        title: getTranslated('restock', context),
                        onTap: () => _push(context, const RestockListScreen()),
                      ),
                    if (scope.allows(SellerScreen.coupons))
                      _Entry(
                        icon: Icons.confirmation_number_outlined,
                        title: getTranslated('coupons', context),
                        onTap: () => _push(context, const CouponListScreen()),
                      ),
                    if ((_platformOffers?.isOffered ?? false) &&
                        scope.allows(SellerScreen.platformOffers))
                      _Entry(
                        icon: Icons.handshake_outlined,
                        title: getTranslated('offers_of_the_platform', context),
                        onTap: () => _push(
                            context,
                            PlatformOffersScreen(
                                controller: _platformOffers,
                                permissionController: permissions)),
                      ),
                    if (scope.allows(SellerScreen.clearanceSale))
                      _Entry(
                        icon: Icons.local_offer_outlined,
                        title: getTranslated('clearance_sale', context),
                        onTap: () =>
                            _push(context, const ClearanceSaleScreen()),
                      ),
                    if (scope.allows(SellerScreen.reviews))
                      _Entry(
                        icon: Icons.star_outline_rounded,
                        title: getTranslated('reviews', context),
                        onTap: () =>
                            _push(context, const ProductReviewScreen()),
                      ),
                    if (scope.allows(SellerScreen.brands))
                      _Entry(
                        icon: Icons.copyright_rounded,
                        title: getTranslated('brands', context),
                        onTap: () => _push(context, const BrandClaimsScreen()),
                      ),
                    if (scope.allows(SellerScreen.bulkOperations))
                      _Entry(
                        icon: Icons.playlist_add_check_rounded,
                        title: getTranslated('bulk_operations', context),
                        onTap: () => _push(context, const BulkJobsScreen()),
                      ),
                    if (scope.allows(SellerScreen.automation))
                      _Entry(
                        icon: Icons.bolt_outlined,
                        title: getTranslated('automation', context),
                        onTap: () => _push(context, const AutomationScreen()),
                      ),
                  ]),
              _MenuSection(
                  title: 'orders_and_operations',
                  find: _find.text,
                  items: [
                    if (configModel?.posActive == 1 &&
                        profileProvider.userInfoModel?.posActive == 1 &&
                        scope.allows(SellerScreen.pointOfSale))
                      _Entry(
                        icon: Icons.point_of_sale_rounded,
                        title: getTranslated('pos', context),
                        onTap: () => widget.onSelectTab?.call(2),
                      ),
                    if (scope.allows(SellerScreen.inbox))
                      _Entry(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: getTranslated('inbox', context),
                        onTap: () => _push(context, const InboxScreen()),
                      ),
                    if (scope.allows(SellerScreen.refund))
                      _Entry(
                        icon: Icons.currency_exchange_rounded,
                        title: getTranslated('refund', context),
                        onTap: () => _push(
                            context,
                            const RefundScreen(
                                fromNotification: false,
                                isBacButtonExist: true)),
                      ),
                    if (scope.allows(SellerScreen.returns))
                      _Entry(
                        icon: Icons.assignment_return_outlined,
                        title: getTranslated('returns', context),
                        onTap: () => _push(context, const ReturnsScreen()),
                      ),
                    if (scope.allows(SellerScreen.deliveryMan))
                      _Entry(
                        icon: Icons.delivery_dining_outlined,
                        title: getTranslated('deliveryman', context),
                        onTap: () =>
                            _push(context, const DeliveryManSetupScreen()),
                      ),
                  ]),
              _MenuSection(
                  title: 'finance_and_reports',
                  find: _find.text,
                  items: [
                    if (scope.allows(SellerScreen.wallet))
                      _Entry(
                        icon: Icons.account_balance_wallet_outlined,
                        title: getTranslated('wallet', context),
                        onTap: () => _push(context, const WalletScreen()),
                      ),
                    if (scope.allows(SellerScreen.payouts))
                      _Entry(
                        icon: Icons.payments_outlined,
                        title: getTranslated('payouts', context),
                        onTap: () => _push(context, const PayoutsScreen()),
                      ),
                    if (scope.allows(SellerScreen.statement))
                      _Entry(
                        icon: Icons.receipt_long_outlined,
                        title: getTranslated('statement', context),
                        onTap: () => _push(context, const StatementScreen()),
                      ),
                    if (scope.allows(SellerScreen.bankInformation))
                      _Entry(
                        icon: Icons.account_balance_outlined,
                        title: getTranslated('bank_info', context),
                        onTap: () => _push(context, const BankInfoScreen()),
                      ),
                    if (scope.allows(SellerScreen.analytics))
                      _Entry(
                        icon: Icons.insights_rounded,
                        title: getTranslated('analytics', context),
                        onTap: () => _push(context, const AnalyticsScreen()),
                      ),
                    if (scope.allows(SellerScreen.controlTower))
                      _Entry(
                        icon: Icons.track_changes_rounded,
                        title: getTranslated('control_tower', context),
                        onTap: () => _push(context, const ControlTowerScreen()),
                      ),
                    if (scope.allows(SellerScreen.moneyAndPricing))
                      _Entry(
                        icon: Icons.price_change_outlined,
                        title: getTranslated('money_and_pricing', context),
                        onTap: () =>
                            _push(context, const FinanceControlScreen()),
                      ),
                    if (scope.allows(SellerScreen.vatManagement))
                      _Entry(
                        icon: Icons.percent_rounded,
                        title: getTranslated('vat_management', context),
                        onTap: () =>
                            _push(context, const VatManagementScreen()),
                      ),
                    if (scope.allows(SellerScreen.orderReport))
                      _Entry(
                        icon: Icons.list_alt_rounded,
                        title: getTranslated('order_report', context),
                        onTap: () => _push(context, const OrderReportScreen()),
                      ),
                    if (scope.allows(SellerScreen.productReport))
                      _Entry(
                        icon: Icons.bar_chart_rounded,
                        title: getTranslated('product_report', context),
                        onTap: () =>
                            _push(context, const ProductReportScreen()),
                      ),
                    if (scope.allows(SellerScreen.stockReport))
                      _Entry(
                        icon: Icons.stacked_bar_chart_rounded,
                        title: getTranslated('stock_report', context),
                        onTap: () => _push(context, const StockReportScreen()),
                      ),
                  ]),
              _MenuSection(
                  title: 'app_and_policies',
                  find: _find.text,
                  holdsMore: true,
                  items: [
                    if (_pageBySlug('terms-and-conditions',
                            splashController.defaultBusinessPages) !=
                        null)
                      _Entry(
                        icon: Icons.gavel_rounded,
                        title: getTranslated('terms_and_condition', context),
                        onTap: () => _push(
                            context,
                            HtmlViewScreen(
                              page: _pageBySlug('terms-and-conditions',
                                  splashController.defaultBusinessPages),
                            )),
                      ),
                    if (_pageBySlug('privacy-policy',
                            splashController.defaultBusinessPages) !=
                        null)
                      _Entry(
                        icon: Icons.privacy_tip_outlined,
                        title: getTranslated('privacy_policy', context),
                        onTap: () => _push(
                            context,
                            HtmlViewScreen(
                              page: _pageBySlug('privacy-policy',
                                  splashController.defaultBusinessPages),
                            )),
                      ),
                    if (_pageBySlug('refund-policy',
                            splashController.defaultBusinessPages) !=
                        null)
                      _Entry(
                        icon: Icons.policy_outlined,
                        title: getTranslated('refund_policy', context),
                        onTap: () => _push(
                            context,
                            HtmlViewScreen(
                              page: _pageBySlug('refund-policy',
                                  splashController.defaultBusinessPages),
                            )),
                      ),
                    if (_pageBySlug('return-policy',
                            splashController.defaultBusinessPages) !=
                        null)
                      _Entry(
                        icon: Icons.assignment_returned_outlined,
                        title: getTranslated('return_policy', context),
                        onTap: () => _push(
                            context,
                            HtmlViewScreen(
                              page: _pageBySlug('return-policy',
                                  splashController.defaultBusinessPages),
                            )),
                      ),
                    if (_pageBySlug('cancellation-policy',
                            splashController.defaultBusinessPages) !=
                        null)
                      _Entry(
                        icon: Icons.event_busy_outlined,
                        title: getTranslated('cancellation_policy', context),
                        onTap: () => _push(
                            context,
                            HtmlViewScreen(
                              page: _pageBySlug('cancellation-policy',
                                  splashController.defaultBusinessPages),
                            )),
                      ),
                    if (_pageBySlug('about-us',
                            splashController.defaultBusinessPages) !=
                        null)
                      _Entry(
                        icon: Icons.info_outline_rounded,
                        title: getTranslated('about_us', context),
                        onTap: () => _push(
                            context,
                            HtmlViewScreen(
                              page: _pageBySlug('about-us',
                                  splashController.defaultBusinessPages),
                            )),
                      ),
                  ]),
              if (!isFinding) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LavkooPalette.of(context).error,
                    side: BorderSide(color: LavkooPalette.of(context).border),
                    minimumSize: const Size.fromHeight(LavkooShape.touch),
                    shape: const StadiumBorder(),
                    textStyle: robotoMedium.copyWith(fontSize: 14.5),
                  ),
                  onPressed: () => showLavkooSheet(
                      context, (_) => const SignOutConfirmationDialogWidget()),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: Text(getTranslated('logout', context) ?? ''),
                ),
                const SizedBox(height: 16),
                Text(
                  'v - ${AppVersion.current}',
                  textAlign: TextAlign.center,
                  style: robotoRegular.copyWith(
                      fontSize: 12.5,
                      color: LavkooPalette.of(context).mutedText),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  BusinessPageModel? _pageBySlug(
      String slug, List<BusinessPageModel>? pagesList) {
    if (pagesList != null) {
      for (BusinessPageModel page in pagesList) {
        if (page.slug == slug) {
          return page;
        }
      }
    }
    return null;
  }
}

/// Who is signed in and which shop is theirs: the way to the profile.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final info = context.watch<ProfileController>().userInfoModel;
    final String name = '${info?.fName ?? ''} ${info?.lName ?? ''}'.trim();

    return LavkooCardWidget(
      onTap: onTap,
      child: Row(children: [
        ClipOval(
            child: CustomImageWidget(
                image: '${info?.imageFullUrl?.path}',
                width: 52,
                height: 52,
                fit: BoxFit.cover)),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (name.isNotEmpty)
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 17, color: palette.text),
            ),
          Text(
            getTranslated('profile', context) ?? '',
            style: robotoRegular.copyWith(
                fontSize: 13.5, color: palette.mutedText),
          ),
        ])),
        Icon(Icons.arrow_forward_rounded, size: 20, color: palette.primary),
      ]),
    );
  }
}

class _Entry {
  const _Entry({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String? title;
  final VoidCallback onTap;
}

class _MenuSection extends StatelessWidget {
  const _MenuSection(
      {required this.title,
      required this.items,
      required this.find,
      this.holdsMore = false});

  final String title;
  final List<_Entry> items;

  /// What the seller typed to find an entry; the whole section when nothing is.
  final String find;

  /// The way out of the app stands under it, so it keeps its name with no entry of its own.
  final bool holdsMore;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final String wanted = find.trim().toLowerCase();
    final List<_Entry> shown = items
        .where((_Entry entry) =>
            (entry.title ?? '').toLowerCase().contains(wanted))
        .toList();
    if (shown.isEmpty && !(holdsMore && wanted.isEmpty)) {
      return const SizedBox();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: holdsMore ? 12 : 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          header: true,
          child: Text(
            getTranslated(title, context)!,
            style: robotoBold.copyWith(
                fontSize: 16, color: LavkooPalette.of(context).text),
          ),
        ),
        const SizedBox(height: _gap),
        LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
          final int columns = (room.maxWidth / 155).floor().clamp(1, 4);
          final double width = (room.maxWidth - _gap * (columns - 1)) / columns;

          return Wrap(spacing: _gap, runSpacing: _gap, children: [
            for (final _Entry entry in shown)
              SizedBox(width: width, child: _EntryTile(entry: entry)),
          ]);
        }),
      ]),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      corner: LavkooShape.inner,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: entry.onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(children: [
          Icon(entry.icon, size: 22, color: palette.primary),
          const SizedBox(width: 10),
          Expanded(
              child: Text(
            entry.title ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: robotoMedium.copyWith(
                fontSize: 13.5, height: 1.3, color: palette.text),
          )),
        ]),
      ),
    );
  }
}
