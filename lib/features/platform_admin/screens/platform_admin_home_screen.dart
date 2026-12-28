import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pages_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_alerts_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_audit_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_banners_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_campaign_drafts_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_coupon_drafts_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_offers_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_own_products_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_product_sets_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_readiness_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_themes_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_configuration_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_report_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_coupons_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_health_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_logistics_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_orders_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_products_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_returns_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sellers_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_sessions_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_level.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_market_notes_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_market_settings_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_seller_task_approvals_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_stock_reviews_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_support_issues_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_sign_out.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_waiting_work.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

enum _Tab {
  overview(Icons.dashboard_outlined, PlatformCapability.overview),
  orders(Icons.receipt_long_outlined, PlatformCapability.orders),
  returns(Icons.assignment_return_outlined, PlatformCapability.returns),
  products(Icons.inventory_2_outlined, PlatformCapability.products),
  inventory(Icons.inventory_outlined, PlatformCapability.inventory),
  sellers(Icons.storefront_outlined, PlatformCapability.sellers),
  logistics(Icons.local_shipping_outlined, PlatformCapability.logistics),
  configuration(Icons.tune_outlined, PlatformCapability.configuration),
  reports(Icons.summarize_outlined, PlatformCapability.reports),
  alerts(Icons.notifications_none_rounded, PlatformCapability.alerts),
  health(Icons.monitor_heart_outlined, PlatformCapability.health),
  sessions(Icons.devices_other_outlined, PlatformCapability.sessions),
  auditLog(Icons.history_rounded, PlatformCapability.audit),

  /// The first tab of the DAILY OPERATIONS class (GCC-20 level 2, L2-1), and the
  /// first of this shell that changes anything but the session itself.
  supportIssues(
    Icons.support_agent_outlined,
    PlatformCapability.supportAssignment,
    PlatformAdminLevel.dailyOperations,
  ),

  /// The second act of the class (GCC-20 level 2, L2-2): asking a seller to review
  /// the stock of one of their products. It writes no stock.
  stockReviews(
    Icons.fact_check_outlined,
    PlatformCapability.stockReviews,
    PlatformAdminLevel.dailyOperations,
  ),

  /// The fourth act of the class (GCC-20 level 2, L2-4): one market's operational
  /// log -- the handover note one operator leaves the next. Nothing is derived
  /// from a note.
  marketNotes(
    Icons.sticky_note_2_outlined,
    PlatformCapability.marketNotes,
    PlatformAdminLevel.dailyOperations,
  ),

  /// The fifth act of the class (GCC-20 level 2, L2-5): one of three NAMED
  /// operational settings of one market. The scope is the server's, and the screen
  /// shows what it deliberately cannot change as well as what it can.
  marketSettings(
    Icons.tune_outlined,
    PlatformCapability.marketSettings,
    PlatformAdminLevel.dailyOperations,
  ),

  /// The sixth and last act of the class (GCC-20 level 2, L2-6): the platform's
  /// decision about one shop's DELEGATED tasks. A decision GRANTS NOTHING -- it
  /// makes the shop owner's own delegation necessary and no longer sufficient.
  sellerTaskApprovals(
    Icons.assignment_turned_in_outlined,
    PlatformCapability.sellerTaskApprovals,
    PlatformAdminLevel.dailyOperations,
  ),

  /// What one market still lacks before it is sold in (F-036). It is only read.
  readiness(Icons.checklist_rounded, PlatformCapability.marketReadiness),

  /// The shop front of one market (F-036, F-037, F-048). What changes a price, a stock or what customers see is agreed to
  /// with what stands now beside what it becomes; a new offer, coupon, campaign or set of products begins switched off.
  ownProducts(
    Icons.shopping_bag_outlined,
    PlatformCapability.ownProducts,
    PlatformAdminLevel.dailyOperations,
  ),
  banners(
    Icons.view_carousel_outlined,
    PlatformCapability.banners,
    PlatformAdminLevel.dailyOperations,
  ),
  offers(
    Icons.bolt_outlined,
    PlatformCapability.offers,
    PlatformAdminLevel.dailyOperations,
  ),
  coupons(
    Icons.confirmation_number_outlined,
    PlatformCapability.coupons,
    PlatformAdminLevel.dailyOperations,
  ),
  couponDrafts(
    Icons.local_offer_outlined,
    PlatformCapability.couponDrafts,
    PlatformAdminLevel.dailyOperations,
  ),
  campaignDrafts(
    Icons.campaign_outlined,
    PlatformCapability.campaignDrafts,
    PlatformAdminLevel.dailyOperations,
  ),
  productSets(
    Icons.collections_bookmark_outlined,
    PlatformCapability.productSets,
    PlatformAdminLevel.dailyOperations,
  ),
  themes(
    Icons.palette_outlined,
    PlatformCapability.themes,
    PlatformAdminLevel.dailyOperations,
  );

  const _Tab(this.icon, this.capability, [this.level = PlatformAdminLevel.monitor]);

  /// The tab that shows where an alert leads. A market is shown by its card, which is on the overview.
  static _Tab ofPlace(PlatformAlertPlace place) => switch (place) {
        PlatformAlertPlace.market => _Tab.overview,
        PlatformAlertPlace.orders => _Tab.orders,
        PlatformAlertPlace.returns => _Tab.returns,
        PlatformAlertPlace.products => _Tab.products,
        PlatformAlertPlace.inventory => _Tab.inventory,
        PlatformAlertPlace.sellers => _Tab.sellers,
      };

  final IconData icon;

  /// The part of the API the tab is made of: without it in the grant, the tab is not offered.
  final PlatformCapability capability;

  /// The CLASS of act the tab belongs to. A capability is not a level: an operator
  /// may hold the key to a part of the API and not be of the class that acts in
  /// it, which the server answers with a 403 of its own, so a tab whose actions
  /// belong to a class is offered only to a grant of that class. Monitoring is
  /// what every tab before this one belongs to.
  final PlatformAdminLevel level;

  /// Whether the tab is one of [PlatformAdminParts], and so needs what they are asked through.
  bool get isOfTheParts => index >= readiness.index;

  String title(BuildContext context) => switch (this) {
        _Tab.overview => getTranslated('overview', context)!,
        _Tab.orders => getTranslated('orders', context)!,
        _Tab.returns => getTranslated('returns', context)!,
        _Tab.products => getTranslated('products', context)!,
        _Tab.inventory => getTranslated('inventory', context)!,
        _Tab.sellers => getTranslated('sellers', context)!,
        _Tab.logistics => getTranslated('shipping', context)!,
        _Tab.configuration => getTranslated('settings', context)!,
        _Tab.reports => getTranslated('reports', context)!,
        _Tab.alerts => getTranslated('platform_admin_alerts', context)!,
        _Tab.health => getTranslated('platform_admin_health', context)!,
        _Tab.sessions => getTranslated('sessions', context)!,
        _Tab.auditLog => getTranslated('platform_admin_audit_log', context)!,
        _Tab.supportIssues => getTranslated('platform_admin_support_issues', context)!,
        _Tab.stockReviews => getTranslated('platform_admin_stock_reviews', context)!,
        _Tab.marketNotes => getTranslated('platform_admin_market_notes', context)!,
        _Tab.marketSettings => getTranslated('platform_admin_market_settings', context)!,
        _Tab.sellerTaskApprovals => getTranslated('platform_admin_seller_task_approvals', context)!,
        _Tab.readiness => getTranslated('platform_admin_market_readiness', context)!,
        _Tab.ownProducts => getTranslated('platform_admin_own_products', context)!,
        _Tab.banners => getTranslated('platform_admin_banners', context)!,
        _Tab.offers => getTranslated('platform_admin_offers', context)!,
        _Tab.coupons => getTranslated('platform_admin_coupons', context)!,
        _Tab.productSets => getTranslated('platform_admin_product_sets', context)!,
        _Tab.couponDrafts => getTranslated('platform_admin_coupon_drafts', context)!,
        _Tab.campaignDrafts => getTranslated('platform_admin_campaign_drafts', context)!,
        _Tab.themes => getTranslated('platform_admin_themes', context)!,
      };
}

/// The five families the parts of the platform are found under when there are more of them than the bar can hold.
enum _Family {
  trade(<_Tab>[
    _Tab.overview,
    _Tab.orders,
    _Tab.returns,
    _Tab.products,
    _Tab.inventory,
    _Tab.sellers,
    _Tab.logistics,
  ]),
  watch(<_Tab>[_Tab.alerts, _Tab.health, _Tab.reports, _Tab.configuration]),
  daily(<_Tab>[
    _Tab.supportIssues,
    _Tab.stockReviews,
    _Tab.marketNotes,
    _Tab.marketSettings,
    _Tab.sellerTaskApprovals,
    _Tab.readiness,
  ]),
  shopFront(<_Tab>[
    _Tab.ownProducts,
    _Tab.banners,
    _Tab.offers,
    _Tab.coupons,
    _Tab.couponDrafts,
    _Tab.campaignDrafts,
    _Tab.productSets,
    _Tab.themes,
  ]),
  access(<_Tab>[_Tab.sessions, _Tab.auditLog]);

  const _Family(this.tabs);

  final List<_Tab> tabs;

  String name(BuildContext context) => switch (this) {
        trade => getTranslated('platform_admin_family_trade', context)!,
        watch => getTranslated('platform_admin_family_watch', context)!,
        daily => getTranslated('platform_admin_family_daily', context)!,
        shopFront => getTranslated('platform_admin_family_shop_front', context)!,
        access => getTranslated('platform_admin_family_access', context)!,
      };
}

/// The platform admin's own home: the screens of the shell, one tab each, and only the ones the grant includes.
///
/// Up to five of them stand in the bar. With more, the bar keeps the ones an operator returns to all day and its last
/// place opens all the others, sorted by what they are for.
///
/// A tab is built, and asks for its figures, the first time it is opened; the
/// ones that were not opened cost nothing. When the app comes back after a long
/// time away, what had been held has been thrown away, and the tab in front asks
/// again; so it does when what the grant includes changed. A part of the API
/// the server stops including takes its tab with it, and the admin lands on the
/// first one that is left. An alert opens the list it leads to, narrowed to what it
/// counted, or the overview of its market, and the alert counts of a market card open
/// the alerts of that market.
///
/// Below the bar: when the grant ends, if it does, and the warning that few recovery
/// codes are left, if they are. Signing out is on the sessions tab; a grant without
/// it gets a way out in the bar, because the server never withholds one.
class PlatformAdminHomeScreen extends StatefulWidget {
  /// Whether the alerts are shown first, which is what a push of the platform opens.
  final bool atAlerts;

  const PlatformAdminHomeScreen({super.key, this.atAlerts = false});

  @override
  State<PlatformAdminHomeScreen> createState() => _PlatformAdminHomeScreenState();
}

class _PlatformAdminHomeScreenState extends State<PlatformAdminHomeScreen> with WidgetsBindingObserver {
  late final PlatformAdminController _controller;
  PlatformAdminParts? _parts;

  /// Counts the times everything held was thrown away. A page that was open on a part goes with what it showed.
  int _restarts = 0;
  late int _seenAccessEpoch;
  _Tab? _current;
  final Set<_Tab> _opened = <_Tab>{};

  /// The parts that were in front before this one, the latest last. The back button of the phone walks them before it leaves.
  final List<_Tab> _trail = <_Tab>[];

  /// The tabs the grant includes, in their order.
  List<_Tab> get _tabs => <_Tab>[
        for (final _Tab tab in _Tab.values)
          if (_controller.can(tab.capability) && _controller.isAtLeast(tab.level))
            if (!tab.isOfTheParts || _parts != null) tab,
      ];

  @override
  void initState() {
    super.initState();
    _controller = Provider.of<PlatformAdminController>(context, listen: false);
    if (_controller.partServices case final PlatformAdminPartServices services) {
      _parts = PlatformAdminParts(session: _controller, services: services);
    }
    WidgetsBinding.instance.addObserver(this);
    _seenAccessEpoch = _controller.accessEpoch;
    final List<_Tab> tabs = _tabs;
    _current = widget.atAlerts && tabs.contains(_Tab.alerts) ? _Tab.alerts : tabs.firstOrNull;
    if (_current != null) _opened.add(_current!);
    _controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCurrent());
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    WidgetsBinding.instance.removeObserver(this);
    _parts?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      _controller.onAppBackgrounded();
    } else if (state == AppLifecycleState.resumed) {
      _resumed();
    }
  }

  Future<void> _resumed() async {
    final bool thrownAway = await _controller.onAppResumed();
    if (!thrownAway || !mounted) return;

    _parts?.forget();
    setState(() => _restarts++);
    _loadCurrent();
  }

  /// The grant changed under the admin: the tab they were on may be gone, and what the tab in front held may have been thrown away.
  void _onControllerChanged() {
    final bool accessChanged = _controller.accessEpoch != _seenAccessEpoch;
    _seenAccessEpoch = _controller.accessEpoch;

    final List<_Tab> tabs = _tabs;
    final _Tab? previous = _current;
    final _Tab? kept = tabs.contains(previous) ? previous : tabs.firstOrNull;

    if (kept != previous) {
      setState(() {
        _current = kept;
        if (kept != null) _opened.add(kept);
      });
    }
    if (kept != null && (accessChanged || kept != previous)) _load(kept);
  }

  void _loadCurrent() {
    final _Tab? current = _current;
    if (current != null) _load(current);
  }

  void _load(_Tab tab) {
    switch (tab) {
      case _Tab.overview:
        _controller.loadOverview();
        _parts?.trends.load();
      case _Tab.orders:
        _controller.loadOrders();
      case _Tab.returns:
        _controller.loadReturns();
      case _Tab.products:
        _controller.loadProducts();
      case _Tab.inventory:
        _controller.loadInventory();
      case _Tab.sellers:
        _controller.loadSellers();
      case _Tab.logistics:
        _controller.loadLogistics();
      case _Tab.configuration:
        _controller.loadConfiguration();
      case _Tab.reports:
        _controller.loadReport();
      case _Tab.alerts:
        _controller.loadAlerts();
        // The phones the alerts are pushed to belong to this part of the API
        // too, and are asked for beside them rather than on opening a screen of
        // their own.
        _controller.loadDevices();
      case _Tab.health:
        _controller.loadHealth();
      case _Tab.sessions:
        _controller.loadSessions();
      case _Tab.auditLog:
        _controller.loadAuditLog();
      case _Tab.supportIssues:
        _controller.loadSupportIssues();
      case _Tab.stockReviews:
        _controller.loadStockReviews();
      case _Tab.marketNotes:
        _controller.loadMarketNotes();
      case _Tab.marketSettings:
        _controller.loadMarketSettings();
      case _Tab.sellerTaskApprovals:
        _controller.loadSellerTaskApprovals();
      case _Tab.readiness:
        _parts!.readiness.load();
      case _Tab.ownProducts:
        _parts!.ownProducts.load();
      case _Tab.banners:
        _parts!.banners.load();
      case _Tab.offers:
        _parts!.offers.load();
      case _Tab.coupons:
        _parts!.coupons.load();
      case _Tab.productSets:
        _parts!.productSets.load();
      case _Tab.couponDrafts:
        _parts!.couponDrafts.load();
      case _Tab.campaignDrafts:
        _parts!.campaignDrafts.load();
      case _Tab.themes:
        _parts!.themes.load();
    }
  }

  void _open(_Tab tab) {
    setState(() {
      if (_current != null && _current != tab) {
        _trail
          ..remove(_current)
          ..add(_current!);
      }
      _current = tab;
      _opened.add(tab);
    });
    _load(tab);
  }

  /// The part that was in front before, for a back that no page inside this part has taken.
  void _back() {
    if (_hasAPageInside()) return;

    setState(() {
      _trail.removeWhere((_Tab tab) => !_tabs.contains(tab));
      if (_trail.isNotEmpty) _current = _trail.removeLast();
    });
  }

  bool _hasAPageInside() {
    bool isFound = false;
    void look(Element element) {
      if (isFound) return;
      isFound = element.widget is PlatformInsidePage && Visibility.of(element);
      element.visitChildren(look);
    }

    context.visitChildElements(look);

    return isFound;
  }

  /// Goes where an alert leads: the controller puts its market in view and narrows its list, and the tab shows it.
  void _follow(PlatformDeepLink link) {
    _controller.follow(link);
    _open(_Tab.ofPlace(link.place));
  }

  /// Every alert of the market is shown, whatever severity was being looked at: the
  /// card said how many there are, and the list must be able to show that many.
  void _openAlertsOf(String market, {String? severity}) {
    _controller.selectMarket(market);
    _controller.selectAlertSeverity(severity);
    _open(_Tab.alerts);
  }

  /// The places where the work the overview counts is done, of the ones the grant includes. A list is narrowed to what was
  /// counted where the server has a name for that.
  Map<PlatformWork, VoidCallback> get _doors {
    final String market = _controller.market;
    final Map<PlatformWork, (_Tab, VoidCallback)> ways = <PlatformWork, (_Tab, VoidCallback)>{
      PlatformWork.alerts: (_Tab.alerts, () => _openAlertsOf(market)),
      PlatformWork.criticalAlerts: (_Tab.alerts, () => _openAlertsOf(market, severity: PlatformSeverity.critical)),
      PlatformWork.warnings: (_Tab.alerts, () => _openAlertsOf(market, severity: PlatformSeverity.warning)),
      PlatformWork.fulfilment: (_Tab.orders, () => _open(_Tab.orders)),
      PlatformWork.refunds: (
        _Tab.returns,
        () => _follow(PlatformDeepLink.ofCounted(
            place: PlatformAlertPlace.returns, market: market, condition: 'awaiting_approval'))
      ),
      PlatformWork.soldOut: (
        _Tab.products,
        () => _follow(PlatformDeepLink.ofCounted(
            place: PlatformAlertPlace.products, market: market, condition: 'zero_stock'))
      ),
    };
    final List<_Tab> tabs = _tabs;

    return <PlatformWork, VoidCallback>{
      for (final MapEntry<PlatformWork, (_Tab, VoidCallback)> way in ways.entries)
        if (tabs.contains(way.value.$1)) way.key: way.value.$2,
    };
  }

  Widget _screenOf(_Tab tab) => switch (tab) {
        _Tab.overview =>
          PlatformAdminOverviewScreen(onOpenAlerts: _openAlertsOf, trends: _parts?.trends, doors: _doors),
        _Tab.orders => const PlatformAdminOrdersScreen(),
        _Tab.returns => const PlatformAdminReturnsScreen(),
        _Tab.products => const PlatformAdminProductsScreen(),
        _Tab.inventory => const PlatformAdminInventoryScreen(),
        _Tab.sellers => const PlatformAdminSellersScreen(),
        _Tab.logistics => const PlatformAdminLogisticsScreen(),
        _Tab.configuration => const PlatformAdminConfigurationScreen(),
        _Tab.reports => const PlatformAdminReportScreen(),
        _Tab.alerts => PlatformAdminAlertsScreen(onOpen: _follow),
        _Tab.health => const PlatformAdminHealthScreen(),
        _Tab.sessions => const PlatformAdminSessionsScreen(),
        _Tab.auditLog => const PlatformAdminAuditScreen(),
        _Tab.supportIssues => const PlatformAdminSupportIssuesScreen(),
        _Tab.stockReviews => const PlatformAdminStockReviewsScreen(),
        _Tab.marketNotes => const PlatformAdminMarketNotesScreen(),
        _Tab.marketSettings => const PlatformAdminMarketSettingsScreen(),
        _Tab.sellerTaskApprovals => const PlatformAdminSellerTaskApprovalsScreen(),
        _Tab.readiness => PlatformAdminReadinessScreen(part: _parts!.readiness),
        _Tab.ownProducts => PlatformAdminOwnProductsScreen(
            key: ValueKey<String>('ownProducts $_restarts'), part: _parts!.ownProducts, figures: _parts!.figures),
        _Tab.offers =>
          PlatformAdminOffersScreen(key: ValueKey<String>('offers $_restarts'), part: _parts!.offers),
        _Tab.coupons =>
          PlatformAdminCouponsScreen(key: ValueKey<String>('coupons $_restarts'), part: _parts!.coupons),
        _Tab.productSets =>
          PlatformAdminProductSetsScreen(key: ValueKey<String>('productSets $_restarts'), part: _parts!.productSets),
        _Tab.banners => PlatformAdminBannersScreen(key: ValueKey<String>('banners $_restarts'), part: _parts!.banners),
        _Tab.couponDrafts =>
          PlatformAdminCouponDraftsScreen(key: ValueKey<String>('couponDrafts $_restarts'), part: _parts!.couponDrafts),
        _Tab.campaignDrafts =>
          PlatformAdminCampaignDraftsScreen(key: ValueKey<String>('campaignDrafts $_restarts'), part: _parts!.campaignDrafts),
        _Tab.themes => PlatformAdminThemesScreen(key: ValueKey<String>('themes $_restarts'), part: _parts!.themes),
      };

  static const int _mostInTheBar = 5;

  /// What stands in the bar when the grant holds more parts than it has places for.
  static const List<_Tab> _daily = <_Tab>[_Tab.overview, _Tab.orders, _Tab.alerts, _Tab.sellers];

  List<_Tab> _inTheBar(List<_Tab> tabs) {
    if (tabs.length <= _mostInTheBar) return tabs;

    return <_Tab>{..._daily.where(tabs.contains), ...tabs}.take(_mostInTheBar - 1).toList();
  }

  Future<void> _chooseAPart(List<_Tab> tabs) async {
    final _Tab? chosen = await showLavkooSheet<_Tab>(
      context,
      (BuildContext sheetContext) => LavkooSheetWidget(
        title: getTranslated('platform_admin_all_parts', sheetContext)!,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final _Family family in _Family.values)
            if (family.tabs.any(tabs.contains)) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 10),
                child: Text(family.name(sheetContext),
                    style: robotoBold.copyWith(fontSize: 14, color: LavkooPalette.of(sheetContext).mutedText)),
              ),
              _Parts(
                tabs: family.tabs.where(tabs.contains).toList(),
                current: _current,
                onOpen: (_Tab tab) => Navigator.pop(sheetContext, tab),
              ),
              const SizedBox(height: 12),
            ],
        ]),
      ),
    );
    if (chosen != null && mounted) _open(chosen);
  }

  Future<void> _confirmSignOut() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => CustomConfirmationDialogWidget(
        title: getTranslated('logout', dialogContext)!,
        description: getTranslated('platform_admin_sign_out_question', dialogContext)!,
        yesButtonText: getTranslated('confirm', dialogContext)!,
        noButtonText: getTranslated('cancel', dialogContext)!,
        onYesPressed: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (confirmed != true || !mounted) return;

    await signOutOfPlatformAdmin(context, _controller);
  }

  @override
  Widget build(BuildContext context) {
    final PlatformAdminController controller = context.watch<PlatformAdminController>();
    final List<_Tab> tabs = _tabs;
    final _Tab? current = tabs.contains(_current) ? _current : tabs.firstOrNull;
    final DateTime? grantEnd = controller.profile?.grantExpiresAt;
    final int? recoveryCodesLeft = controller.recoveryCodesWarning;
    final List<_Tab> bar = _inTheBar(tabs);
    final bool hasMore = bar.length < tabs.length;
    final bool isElsewhere = current != null && !bar.contains(current);

    return Provider<PlatformAdminParts?>.value(
      value: _parts,
      child: PopScope(
        canPop: !_trail.any(tabs.contains),
        onPopInvokedWithResult: (bool didPop, _) {
          if (!didPop) _back();
        },
        child: Scaffold(
          appBar: CustomAppBarWidget(
            onBackPressed: () => Navigator.maybePop(context),
            title: current?.title(context) ?? getTranslated('platform_admin_title', context),
            isAction: !tabs.contains(_Tab.sessions),
            isTooltip: true,
            widget: tabs.contains(_Tab.sessions)
                ? null
                : LavkooRoundButtonWidget(
                    icon: Icons.logout_rounded,
                    label: getTranslated('logout', context)!,
                    size: 44,
                    onTap: _confirmSignOut,
                  ),
          ),
          body: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) => Column(children: [
              // What is said above the screens may take no more than two fifths of the room, and scrolls when it would: a large text must not push the screen off the phone.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.4),
                child: SingleChildScrollView(
                  child: Column(children: [
                    if (grantEnd != null) _AccessEnds(end: grantEnd),
                    if (recoveryCodesLeft != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall, Dimensions.paddingSizeDefault, 0),
                        child: PlatformAdminNote(
                          text: PlatformAdminTexts.recoveryCodesLow(context, recoveryCodesLeft),
                          icon: Icons.key_outlined,
                          onDismiss: controller.dismissRecoveryWarning,
                        ),
                      ),
                  ]),
                ),
              ),
              Expanded(
                child: current == null
                    ? const _NoAccess()
                    : LavkooPagesWidget(
                        shown: tabs.indexOf(current),
                        pages: [
                          for (final _Tab tab in tabs) _opened.contains(tab) ? _screenOf(tab) : const SizedBox.shrink()
                        ],
                      ),
              ),
            ]),
          ),
          // A bar with fewer than two places to go has nothing to choose between.
          bottomNavigationBar: tabs.length < 2
              ? null
              : LavkooNavBarWidget(
                  currentIndex: isElsewhere ? bar.length : bar.indexOf(current!),
                  onTap: (int index) => index < bar.length ? _open(bar[index]) : _chooseAPart(tabs),
                  places: <LavkooNavPlace>[
                    for (final _Tab tab in bar)
                      LavkooNavPlace(
                          icon: tab.icon,
                          label: tab.title(context),
                          count: tab == _Tab.alerts ? controller.overview?.alertsWaiting : null),
                    if (hasMore) LavkooNavPlace(icon: Icons.apps_rounded, label: getTranslated('more', context)!),
                  ],
                ),
        ),
      ),
    );
  }
}

/// The parts of one family, two to a line.
class _Parts extends StatelessWidget {
  final List<_Tab> tabs;
  final _Tab? current;
  final ValueChanged<_Tab> onOpen;

  const _Parts({required this.tabs, required this.current, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isLarge = MediaQuery.textScalerOf(context).scale(10) > 13;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final _Tab tab in tabs)
          SizedBox(
            width: isLarge ? room.maxWidth : ((room.maxWidth - 8) / 2).floorToDouble(),
            child: Semantics(
              button: true,
              selected: tab == current,
              child: Material(
                color: tab == current ? palette.primary : palette.surfaceAlt.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(LavkooShape.inner),
                child: InkWell(
                  borderRadius: BorderRadius.circular(LavkooShape.inner),
                  onTap: () => onOpen(tab),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 60),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(children: [
                        Icon(tab.icon, size: 22, color: tab == current ? palette.onPrimary : palette.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(tab.title(context),
                              style: robotoMedium.copyWith(
                                  fontSize: 14,
                                  height: 1.35,
                                  color: tab == current ? palette.onPrimary : palette.text)),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// When the grant ends. A line under the bar, in the quiet colour, and there only for a grant that has an end.
class _AccessEnds extends StatelessWidget {
  final DateTime end;

  const _AccessEnds({required this.end});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeExtraSmall),
      child: Row(children: [
        Icon(Icons.event_available_outlined, size: Dimensions.iconSizeSmall, color: Theme.of(context).hintColor),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Expanded(
          child: Text(
            '${getTranslated('platform_admin_access_ends', context)!}: ${PlatformAdminTexts.moment(end)}',
            style: robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor),
          ),
        ),
      ]),
    );
  }
}

/// A grant that includes no part of the API at all: there is nothing to show, and the way out is in the bar.
class _NoAccess extends StatelessWidget {
  const _NoAccess();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: PlatformAdminEmpty(
        icon: Icons.lock_outline,
        text: getTranslated('platform_admin_no_access', context)!,
      ),
    );
  }
}
