import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_export_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_level.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_session_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_stock_review_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_service_interface.dart';

enum PlatformAdminStage {
  /// Looking for the session a previous launch left, and asking who it belongs to.
  restoring,

  /// The session was there but could not be checked: no connection, or the API is not ready.
  restoreFailed,

  signedOut,
  signingIn,

  /// The password was accepted and no session exists yet: a code is wanted. What the API gave for it is held
  /// by the controller, in memory, until the code opens a session or the step is left.
  secondFactor,
  signedIn,
}

typedef _OverviewKey = ({String market, int? windowDays});
typedef _HealthKey = ({String market, int? windowDays});
typedef _ReportKey = ({String market, int? windowDays});
typedef _AlertsKey = ({String market, String? severity});

/// What each list is kept by. The market always, the window where the answer has
/// one, and what an alert narrowed the list to: the rows an alert counted are
/// another answer than the whole list, and neither may be shown for the other.
typedef _OrdersKey = ({String market, int? windowDays, PlatformListNarrowing? narrowing});
typedef _ReturnsKey = ({String market, int? windowDays, PlatformListNarrowing? narrowing});

/// The products of a market are kept without a window, where the orders and the
/// returns are kept with one: that answer carries none, so there is nothing for
/// its key to hold.
typedef _ProductsKey = ({String market, PlatformListNarrowing? narrowing});

/// What a market's stock is promised to is kept without a window too, for the
/// same reason: that answer carries none either.
typedef _InventoryKey = ({String market, PlatformListNarrowing? narrowing});

/// A market's shops are kept without a window, for the reason its stock is.
typedef _SellersKey = ({String market, PlatformListNarrowing? narrowing});

class _AlertList {
  final List<PlatformAlertModel> items;
  final int lastPage;
  final int total;
  final bool hasMore;

  const _AlertList({required this.items, required this.lastPage, required this.total, required this.hasMore});
}

/// A list of one market's rows as far as it has been read: a drill-down's page
/// and the page after it.
///
/// No total, because those answers give none: the server says whether there is
/// more and never counts the rows behind it, so this list can offer another page
/// and must not claim to know how many there are. The alerts list keeps its own
/// holder, because that answer DOES carry a total.
class _PagedList<T> {
  final List<T> items;
  final int lastPage;
  final bool hasMore;

  const _PagedList({required this.items, required this.lastPage, required this.hasMore});
}

/// The platform admin principal: who is signed in, and the state of every screen
/// of the shell.
///
/// One controller for one principal, created when the shell is opened and gone
/// when it is left. Everything it holds is in memory, keyed by what was asked,
/// and none of it is ever written down.
///
/// What is held is thrown away, and not merely hidden, when the market changes,
/// when the session ends or is refused, when the viewer's scope or the parts of the
/// API the grant includes change, and when
/// the app has been in the background for longer than [backgroundGrace]. An
/// answer that was still on its way when that happened is dropped when it
/// arrives: [_marketEpoch] and [_sessionEpoch] say which answers still belong.
///
/// The second step of the sign-in is held here too. The challenge the API gives for it, and the code
/// an admin types, are secrets that are good for nothing else: they are kept in memory only, are never
/// handed to a screen, and are gone the moment the step ends, however it ends.
class PlatformAdminController with ChangeNotifier {
  /// With this many recovery codes left or fewer, the admin is told to ask for new ones.
  static const int recoveryCodesWarnedAt = 2;

  final PlatformAdminServiceInterface platformAdminServiceInterface;
  final Duration backgroundGrace;
  final DateTime Function() _now;

  /// The clock everything of the shell goes by.
  DateTime get now => _now();

  /// How this build reads the phone's push token, for registering it with the
  /// alerts. A build that was given none answers null: there is then nothing to
  /// send, and the button is not offered.
  ///
  /// It is handed in rather than read here because no file of this feature may
  /// name the push service -- `platform_admin_source_rules_test` forbids it, so
  /// that the shell can never subscribe a phone to a topic of its own choosing.
  /// Whose token it is is the app's business; which topics it gets is the
  /// server's.
  final Future<String?> Function() _readPushToken;

  /// What this build runs on, which decides whether the server would take it at
  /// all. Overridden only by a test: a widget test runs on neither phone.
  final TargetPlatform _buildPlatform;

  /// What the daily management is asked through. A shell that was handed none offers none of its parts.
  final PlatformAdminPartServices? partServices;

  PlatformAdminController({
    required this.platformAdminServiceInterface,
    this.partServices,
    this.backgroundGrace = const Duration(minutes: 5),
    DateTime Function()? now,
    Future<String?> Function()? readPushToken,
    TargetPlatform? buildPlatform,
  })  : _now = now ?? DateTime.now,
        _readPushToken = readPushToken ?? _noPushToken,
        _buildPlatform = buildPlatform ?? defaultTargetPlatform;

  /// What a build with no push service reads: nothing, and never an exception.
  static Future<String?> _noPushToken() async => null;

  bool _disposed = false;

  /// Bumped when the markets a viewer looks at change: answers of an earlier one are stale.
  int _marketEpoch = 0;

  /// Bumped when everything held is thrown away: answers of an earlier one are stale.
  int _sessionEpoch = 0;

  PlatformAdminStage _stage = PlatformAdminStage.restoring;
  PlatformAdminStage get stage => _stage;

  PlatformAdminProfile? _profile;
  PlatformAdminProfile? get profile => _profile;
  bool get isRestricted => _profile?.isRestricted ?? true;

  /// Whether the grant includes this part of the API, as the server last said. Nothing is included for nobody.
  bool can(PlatformCapability capability) => _profile?.can(capability) ?? false;

  /// Whether the grant is of a CLASS that reaches acts of [needed] (GCC-20).
  ///
  /// Beside [can] and not folded into it, because the two are different questions
  /// and the server asks both: an operator may hold the key to a part of the API
  /// and not be of the class that acts in it. A level this build has never heard
  /// of reaches nothing, which is what the server does with such a row too.
  bool isAtLeast(PlatformAdminLevel needed) => _profile?.isAtLeast(needed) ?? false;

  /// Counts the times what the viewer may see or do changed, so that a screen can tell that what it holds was thrown away.
  int _accessEpoch = 0;
  int get accessEpoch => _accessEpoch;
  bool _refreshingProfile = false;

  PlatformAdminFailure? _signInFailure;
  PlatformAdminFailure? get signInFailure => _signInFailure;

  PlatformAdminFailure? _restoreFailure;
  PlatformAdminFailure? get restoreFailure => _restoreFailure;

  /// A session that was open has been ended by the server, or has run out.
  bool _sessionEnded = false;
  bool get sessionEnded => _sessionEnded;

  PlatformAdminMfaChallenge? _challenge;
  int _triesLeft = PlatformAdminMfaChallenge.maxTries;
  bool _verifyingSecondFactor = false;
  PlatformAdminFailure? _secondFactorFailure;
  DateTime? _secondFactorWaitEndsAt;
  PlatformAdminSecondFactorEnd? _secondFactorEnd;

  /// The ways the API takes a code for the second step that is open. None when none is.
  Set<PlatformAdminMfaMethod> get secondFactorMethods => _challenge?.methods ?? const <PlatformAdminMfaMethod>{};

  /// How many wrong codes the second step still takes, counted here from the refusals the API gave.
  int get secondFactorTriesLeft => _triesLeft;
  bool get isVerifyingSecondFactor => _verifyingSecondFactor;

  /// Why the last code did not open a session. A refusal says nothing of why, so nor does this.
  PlatformAdminFailure? get secondFactorFailure => _secondFactorFailure;

  /// Why the second step was left without a session, until the next sign-in starts.
  PlatformAdminSecondFactorEnd? get secondFactorEnd => _secondFactorEnd;

  /// How long the API asked the second step to wait. Null when it did not, or when the wait is over.
  Duration? get secondFactorWait {
    final DateTime? end = _secondFactorWaitEndsAt;
    if (end == null) return null;

    final Duration left = end.difference(_now());
    return left > Duration.zero ? left : null;
  }

  /// How long until the second step has to look again by itself: the wait ends, or the challenge does.
  Duration? get secondFactorNextCheck {
    final DateTime? challengeEnd = _challenge?.expiresAt;
    final Duration? untilChallengeEnds = challengeEnd?.difference(_now());
    final Duration? wait = secondFactorWait;

    final List<Duration> pending = <Duration>[
      if (wait != null) wait,
      if (untilChallengeEnds != null && untilChallengeEnds > Duration.zero) untilChallengeEnds,
    ];
    return pending.isEmpty ? null : pending.reduce((Duration left, Duration right) => left < right ? left : right);
  }

  int? _recoveryCodesLeft;
  bool _recoveryWarningDismissed = false;

  /// How many recovery codes are left, once that is few enough to say so and the admin has not put the warning away.
  int? get recoveryCodesWarning {
    final int? left = _recoveryCodesLeft;
    return left != null && left <= recoveryCodesWarnedAt && !_recoveryWarningDismissed ? left : null;
  }

  String _market = PlatformMarketCode.all;
  String get market => _market;

  /// The alert's way the viewer followed last, where it led to a list. That list
  /// shows the rows the alert counted until the viewer asks for all of them or
  /// leaves the market.
  ///
  /// It is a choice of the viewer's, as the severity of the alerts is, and not an
  /// answer: it outlives answers that are thrown away.
  PlatformDeepLink? _followed;

  /// What an alert narrowed this list to, or null while the list shows everything.
  PlatformListNarrowing? narrowingOf(PlatformAlertPlace place) =>
      _followed?.place == place ? _followed!.narrowing : null;

  /// How many days the overview counts, or null for the window the server chooses.
  int? _windowDays;
  int? get windowDays => _windowDays;

  PlatformMarketDirectory? _directory;

  /// The server refused the directory of markets for a part the grant leaves out, which the list the app holds did not say.
  bool _directoryRefused = false;
  List<PlatformMarketModel> get markets => _directory?.markets ?? const <PlatformMarketModel>[];
  PlatformMarketModel? marketInfo(String code) => _directory?.marketOf(code);

  /// There is no directory to wait for: the grant does not include it, or the server has just refused it.
  bool get _directoryUnavailable => !can(PlatformCapability.markets) || _directoryRefused;

  /// The markets the viewer can choose between: those the directory lists, or, where the grant does not include
  /// the directory, those the grant names.
  List<String> get marketCodes {
    final PlatformMarketDirectory? directory = _directory;
    if (directory != null) return directory.codes;

    return _directoryUnavailable ? _profile?.markets ?? const <String>[] : const <String>[];
  }

  final Map<_OverviewKey, PlatformOverviewModel> _overviews = <_OverviewKey, PlatformOverviewModel>{};
  _OverviewKey? _loadingOverview;
  PlatformAdminFailure? _overviewFailure;

  _OverviewKey get _overviewKey => (market: _market, windowDays: _windowDays);
  PlatformOverviewModel? get overview => _overviews[_overviewKey];
  bool get isLoadingOverview => _loadingOverview == _overviewKey;
  PlatformAdminFailure? get overviewFailure => _overviewFailure;

  /// Whether the overview can be drawn: the market the viewer asked about and the
  /// facts about every market are both here, or the facts are not to be had.
  bool get hasOverview => overview != null && (_directory != null || _directoryUnavailable);

  final Map<_HealthKey, PlatformHealthModel> _health = <_HealthKey, PlatformHealthModel>{};

  _HealthKey? _loadingHealth;

  PlatformAdminFailure? _healthFailure;

  _HealthKey get _healthKey => (market: _market, windowDays: _windowDays);
  PlatformHealthModel? get health => _health[_healthKey];
  bool get isLoadingHealth => _loadingHealth == _healthKey;
  PlatformAdminFailure? get healthFailure => _healthFailure;
  bool get hasHealth => health != null;

  final Map<_AlertsKey, _AlertList> _alerts = <_AlertsKey, _AlertList>{};
  String? _alertSeverity;
  _AlertsKey? _loadingAlerts;
  bool _loadingMoreAlerts = false;
  PlatformAdminFailure? _alertsFailure;

  _AlertsKey get _alertsKey => (market: _market, severity: _alertSeverity);
  String? get alertSeverity => _alertSeverity;
  List<PlatformAlertModel> get alerts => _alerts[_alertsKey]?.items ?? const <PlatformAlertModel>[];
  bool get hasAlertList => _alerts.containsKey(_alertsKey);
  int get alertsTotal => _alerts[_alertsKey]?.total ?? 0;
  bool get alertsHaveMore => _alerts[_alertsKey]?.hasMore ?? false;
  bool get isLoadingAlerts => _loadingAlerts == _alertsKey;
  bool get isLoadingMoreAlerts => _loadingMoreAlerts;
  PlatformAdminFailure? get alertsFailure => _alertsFailure;

  final Map<_OrdersKey, _PagedList<PlatformOrderModel>> _orders = <_OrdersKey, _PagedList<PlatformOrderModel>>{};
  _OrdersKey? _loadingOrders;
  bool _loadingMoreOrders = false;
  PlatformAdminFailure? _ordersFailure;

  /// The condition of an alert brings the days the alert was counted over, so
  /// the window of the shell is no part of the question while one is on.
  _OrdersKey get _ordersKey {
    final PlatformListNarrowing? narrowing = narrowingOf(PlatformAlertPlace.orders);
    return (market: _market, windowDays: narrowing?.condition == null ? _windowDays : null, narrowing: narrowing);
  }

  List<PlatformOrderModel> get orders => _orders[_ordersKey]?.items ?? const <PlatformOrderModel>[];
  bool get hasOrderList => _orders.containsKey(_ordersKey);
  bool get ordersHaveMore => _orders[_ordersKey]?.hasMore ?? false;
  bool get isLoadingOrders => _loadingOrders == _ordersKey;
  bool get isLoadingMoreOrders => _loadingMoreOrders;
  PlatformAdminFailure? get ordersFailure => _ordersFailure;

  /// The orders of a market are of ONE market. While every market is in view
  /// there is nothing to ask for: the server would refuse it with a 422, so the
  /// screen says which market it wants instead of showing a refusal it brought
  /// on itself.
  bool get ordersNeedOneMarket => _market == PlatformMarketCode.all;

  /// The window the orders in view cover, as the server resolved it.
  PlatformWindowModel? get ordersWindow => _ordersPage?.window;

  /// The moment the orders in view were worked out.
  DateTime? get ordersGeneratedAt => _ordersPage?.generatedAt;

  /// What was said about each list beside its rows, kept by the same key: the
  /// days and the moment of one list are not those of another.
  final Map<_OrdersKey, PlatformOrderPage> _ordersEnvelopes = <_OrdersKey, PlatformOrderPage>{};

  PlatformOrderPage? get _ordersPage => _ordersEnvelopes[_ordersKey];

  final Map<_ReturnsKey, _PagedList<PlatformReturnModel>> _returns = <_ReturnsKey, _PagedList<PlatformReturnModel>>{};
  _ReturnsKey? _loadingReturns;
  bool _loadingMoreReturns = false;
  PlatformAdminFailure? _returnsFailure;

  _ReturnsKey get _returnsKey =>
      (market: _market, windowDays: _windowDays, narrowing: narrowingOf(PlatformAlertPlace.returns));
  List<PlatformReturnModel> get returns => _returns[_returnsKey]?.items ?? const <PlatformReturnModel>[];
  bool get hasReturnList => _returns.containsKey(_returnsKey);
  bool get returnsHaveMore => _returns[_returnsKey]?.hasMore ?? false;
  bool get isLoadingReturns => _loadingReturns == _returnsKey;
  bool get isLoadingMoreReturns => _loadingMoreReturns;
  PlatformAdminFailure? get returnsFailure => _returnsFailure;

  /// The returns of a market are of ONE market, for the reason its orders are.
  bool get returnsNeedOneMarket => _market == PlatformMarketCode.all;

  /// The window the returns in view cover, as the server resolved it.
  PlatformWindowModel? get returnsWindow => _returnsPage?.window;

  /// The moment the returns in view were worked out.
  DateTime? get returnsGeneratedAt => _returnsPage?.generatedAt;

  final Map<_ReturnsKey, PlatformReturnPage> _returnsEnvelopes = <_ReturnsKey, PlatformReturnPage>{};

  PlatformReturnPage? get _returnsPage => _returnsEnvelopes[_returnsKey];

  final Map<_ProductsKey, _PagedList<PlatformProductModel>> _products =
      <_ProductsKey, _PagedList<PlatformProductModel>>{};
  _ProductsKey? _loadingProducts;
  bool _loadingMoreProducts = false;
  PlatformAdminFailure? _productsFailure;

  _ProductsKey get _productsKey => (market: _market, narrowing: narrowingOf(PlatformAlertPlace.products));
  List<PlatformProductModel> get products => _products[_productsKey]?.items ?? const <PlatformProductModel>[];
  bool get hasProductList => _products.containsKey(_productsKey);
  bool get productsHaveMore => _products[_productsKey]?.hasMore ?? false;
  bool get isLoadingProducts => _loadingProducts == _productsKey;
  bool get isLoadingMoreProducts => _loadingMoreProducts;
  PlatformAdminFailure? get productsFailure => _productsFailure;

  /// The products of a market are of ONE market, for the reason its orders are.
  bool get productsNeedOneMarket => _market == PlatformMarketCode.all;

  /// The moment the products in view were worked out. There is no window beside
  /// it: this answer carries none.
  DateTime? get productsGeneratedAt => _productsPage?.generatedAt;

  final Map<_ProductsKey, PlatformProductPage> _productsEnvelopes = <_ProductsKey, PlatformProductPage>{};

  PlatformProductPage? get _productsPage => _productsEnvelopes[_productsKey];

  final Map<_InventoryKey, _PagedList<PlatformInventoryRow>> _inventory =
      <_InventoryKey, _PagedList<PlatformInventoryRow>>{};
  _InventoryKey? _loadingInventory;
  bool _loadingMoreInventory = false;
  PlatformAdminFailure? _inventoryFailure;

  _InventoryKey get _inventoryKey => (market: _market, narrowing: narrowingOf(PlatformAlertPlace.inventory));
  List<PlatformInventoryRow> get inventory => _inventory[_inventoryKey]?.items ?? const <PlatformInventoryRow>[];
  bool get hasInventoryList => _inventory.containsKey(_inventoryKey);
  bool get inventoryHaveMore => _inventory[_inventoryKey]?.hasMore ?? false;
  bool get isLoadingInventory => _loadingInventory == _inventoryKey;
  bool get isLoadingMoreInventory => _loadingMoreInventory;
  PlatformAdminFailure? get inventoryFailure => _inventoryFailure;

  /// What a market's stock is promised to is of ONE market, for the reason its orders are.
  bool get inventoryNeedOneMarket => _market == PlatformMarketCode.all;

  /// The moment the counts in view were worked out. No window beside it: this
  /// answer carries none.
  DateTime? get inventoryGeneratedAt => _inventoryPage?.generatedAt;

  /// Whether this installation keeps stock holds at all, as the answer in view
  /// said. Null while no answer is held: a screen with nothing to show must not
  /// say that a half is unrecorded before the server has said so.
  bool? get inventoryHoldsRecorded => _inventoryPage?.holdsRecorded;

  /// Whether this installation keeps shared stock pools at all, read the same way.
  bool? get inventoryPoolsRecorded => _inventoryPage?.poolsRecorded;

  /// The server's own word for why the list in view is empty, where it gave one.
  String? get inventoryReason => _inventoryPage?.reason;

  final Map<_InventoryKey, PlatformInventoryPage> _inventoryEnvelopes = <_InventoryKey, PlatformInventoryPage>{};

  PlatformInventoryPage? get _inventoryPage => _inventoryEnvelopes[_inventoryKey];

  final Map<_SellersKey, _PagedList<PlatformSellerModel>> _sellers =
      <_SellersKey, _PagedList<PlatformSellerModel>>{};
  _SellersKey? _loadingSellers;
  bool _loadingMoreSellers = false;
  PlatformAdminFailure? _sellersFailure;

  _SellersKey get _sellersKey => (market: _market, narrowing: narrowingOf(PlatformAlertPlace.sellers));
  List<PlatformSellerModel> get sellers => _sellers[_sellersKey]?.items ?? const <PlatformSellerModel>[];
  bool get hasSellerList => _sellers.containsKey(_sellersKey);
  bool get sellersHaveMore => _sellers[_sellersKey]?.hasMore ?? false;
  bool get isLoadingSellers => _loadingSellers == _sellersKey;
  bool get isLoadingMoreSellers => _loadingMoreSellers;
  PlatformAdminFailure? get sellersFailure => _sellersFailure;

  /// A market's shops are of ONE market, for the reason its orders are.
  bool get sellersNeedOneMarket => _market == PlatformMarketCode.all;

  /// The moment the shops in view were worked out. No window beside it.
  DateTime? get sellersGeneratedAt => _sellersPage?.generatedAt;

  /// How many of this market's live products the platform sells itself, which is
  /// not one of the shops. Null while no answer is held.
  int? get inHouseProducts => _sellersPage?.inHouseProducts;

  /// Who may work in this market, as the answer in view said. Null while none is
  /// held: a screen must not say that a scope is unrecorded before the server has
  /// said so.
  PlatformEmployeeScope? get marketEmployees => _sellersPage?.employees;
  PlatformShopPrincipalScope? get marketShopPrincipals => _sellersPage?.shopPrincipals;

  final Map<_SellersKey, PlatformSellerPage> _sellersEnvelopes = <_SellersKey, PlatformSellerPage>{};

  PlatformSellerPage? get _sellersPage => _sellersEnvelopes[_sellersKey];

  /// Whether one market can deliver is held per MARKET and nothing else: it is a
  /// state with no page to keep and no window to key by, so there is no paged
  /// list here and no envelope apart from the answer itself.
  final Map<String, PlatformLogisticsState> _logistics = <String, PlatformLogisticsState>{};
  String? _loadingLogistics;
  PlatformAdminFailure? _logisticsFailure;

  PlatformLogisticsState? get logistics => _logistics[_market];
  bool get hasLogistics => _logistics.containsKey(_market);
  bool get isLoadingLogistics => _loadingLogistics == _market;
  PlatformAdminFailure? get logisticsFailure => _logisticsFailure;

  /// Whether a market can deliver is of ONE market, for the reason its orders
  /// are.
  bool get logisticsNeedOneMarket => _market == PlatformMarketCode.all;

  /// How ONE market is set up, held per MARKET: a state with no page and no
  /// window, as its delivery is.
  final Map<String, PlatformConfigurationState> _configuration = <String, PlatformConfigurationState>{};
  String? _loadingConfiguration;
  PlatformAdminFailure? _configurationFailure;

  PlatformConfigurationState? get configuration => _configuration[_market];
  bool get hasConfiguration => _configuration.containsKey(_market);
  bool get isLoadingConfiguration => _loadingConfiguration == _market;
  PlatformAdminFailure? get configurationFailure => _configurationFailure;

  /// How a market is set up is of ONE market: there is no configuration of all
  /// of them to answer.
  bool get configurationNeedOneMarket => _market == PlatformMarketCode.all;

  /// ONE market's summary over a window, held per market AND window: the fourth
  /// answer whose figures change with the days, and the first of those with no
  /// rows to page through.
  final Map<_ReportKey, PlatformReportState> _reports = <_ReportKey, PlatformReportState>{};
  _ReportKey? _loadingReport;
  PlatformAdminFailure? _reportFailure;

  _ReportKey get _reportKey => (market: _market, windowDays: _windowDays);

  PlatformReportState? get report => _reports[_reportKey];
  bool get hasReport => _reports.containsKey(_reportKey);
  bool get isLoadingReport => _loadingReport == _reportKey;
  PlatformAdminFailure? get reportFailure => _reportFailure;

  /// A summary is of ONE market: money of six markets in six currencies is not
  /// one answer, and the server refuses to pretend it is.
  bool get reportNeedOneMarket => _market == PlatformMarketCode.all;

  List<PlatformSessionModel>? _sessions;
  bool _loadingSessions = false;
  int? _endingSessionId;
  bool _endingOtherSessions = false;
  PlatformAdminFailure? _sessionsFailure;

  List<PlatformSessionModel>? get sessions => _sessions;
  bool get isLoadingSessions => _loadingSessions;
  int? get endingSessionId => _endingSessionId;
  bool get isEndingOtherSessions => _endingOtherSessions;
  PlatformAdminFailure? get sessionsFailure => _sessionsFailure;

  PlatformDeviceList? _devices;
  bool _loadingDevices = false;
  bool _registeringDevice = false;
  int? _forgettingDeviceId;
  PlatformAdminFailure? _devicesFailure;
  PlatformDeviceObstacle? _deviceObstacle;
  int? _thisPhoneId;

  PlatformDeviceList? get deviceList => _devices;
  List<PlatformDeviceModel> get devices => _devices?.devices ?? const <PlatformDeviceModel>[];
  bool get hasDevices => _devices != null;
  bool get isLoadingDevices => _loadingDevices;
  bool get isRegisteringDevice => _registeringDevice;
  int? get forgettingDeviceId => _forgettingDeviceId;
  PlatformAdminFailure? get devicesFailure => _devicesFailure;

  /// Why this phone cannot be registered, where something has shown that it
  /// cannot. Null until a reason is known, which for a missing token is only
  /// after the push service has been asked.
  PlatformDeviceObstacle? get deviceObstacle => _deviceObstacle;

  /// The id of the phone THIS app run registered, or null.
  ///
  /// The server never answers a push token back, so a row of the list cannot be
  /// recognised as this phone from the answer alone. What the app may honestly
  /// mark is the row whose id its OWN registration returned, in this run; a row
  /// registered before the app was last started is left unmarked rather than
  /// guessed at.
  int? get thisPhoneId => _thisPhoneId;

  /// Whether this build could be registered at all: the server takes `android`
  /// and `ios` and refuses the rest, so a build that is neither is not offered
  /// the button instead of being sent to a 422 it could have predicted.
  bool get canRegisterThisDevice => PlatformDevicePlatform.ofBuild(_buildPlatform) != null;

  bool _exporting = false;
  bool _steppingUp = false;
  PlatformAdminFailure? _exportFailure;
  PlatformAdminFailure? _stepUpFailure;
  DateTime? _stepUpFreshUntil;

  bool get isExporting => _exporting;
  bool get isSteppingUp => _steppingUp;
  PlatformAdminFailure? get exportFailure => _exportFailure;

  /// Why the code just typed was not accepted, or null. A refusal here does NOT
  /// end the session: the token is good, and only the file is still refused.
  PlatformAdminFailure? get stepUpFailure => _stepUpFailure;

  /// Whether the file was refused for want of a recent proof of the second
  /// factor, which is the one refusal of this shell that the screen it happened
  /// on can clear: a code, and then the same request again.
  bool get exportNeedsStepUp => _exportFailure?.kind == PlatformAdminFailureKind.stepUpRequired;

  /// Until when the proof just made counts, as the server said. Null until a
  /// step-up has been made, and null for a server that asks for no second factor
  /// -- there is nothing to count down.
  DateTime? get stepUpFreshUntil => _stepUpFreshUntil;

  List<PlatformAuditLine>? _auditLines;
  int _auditPage = 0;
  bool _auditHasMore = false;
  bool _loadingAudit = false;
  bool _loadingMoreAudit = false;
  PlatformAdminFailure? _auditFailure;

  List<PlatformAuditLine>? get auditLines => _auditLines;
  bool get auditHasMore => _auditHasMore;
  bool get isLoadingAudit => _loadingAudit;
  bool get isLoadingMoreAudit => _loadingMoreAudit;
  PlatformAdminFailure? get auditFailure => _auditFailure;

  /// The support issues of ONE market, and the assignment of one of them (GCC-20
  /// level 2, L2-1).
  ///
  /// The market is the shell's own, chosen with the same selector as everywhere
  /// else, and `all` asks for nothing: the server refuses it with a 422, so the
  /// screen asks the viewer to choose a market instead of sending a word that
  /// cannot be answered. What is held is thrown away when the market changes, so
  /// one market's issues are never shown under another's name.
  List<PlatformSupportIssueModel>? _supportIssues;
  String? _supportIssuesMarket;
  int _supportIssuesPage = 0;
  int _supportIssuesTotal = 0;
  bool _supportIssuesHaveMore = false;
  bool _loadingSupportIssues = false;
  bool _loadingMoreSupportIssues = false;
  PlatformAdminFailure? _supportIssuesFailure;

  /// The issue an assignment is being made for, so one row alone shows that it is
  /// in flight. Null while none is.
  int? _assigningIssueId;
  PlatformAdminFailure? _assignmentFailure;

  List<PlatformSupportIssueModel>? get supportIssues => _supportIssues;
  int get supportIssuesTotal => _supportIssuesTotal;
  bool get supportIssuesHaveMore => _supportIssuesHaveMore;
  bool get isLoadingSupportIssues => _loadingSupportIssues;
  bool get isLoadingMoreSupportIssues => _loadingMoreSupportIssues;
  PlatformAdminFailure? get supportIssuesFailure => _supportIssuesFailure;
  int? get assigningIssueId => _assigningIssueId;
  PlatformAdminFailure? get assignmentFailure => _assignmentFailure;

  /// Whether this part needs the viewer to choose one market before it can ask
  /// for anything at all.
  bool get supportIssuesNeedOneMarket => _market == PlatformMarketCode.all;

  /// Whether the assignment was refused for want of a recent proof of the second
  /// factor -- the one refusal the screen it happened on can clear, with a code
  /// and then the same request again.
  bool get assignmentNeedsStepUp => _assignmentFailure?.kind == PlatformAdminFailureKind.stepUpRequired;

  /// The stock reviews of ONE market, and the asking of a new one (GCC-20 level 2,
  /// L2-2). The market is the shell's own, and `all` asks for nothing.
  List<PlatformStockReviewModel>? _stockReviews;
  String? _stockReviewsMarket;
  int _stockReviewsPage = 0;
  int _stockReviewsTotal = 0;
  bool _stockReviewsHaveMore = false;
  bool _loadingStockReviews = false;
  bool _loadingMoreStockReviews = false;
  PlatformAdminFailure? _stockReviewsFailure;

  /// The product an ask is being made about, so one row alone shows that it is in
  /// flight. Null while none is.
  int? _askingAboutProductId;
  PlatformAdminFailure? _askFailure;

  List<PlatformStockReviewModel>? get stockReviews => _stockReviews;
  int get stockReviewsTotal => _stockReviewsTotal;
  bool get stockReviewsHaveMore => _stockReviewsHaveMore;
  bool get isLoadingStockReviews => _loadingStockReviews;
  bool get isLoadingMoreStockReviews => _loadingMoreStockReviews;
  PlatformAdminFailure? get stockReviewsFailure => _stockReviewsFailure;
  int? get askingAboutProductId => _askingAboutProductId;
  PlatformAdminFailure? get askFailure => _askFailure;

  bool get stockReviewsNeedOneMarket => _market == PlatformMarketCode.all;

  /// Whether the ask was refused for want of a recent proof of the second factor.
  bool get askNeedsStepUp => _askFailure?.kind == PlatformAdminFailureKind.stepUpRequired;

  /// The alert whose things are being asked for, so one row alone shows that it
  /// is in flight. Null while none is.
  String? _openingAlertId;
  PlatformAdminFailure? _openAlertFailure;

  String? get openingAlertId => _openingAlertId;

  /// Why the last alert that was opened led nowhere. One that is over is of kind
  /// [PlatformAdminFailureKind.alertNotFound].
  PlatformAdminFailure? get openAlertFailure => _openAlertFailure;

  /// The alert an acknowledgement is being recorded for, so one row alone shows
  /// that it is in flight. Null while none is (L2-3).
  String? _acknowledgingAlertId;
  PlatformAdminFailure? _acknowledgeFailure;

  String? get acknowledgingAlertId => _acknowledgingAlertId;
  PlatformAdminFailure? get acknowledgeFailure => _acknowledgeFailure;

  /// Whether the acknowledgement was refused for want of a recent proof of the
  /// second factor.
  bool get acknowledgeNeedsStepUp => _acknowledgeFailure?.kind == PlatformAdminFailureKind.stepUpRequired;

  /// Whether this operator may record that they have seen an alert: the capability
  /// AND the class, both, because a monitor holding the key reaches nothing.
  bool get canAcknowledgeAlerts =>
      can(PlatformCapability.alertAcknowledgement) && isAtLeast(PlatformAdminLevel.dailyOperations);

  /// ONE market's operational log, and the writing of a note on it (GCC-20 level 2,
  /// L2-4). The market is the shell's own, and `all` asks for nothing.
  List<PlatformMarketNoteModel>? _marketNotes;
  String? _marketNotesMarket;
  int _marketNotesPage = 0;
  int _marketNotesTotal = 0;
  bool _marketNotesHaveMore = false;
  bool _loadingMarketNotes = false;
  bool _loadingMoreMarketNotes = false;
  bool _writingMarketNote = false;
  PlatformAdminFailure? _marketNotesFailure;
  PlatformAdminFailure? _writeNoteFailure;

  List<PlatformMarketNoteModel>? get marketNotes => _marketNotes;
  int get marketNotesTotal => _marketNotesTotal;
  bool get marketNotesHaveMore => _marketNotesHaveMore;
  bool get isLoadingMarketNotes => _loadingMarketNotes;
  bool get isLoadingMoreMarketNotes => _loadingMoreMarketNotes;
  bool get isWritingMarketNote => _writingMarketNote;
  PlatformAdminFailure? get marketNotesFailure => _marketNotesFailure;
  PlatformAdminFailure? get writeNoteFailure => _writeNoteFailure;

  bool get marketNotesNeedOneMarket => _market == PlatformMarketCode.all;

  /// Whether the note was refused for want of a recent proof of the second factor.
  bool get writeNoteNeedsStepUp => _writeNoteFailure?.kind == PlatformAdminFailureKind.stepUpRequired;

  /// Whether this operator may write on a market's log: the capability AND the
  /// class, both, because a monitor holding the key reaches nothing.
  bool get canWriteMarketNotes =>
      can(PlatformCapability.marketNotes) && isAtLeast(PlatformAdminLevel.dailyOperations);

  /// ONE market's operational settings, and the changing of one (GCC-20 level 2,
  /// L2-5). The market is the shell's own, and `all` asks for nothing.
  PlatformMarketSettingsPage? _marketSettings;
  String? _marketSettingsMarket;
  bool _loadingMarketSettings = false;
  String? _changingSetting;
  PlatformAdminFailure? _marketSettingsFailure;
  PlatformAdminFailure? _changeSettingFailure;

  PlatformMarketSettingsPage? get marketSettings => _marketSettings;
  bool get isLoadingMarketSettings => _loadingMarketSettings;
  String? get changingSetting => _changingSetting;
  PlatformAdminFailure? get marketSettingsFailure => _marketSettingsFailure;
  PlatformAdminFailure? get changeSettingFailure => _changeSettingFailure;

  bool get marketSettingsNeedOneMarket => _market == PlatformMarketCode.all;

  /// Whether the change was refused for want of a recent proof of the second factor.
  bool get changeSettingNeedsStepUp => _changeSettingFailure?.kind == PlatformAdminFailureKind.stepUpRequired;

  /// Whether this operator may change one: the capability AND the class, both.
  bool get canChangeMarketSettings =>
      can(PlatformCapability.marketSettings) && isAtLeast(PlatformAdminLevel.dailyOperations);

  /// ONE market's decisions about its shops' DELEGATED tasks, and the taking of
  /// one (GCC-20 level 2, L2-6). The market is the shell's own, and `all` asks for
  /// nothing.
  ///
  /// **A decision grants nothing.** The tasks are already keys of a shop's own
  /// permission catalogue; an approval lets a permission the shop's OWNER already
  /// delegated go on applying, and withholding one only narrows.
  List<PlatformSellerTaskApprovalModel>? _sellerTaskApprovals;
  PlatformSellerTaskApprovalPage? _sellerTaskApprovalScope;
  String? _sellerTaskApprovalsMarket;
  int _sellerTaskApprovalsPage = 0;
  int _sellerTaskApprovalsTotal = 0;
  bool _sellerTaskApprovalsHaveMore = false;
  bool _loadingSellerTaskApprovals = false;
  bool _loadingMoreSellerTaskApprovals = false;
  bool _decidingSellerTask = false;
  PlatformAdminFailure? _sellerTaskApprovalsFailure;
  PlatformAdminFailure? _decideSellerTaskFailure;

  List<PlatformSellerTaskApprovalModel>? get sellerTaskApprovals => _sellerTaskApprovals;

  /// The scope the server declares: the tasks with their sentences, the two
  /// decisions, what is deliberately out of scope, and whether a decision is
  /// enforced at all today.
  PlatformSellerTaskApprovalPage? get sellerTaskApprovalScope => _sellerTaskApprovalScope;

  int get sellerTaskApprovalsTotal => _sellerTaskApprovalsTotal;
  bool get sellerTaskApprovalsHaveMore => _sellerTaskApprovalsHaveMore;
  bool get isLoadingSellerTaskApprovals => _loadingSellerTaskApprovals;
  bool get isLoadingMoreSellerTaskApprovals => _loadingMoreSellerTaskApprovals;
  bool get isDecidingSellerTask => _decidingSellerTask;
  PlatformAdminFailure? get sellerTaskApprovalsFailure => _sellerTaskApprovalsFailure;
  PlatformAdminFailure? get decideSellerTaskFailure => _decideSellerTaskFailure;

  bool get sellerTaskApprovalsNeedOneMarket => _market == PlatformMarketCode.all;

  /// Whether the decision was refused for want of a recent proof of the second factor.
  bool get decideSellerTaskNeedsStepUp =>
      _decideSellerTaskFailure?.kind == PlatformAdminFailureKind.stepUpRequired;

  /// Whether this operator may take one: the capability AND the class, both.
  bool get canDecideSellerTasks =>
      can(PlatformCapability.sellerTaskApprovals) && isAtLeast(PlatformAdminLevel.dailyOperations);

  DateTime? _backgroundedAt;

  Future<void> restoreSession() async {
    _stage = PlatformAdminStage.restoring;
    _restoreFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformAdminProfile?> result = await platformAdminServiceInterface.restore();
    final PlatformAdminFailure? failure = result.failure;
    final PlatformAdminProfile? restored = result.value;

    if (failure == null && restored != null) {
      _applyProfile(restored);
      _stage = PlatformAdminStage.signedIn;
    } else if (failure == null) {
      _stage = PlatformAdminStage.signedOut;
    } else if (failure.kind == PlatformAdminFailureKind.unauthenticated) {
      _sessionEnded = true;
      _stage = PlatformAdminStage.signedOut;
    } else {
      _restoreFailure = failure;
      _stage = PlatformAdminStage.restoreFailed;
    }
    notifyListeners();
  }

  /// True when the admin is signed in. On failure [signInFailure] says why. A good password that is not
  /// enough on its own is neither: the stage is then [PlatformAdminStage.secondFactor].
  Future<bool> signIn({required String email, required String password, required String deviceName}) async {
    if (_stage == PlatformAdminStage.signingIn) return false;

    _stage = PlatformAdminStage.signingIn;
    _signInFailure = null;
    _sessionEnded = false;
    _secondFactorEnd = null;
    notifyListeners();

    final PlatformAdminResult<PlatformAdminSignInStep> result = await platformAdminServiceInterface.signIn(
      email: email,
      password: password,
      deviceName: deviceName,
    );

    switch (result.value) {
      case PlatformAdminSessionOpened(:final PlatformAdminSignIn signIn):
        return _enter(signIn);
      case PlatformAdminSecondFactorWanted(:final PlatformAdminMfaChallenge challenge):
        _resetSecondFactor();
        _challenge = challenge.isOver(_now()) ? challenge.withoutEnd() : challenge;
        _stage = PlatformAdminStage.secondFactor;
        notifyListeners();
        return false;
      case null:
        _signInFailure = result.failure;
        _stage = PlatformAdminStage.signedOut;
        notifyListeners();
        return false;
    }
  }

  /// True when the code opened a session. Otherwise [secondFactorFailure] says that it did not, or the second step is
  /// over and [secondFactorEnd] says why: its challenge ran out, or every try it allows was used.
  ///
  /// A code the API refuses uses one try of the challenge, which the API counts too; five of them and the admin
  /// starts again from the password. A call that never got an answer, and one the API throttled, use none.
  Future<bool> verifySecondFactor({required PlatformAdminMfaMethod method, required String code}) async {
    final PlatformAdminMfaChallenge? challenge = _challenge;
    if (_stage != PlatformAdminStage.secondFactor || challenge == null || _verifyingSecondFactor) return false;
    if (secondFactorWait != null) return false;

    if (challenge.isOver(_now())) {
      _endSecondFactor(PlatformAdminSecondFactorEnd.expired);
      return false;
    }

    _verifyingSecondFactor = true;
    _secondFactorFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformAdminSignIn> result = await platformAdminServiceInterface.signInWithSecondFactor(
      challenge: challenge.value,
      method: method,
      code: code,
    );
    if (_disposed) return false;

    final PlatformAdminSignIn? signIn = result.value;
    if (signIn != null) return _enter(signIn);

    final PlatformAdminFailure failure = result.failure!;
    _verifyingSecondFactor = false;

    if (failure.kind == PlatformAdminFailureKind.unauthenticated) {
      _triesLeft--;
      if (_triesLeft <= 0) {
        _endSecondFactor(PlatformAdminSecondFactorEnd.triesUsed);
        return false;
      }
    }

    _secondFactorFailure = failure;
    _secondFactorWaitEndsAt = failure.kind == PlatformAdminFailureKind.throttled ? failure.retryAt : null;
    notifyListeners();
    return false;
  }

  /// Back to the password, from the second step. A new password step asks for a new challenge. It is not
  /// possible while a code is on its way: the answer would open a session nobody is looking at.
  void cancelSecondFactor() {
    if (_stage != PlatformAdminStage.secondFactor || _verifyingSecondFactor) return;

    _resetSecondFactor();
    _stage = PlatformAdminStage.signedOut;
    notifyListeners();
  }

  /// Ends the second step if its challenge has run out, which the API would only say no to.
  void expireSecondFactorIfOver() {
    final PlatformAdminMfaChallenge? challenge = _challenge;
    if (_stage != PlatformAdminStage.secondFactor || _verifyingSecondFactor || challenge == null) return;

    if (challenge.isOver(_now())) _endSecondFactor(PlatformAdminSecondFactorEnd.expired);
  }

  void dismissRecoveryWarning() {
    if (_recoveryWarningDismissed) return;

    _recoveryWarningDismissed = true;
    notifyListeners();
  }

  /// Over on this phone at once, whatever the server says; the server is told afterwards.
  Future<void> signOut() async {
    _forgetEverything();
    _sessionEnded = false;
    _stage = PlatformAdminStage.signedOut;
    notifyListeners();

    await platformAdminServiceInterface.signOut();
  }

  /// Only a market the server listed for this viewer can be chosen, and the one
  /// that was chosen before is forgotten, so that nothing of it can be shown under the new one.
  void selectMarket(String market) {
    final String next =
        market.toLowerCase() == PlatformMarketCode.all ? PlatformMarketCode.all : PlatformMarketCode.normalize(market);
    if (next == _market || !(_profile?.canSee(next) ?? false)) return;

    _putInView(next);
    _forgetMarketData();
    notifyListeners();
  }

  /// What an alert narrowed a list to was of the market that is left, and goes with it.
  void _putInView(String market) {
    _market = market;
    _followed = null;
  }

  void selectWindow(int? days) {
    if (days == _windowDays) return;

    _windowDays = days;
    _overviewFailure = null;
    _healthFailure = null;
    _ordersFailure = null;
    _returnsFailure = null;
    _reportFailure = null;
    notifyListeners();
  }

  void selectAlertSeverity(String? severity) {
    if (severity == _alertSeverity) return;

    _alertSeverity = severity;
    _alertsFailure = null;
    notifyListeners();
  }

  /// Whether a market can be opened: the server lists it for this viewer.
  bool canOpenMarket(String market) => _profile?.canSee(PlatformMarketCode.normalize(market)) ?? false;

  /// Whether an alert can be opened: it links to a market this viewer may see.
  bool canOpen(PlatformAlertModel alert) {
    final PlatformDeepLink? link = alert.link;
    return link != null && canOpenMarket(link.market);
  }

  /// Whether a way of an alert is open to this viewer: the market is theirs, and so is the part of the API its list
  /// belongs to. The server asks the same of whoever follows it.
  bool _mayFollow(PlatformAlertWay way) {
    final PlatformDeepLink? link = way.link;
    final PlatformCapability? capability = link?.place.capability;
    return link != null && canOpenMarket(link.market) && (capability == null || can(capability));
  }

  List<PlatformAlertWay> _openWaysOf(PlatformAlertModel alert) => alert.leadsTo.where(_mayFollow).toList();

  /// Whether an alert opens its market and nothing nearer for this viewer: it is about the market itself, the grant
  /// leaves out the lists it leads to, or the server names no kind.
  bool opensItsMarket(PlatformAlertModel alert) =>
      _openWaysOf(alert).every((PlatformAlertWay way) => way.link!.place == PlatformAlertPlace.market);

  /// Where an alert leads this viewer: to the one thing behind it, or to the list of the several, once for every kind
  /// of thing it counted. None when it led nowhere, and [openAlertFailure] then says why.
  ///
  /// What is behind it is asked for only where one of its lists is open to this viewer; any other alert opens its
  /// market ([opensItsMarket]) and asks for nothing.
  Future<List<PlatformDeepLink>> waysFrom(PlatformAlertModel alert) async {
    if (_stage != PlatformAdminStage.signedIn || _openingAlertId != null || !canOpen(alert)) return const [];

    final List<PlatformDeepLink> toItsMarket = <PlatformDeepLink>[alert.link!];
    if (opensItsMarket(alert)) return toItsMarket;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _openingAlertId = alert.id;
    _openAlertFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformAlertEntities> result =
        await platformAdminServiceInterface.alertEntities(alertId: alert.id);

    if (session != _sessionEpoch || market != _marketEpoch) return const [];

    _openingAlertId = null;
    if (_endedBy(result.failure)) return const [];

    final PlatformAlertEntities? behind = result.value;
    if (behind == null) return _waysPastARefusal(result.failure!, toItsMarket: toItsMarket);

    notifyListeners();
    final List<PlatformDeepLink> links = <PlatformDeepLink>[
      for (final PlatformAlertWay way in _openWaysOf(alert))
        if (!behind.withheld.contains(way.kind)) behind.onlyOneOf(way.link!.place) ?? way.link!,
    ];
    return links.isEmpty ? toItsMarket : links;
  }

  /// A part the grant no longer includes leaves the market, as it does where the app knew it beforehand. An alert that
  /// is over leaves nothing, and the list that still showed it is read again.
  Future<List<PlatformDeepLink>> _waysPastARefusal(
    PlatformAdminFailure failure, {
    required List<PlatformDeepLink> toItsMarket,
  }) async {
    if (failure.kind == PlatformAdminFailureKind.capabilityNotAllowed) {
      await _readAgainIfRefused(<PlatformAdminFailure?>[failure]);
      return canOpenMarket(toItsMarket.single.market) ? toItsMarket : const [];
    }

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    if (failure.kind == PlatformAdminFailureKind.alertNotFound) await loadAlerts(force: true);
    if (session != _sessionEpoch || market != _marketEpoch) return const [];

    _openAlertFailure = failure;
    notifyListeners();
    return const [];
  }

  /// Goes where an alert leads: its market is put in view, and the list it leads to shows what the alert counted.
  void follow(PlatformDeepLink link) {
    if (!canOpenMarket(link.market)) return;

    selectMarket(link.market);
    _followed = link.place == PlatformAlertPlace.market ? null : link;
    _forgetTheRefusalsOfTheLists();
    notifyListeners();
  }

  /// Shows the whole list again, after an alert narrowed it.
  void showAll(PlatformAlertPlace place) {
    if (narrowingOf(place) == null) return;

    _followed = null;
    _forgetTheRefusalsOfTheLists();
    notifyListeners();
  }

  /// A refusal was of the rows that were asked for, and other rows are asked for now.
  void _forgetTheRefusalsOfTheLists() {
    _ordersFailure = null;
    _returnsFailure = null;
    _productsFailure = null;
    _inventoryFailure = null;
    _sellersFailure = null;
  }

  /// Reads the health of the market in view, and keeps it per market and window
  /// so that moving between markets does not show one market's figures under
  /// another's name while the next answer is on its way.
  Future<void> loadHealth({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    final _HealthKey key = _healthKey;
    if (_loadingHealth == key || (!force && _health.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingHealth = key;
    _healthFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformHealthModel> result = await platformAdminServiceInterface.health(
      market: key.market,
      windowDays: key.windowDays,
    );

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingHealth == key) _loadingHealth = null;

    if (_endedBy(result.failure)) return;

    if (result.value != null) _health[key] = result.value!;
    _healthFailure = result.failure;
    notifyListeners();

    // A part the server refuses is a reason to read the grant again, once: the list the app holds may be out of date,
    // and if the part really is gone `_applyProfile` throws away what was held for it rather than leaving a failure on
    // a screen that is no longer offered. Every other part of the shell does this, and the guards that walk all of
    // them are what caught its absence here.
    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadOverview({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    final _OverviewKey key = _overviewKey;
    if (_loadingOverview == key || (!force && hasOverview)) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingOverview = key;
    _overviewFailure = null;
    notifyListeners();

    if (force) _directoryRefused = false;
    final bool needsDirectory = !_directoryUnavailable && (force || _directory == null);
    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        needsDirectory ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformOverviewModel> overviewResult = await platformAdminServiceInterface.overview(
      market: key.market,
      windowDays: key.windowDays,
    );
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingOverview == key) _loadingOverview = null;
    final PlatformAdminFailure? directoryFailure = directoryResult?.failure;
    final bool directoryRefused = directoryFailure?.kind == PlatformAdminFailureKind.capabilityNotAllowed;
    final PlatformAdminFailure? failure = overviewResult.failure ?? (directoryRefused ? null : directoryFailure);

    if (failure?.kind == PlatformAdminFailureKind.unauthenticated) {
      _endSession();
      return;
    }
    if (overviewResult.value != null) _overviews[key] = overviewResult.value!;
    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryRefused) _directoryRefused = true;
    _overviewFailure = failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[overviewResult.failure, directoryFailure]);
  }

  Future<void> loadAlerts({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    final _AlertsKey key = _alertsKey;
    if (_loadingAlerts == key || (!force && _alerts.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingAlerts = key;
    _alertsFailure = null;
    _openAlertFailure = null;
    notifyListeners();

    // The market chips of this screen are the overview's, so the markets are asked for here when the overview has not.
    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformAlertPage> result = await platformAdminServiceInterface.alerts(
      market: key.market,
      page: 1,
      severity: key.severity,
    );
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingAlerts == key) _loadingAlerts = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    final PlatformAlertPage? page = result.value;
    if (page != null) {
      _alerts[key] = _AlertList(items: page.alerts, lastPage: page.page, total: page.total, hasMore: page.hasMore);
    }
    _alertsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  Future<void> loadMoreAlerts() async {
    final _AlertsKey key = _alertsKey;
    final _AlertList? list = _alerts[key];
    if (list == null || !list.hasMore || _loadingMoreAlerts) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingMoreAlerts = true;
    notifyListeners();

    final PlatformAdminResult<PlatformAlertPage> result = await platformAdminServiceInterface.alerts(
      market: key.market,
      page: list.lastPage + 1,
      severity: key.severity,
    );

    if (session != _sessionEpoch || market != _marketEpoch) return;

    _loadingMoreAlerts = false;
    if (_endedBy(result.failure)) return;

    // A list that was read again while this page was on its way is not the list this page continues.
    final PlatformAlertPage? page = result.value;
    if (page != null && identical(_alerts[key], list)) {
      _alerts[key] = _AlertList(
        items: <PlatformAlertModel>[...list.items, ...page.alerts],
        lastPage: page.page,
        total: page.total,
        hasMore: page.hasMore,
      );
    }
    _alertsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Reads one market's orders, and keeps them per market and window so that
  /// moving between markets never shows one market's rows under another's name
  /// while the next answer is on its way.
  ///
  /// While every market is in view nothing is asked for at all: this answer is of
  /// one market, and a request for `all` is a refusal the app would have brought
  /// on itself. The market chips of this screen are the overview's, so the
  /// markets are asked for here when the overview has not.
  Future<void> loadOrders({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (ordersNeedOneMarket) {
      if (_ordersFailure != null) {
        _ordersFailure = null;
        notifyListeners();
      }
      // No orders are asked for, but the screen asks the viewer to choose ONE
      // market, so it still needs the markets to offer them.
      await _readTheMarketDirectory();
      return;
    }

    final _OrdersKey key = _ordersKey;
    if (_loadingOrders == key || (!force && _orders.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingOrders = key;
    _ordersFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformOrderPage> result = await platformAdminServiceInterface.orders(
      market: key.market,
      page: 1,
      windowDays: key.windowDays,
      narrowing: key.narrowing,
    );
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingOrders == key) _loadingOrders = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    final PlatformOrderPage? page = result.value;
    if (page != null) {
      _orders[key] = _PagedList<PlatformOrderModel>(items: page.orders, lastPage: page.page, hasMore: page.hasMore);
      _ordersEnvelopes[key] = page;
    }
    _ordersFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  Future<void> loadMoreOrders() async {
    final _OrdersKey key = _ordersKey;
    final _PagedList<PlatformOrderModel>? list = _orders[key];
    if (list == null || !list.hasMore || _loadingMoreOrders) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingMoreOrders = true;
    notifyListeners();

    final PlatformAdminResult<PlatformOrderPage> result = await platformAdminServiceInterface.orders(
      market: key.market,
      page: list.lastPage + 1,
      windowDays: key.windowDays,
      narrowing: key.narrowing,
    );

    if (session != _sessionEpoch || market != _marketEpoch) return;

    _loadingMoreOrders = false;
    if (_endedBy(result.failure)) return;

    // A list that was read again while this page was on its way is not the list this page continues.
    final PlatformOrderPage? page = result.value;
    if (page != null && identical(_orders[key], list)) {
      _orders[key] = _PagedList<PlatformOrderModel>(
        items: <PlatformOrderModel>[...list.items, ...page.orders],
        lastPage: page.page,
        hasMore: page.hasMore,
      );
    }
    _ordersFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Reads one market's returns, and keeps them per market and window, as the
  /// orders are kept: moving between markets never shows one market's rows under
  /// another's name while the next answer is on its way.
  Future<void> loadReturns({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (returnsNeedOneMarket) {
      if (_returnsFailure != null) {
        _returnsFailure = null;
        notifyListeners();
      }
      // Nothing is asked for, but the screen asks the viewer to choose ONE
      // market, so it still needs the markets to offer them.
      await _readTheMarketDirectory();
      return;
    }

    final _ReturnsKey key = _returnsKey;
    if (_loadingReturns == key || (!force && _returns.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingReturns = key;
    _returnsFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformReturnPage> result = await platformAdminServiceInterface.returns(
      market: key.market,
      page: 1,
      windowDays: key.windowDays,
      narrowing: key.narrowing,
    );
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingReturns == key) _loadingReturns = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    final PlatformReturnPage? page = result.value;
    if (page != null) {
      _returns[key] = _PagedList<PlatformReturnModel>(items: page.returns, lastPage: page.page, hasMore: page.hasMore);
      _returnsEnvelopes[key] = page;
    }
    _returnsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  Future<void> loadMoreReturns() async {
    final _ReturnsKey key = _returnsKey;
    final _PagedList<PlatformReturnModel>? list = _returns[key];
    if (list == null || !list.hasMore || _loadingMoreReturns) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingMoreReturns = true;
    notifyListeners();

    final PlatformAdminResult<PlatformReturnPage> result = await platformAdminServiceInterface.returns(
      market: key.market,
      page: list.lastPage + 1,
      windowDays: key.windowDays,
      narrowing: key.narrowing,
    );

    if (session != _sessionEpoch || market != _marketEpoch) return;

    _loadingMoreReturns = false;
    if (_endedBy(result.failure)) return;

    // A list that was read again while this page was on its way is not the list this page continues.
    final PlatformReturnPage? page = result.value;
    if (page != null && identical(_returns[key], list)) {
      _returns[key] = _PagedList<PlatformReturnModel>(
        items: <PlatformReturnModel>[...list.items, ...page.returns],
        lastPage: page.page,
        hasMore: page.hasMore,
      );
    }
    _returnsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Reads one market's live products, and keeps them per MARKET: this answer
  /// has no window, so changing the window leaves the stock in view alone.
  Future<void> loadProducts({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (productsNeedOneMarket) {
      if (_productsFailure != null) {
        _productsFailure = null;
        notifyListeners();
      }
      // Nothing is asked for, but the screen asks the viewer to choose ONE
      // market, so it still needs the markets to offer them.
      await _readTheMarketDirectory();
      return;
    }

    final _ProductsKey key = _productsKey;
    if (_loadingProducts == key || (!force && _products.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingProducts = key;
    _productsFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformProductPage> result =
        await platformAdminServiceInterface.products(market: key.market, page: 1, narrowing: key.narrowing);
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingProducts == key) _loadingProducts = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    final PlatformProductPage? page = result.value;
    if (page != null) {
      _products[key] =
          _PagedList<PlatformProductModel>(items: page.products, lastPage: page.page, hasMore: page.hasMore);
      _productsEnvelopes[key] = page;
    }
    _productsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  Future<void> loadMoreProducts() async {
    final _ProductsKey key = _productsKey;
    final _PagedList<PlatformProductModel>? list = _products[key];
    if (list == null || !list.hasMore || _loadingMoreProducts) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingMoreProducts = true;
    notifyListeners();

    final PlatformAdminResult<PlatformProductPage> result =
        await platformAdminServiceInterface
            .products(market: key.market, page: list.lastPage + 1, narrowing: key.narrowing);

    if (session != _sessionEpoch || market != _marketEpoch) return;

    _loadingMoreProducts = false;
    if (_endedBy(result.failure)) return;

    // A list that was read again while this page was on its way is not the list this page continues.
    final PlatformProductPage? page = result.value;
    if (page != null && identical(_products[key], list)) {
      _products[key] = _PagedList<PlatformProductModel>(
        items: <PlatformProductModel>[...list.items, ...page.products],
        lastPage: page.page,
        hasMore: page.hasMore,
      );
    }
    _productsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Reads what one market's stock is promised to, and keeps it per MARKET: this
  /// answer has no window either, so changing the window leaves it alone.
  Future<void> loadInventory({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (inventoryNeedOneMarket) {
      if (_inventoryFailure != null) {
        _inventoryFailure = null;
        notifyListeners();
      }
      // Nothing is asked for, but the screen asks the viewer to choose ONE
      // market, so it still needs the markets to offer them.
      await _readTheMarketDirectory();
      return;
    }

    final _InventoryKey key = _inventoryKey;
    if (_loadingInventory == key || (!force && _inventory.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingInventory = key;
    _inventoryFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformInventoryPage> result =
        await platformAdminServiceInterface.inventory(market: key.market, page: 1, narrowing: key.narrowing);
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingInventory == key) _loadingInventory = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    final PlatformInventoryPage? page = result.value;
    if (page != null) {
      _inventory[key] = _PagedList<PlatformInventoryRow>(items: page.rows, lastPage: page.page, hasMore: page.hasMore);
      _inventoryEnvelopes[key] = page;
    }
    _inventoryFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  Future<void> loadMoreInventory() async {
    final _InventoryKey key = _inventoryKey;
    final _PagedList<PlatformInventoryRow>? list = _inventory[key];
    if (list == null || !list.hasMore || _loadingMoreInventory) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingMoreInventory = true;
    notifyListeners();

    final PlatformAdminResult<PlatformInventoryPage> result =
        await platformAdminServiceInterface
            .inventory(market: key.market, page: list.lastPage + 1, narrowing: key.narrowing);

    if (session != _sessionEpoch || market != _marketEpoch) return;

    _loadingMoreInventory = false;
    if (_endedBy(result.failure)) return;

    // A list that was read again while this page was on its way is not the list this page continues.
    final PlatformInventoryPage? page = result.value;
    if (page != null && identical(_inventory[key], list)) {
      _inventory[key] = _PagedList<PlatformInventoryRow>(
        items: <PlatformInventoryRow>[...list.items, ...page.rows],
        lastPage: page.page,
        hasMore: page.hasMore,
      );
    }
    _inventoryFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Reads one market's shops, and keeps them per MARKET: this answer has no
  /// window either.
  Future<void> loadSellers({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (sellersNeedOneMarket) {
      if (_sellersFailure != null) {
        _sellersFailure = null;
        notifyListeners();
      }
      // Nothing is asked for, but the screen asks the viewer to choose ONE
      // market, so it still needs the markets to offer them.
      await _readTheMarketDirectory();
      return;
    }

    final _SellersKey key = _sellersKey;
    if (_loadingSellers == key || (!force && _sellers.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingSellers = key;
    _sellersFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformSellerPage> result =
        await platformAdminServiceInterface.sellers(market: key.market, page: 1, narrowing: key.narrowing);
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingSellers == key) _loadingSellers = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    final PlatformSellerPage? page = result.value;
    if (page != null) {
      _sellers[key] = _PagedList<PlatformSellerModel>(items: page.sellers, lastPage: page.page, hasMore: page.hasMore);
      _sellersEnvelopes[key] = page;
    }
    _sellersFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  Future<void> loadMoreSellers() async {
    final _SellersKey key = _sellersKey;
    final _PagedList<PlatformSellerModel>? list = _sellers[key];
    if (list == null || !list.hasMore || _loadingMoreSellers) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingMoreSellers = true;
    notifyListeners();

    final PlatformAdminResult<PlatformSellerPage> result =
        await platformAdminServiceInterface
            .sellers(market: key.market, page: list.lastPage + 1, narrowing: key.narrowing);

    if (session != _sessionEpoch || market != _marketEpoch) return;

    _loadingMoreSellers = false;
    if (_endedBy(result.failure)) return;

    // A list that was read again while this page was on its way is not the list this page continues.
    final PlatformSellerPage? page = result.value;
    if (page != null && identical(_sellers[key], list)) {
      _sellers[key] = _PagedList<PlatformSellerModel>(
        items: <PlatformSellerModel>[...list.items, ...page.sellers],
        lastPage: page.page,
        hasMore: page.hasMore,
      );
    }
    _sellersFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Reads whether ONE market can get a parcel to a customer. Per market, with
  /// no page to ask for and no window to pass on.
  Future<void> loadLogistics({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (logisticsNeedOneMarket) {
      if (_logisticsFailure != null) {
        _logisticsFailure = null;
        notifyListeners();
      }
      // Nothing is asked for, but the screen asks the viewer to choose ONE
      // market, so it still needs the markets to offer them.
      await _readTheMarketDirectory();
      return;
    }

    final String key = _market;
    if (_loadingLogistics == key || (!force && _logistics.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingLogistics = key;
    _logisticsFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformLogisticsState> result =
        await platformAdminServiceInterface.logistics(market: key);
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingLogistics == key) _loadingLogistics = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    if (result.value != null) _logistics[key] = result.value!;
    _logisticsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  /// Reads what ONE market is configured to be. Per market, with no page to ask
  /// for and no window to pass on.
  Future<void> loadConfiguration({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (configurationNeedOneMarket) {
      if (_configurationFailure != null) {
        _configurationFailure = null;
        notifyListeners();
      }
      await _readTheMarketDirectory();
      return;
    }

    final String key = _market;
    if (_loadingConfiguration == key || (!force && _configuration.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingConfiguration = key;
    _configurationFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformConfigurationState> result =
        await platformAdminServiceInterface.configuration(market: key);
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingConfiguration == key) _loadingConfiguration = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    if (result.value != null) _configuration[key] = result.value!;
    _configurationFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  /// Reads ONE market's summary of the window the shell is showing.
  ///
  /// Keyed by the window as well as the market, as the overview and the health
  /// of a market are: a report of thirty days is not a report of seven, and
  /// showing one while the chip says the other would be a figure that lies about
  /// its own dates.
  Future<void> loadReport({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (reportNeedOneMarket) {
      if (_reportFailure != null) {
        _reportFailure = null;
        notifyListeners();
      }
      await _readTheMarketDirectory();
      return;
    }

    final _ReportKey key = _reportKey;
    if (_loadingReport == key || (!force && _reports.containsKey(key))) return;

    final int session = _sessionEpoch;
    final int market = _marketEpoch;
    _loadingReport = key;
    _reportFailure = null;
    notifyListeners();

    final Future<PlatformAdminResult<PlatformMarketDirectory>>? directoryCall =
        _directory == null && !_directoryUnavailable ? platformAdminServiceInterface.markets() : null;
    final PlatformAdminResult<PlatformReportState> result =
        await platformAdminServiceInterface.reports(market: key.market, windowDays: key.windowDays);
    final PlatformAdminResult<PlatformMarketDirectory>? directoryResult = await directoryCall;

    if (session != _sessionEpoch || market != _marketEpoch) return;

    if (_loadingReport == key) _loadingReport = null;
    if (_endedBy(result.failure) || _endedBy(directoryResult?.failure)) return;

    if (directoryResult?.value != null) _directory = directoryResult!.value;
    if (directoryResult?.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    if (result.value != null) _reports[key] = result.value!;
    _reportFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure, directoryResult?.failure]);
  }

  /// Reads the directory of markets, if it is not already held and the grant
  /// includes it, for a screen that asks for no figures of its own.
  ///
  /// A directory that cannot be read is not a failure of what the screen is for:
  /// it is left unsaid, and the screen offers the markets it has, which may be
  /// none.
  Future<void> _readTheMarketDirectory() async {
    if (_directory != null || _directoryUnavailable) return;

    final int session = _sessionEpoch;
    final PlatformAdminResult<PlatformMarketDirectory> result = await platformAdminServiceInterface.markets();

    if (session != _sessionEpoch || _endedBy(result.failure)) return;

    if (result.value != null) _directory = result.value;
    if (result.failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed) _directoryRefused = true;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadSessions({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn || _loadingSessions || (!force && _sessions != null)) return;

    final int session = _sessionEpoch;
    _loadingSessions = true;
    _sessionsFailure = null;
    notifyListeners();

    final PlatformAdminResult<List<PlatformSessionModel>> result = await platformAdminServiceInterface.sessions();

    if (session != _sessionEpoch) return;

    _loadingSessions = false;
    if (_endedBy(result.failure)) return;

    _sessions = result.value ?? _sessions;
    _sessionsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Null when the session was ended; otherwise why it was not. A session that was
  /// already over is gone from the list as well, so it is read again either way.
  Future<PlatformAdminFailure?> endSession(int id) async {
    if (_stage != PlatformAdminStage.signedIn || _endingSessionId != null || _endingOtherSessions) return null;

    final int session = _sessionEpoch;
    _endingSessionId = id;
    notifyListeners();

    final PlatformAdminResult<int> result = await platformAdminServiceInterface.endSession(id);

    if (session != _sessionEpoch) return result.failure;

    _endingSessionId = null;
    if (_endedBy(result.failure)) return result.failure;

    final PlatformAdminFailure? failure = result.failure;
    final bool gone = failure == null || failure.kind == PlatformAdminFailureKind.sessionNotFound;
    notifyListeners();

    if (gone) await loadSessions(force: true);
    await _readAgainIfRefused(<PlatformAdminFailure?>[failure]);
    return failure;
  }

  /// How many sessions were ended, or why none was. Null when nothing was asked: no one is signed in, or another session is being ended.
  /// The list is read again, because what was ended is no longer in it.
  Future<PlatformAdminResult<int>?> endOtherSessions() async {
    if (_stage != PlatformAdminStage.signedIn || _endingSessionId != null || _endingOtherSessions) return null;

    final int session = _sessionEpoch;
    _endingOtherSessions = true;
    notifyListeners();

    final PlatformAdminResult<int> result = await platformAdminServiceInterface.endOtherSessions();

    if (session != _sessionEpoch) return result;

    _endingOtherSessions = false;
    if (_endedBy(result.failure)) return result;

    notifyListeners();
    if (result.isSuccess) await loadSessions(force: true);
    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    return result;
  }

  /// The phones of this session. Asked for with the alerts, because a device is
  /// only a way of receiving what the alerts endpoint already answers.
  Future<void> loadDevices({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn || _loadingDevices || (!force && _devices != null)) return;

    final int session = _sessionEpoch;
    _loadingDevices = true;
    _devicesFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformDeviceList> result = await platformAdminServiceInterface.devices();

    if (session != _sessionEpoch) return;

    _loadingDevices = false;
    if (_endedBy(result.failure)) return;

    _devices = result.value ?? _devices;
    _devicesFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Registers THIS phone for the alerts of the markets the grant allows. Null
  /// when the call succeeded or was never made; otherwise why it failed.
  ///
  /// Nothing is sent where the build is not one the server takes, or where the
  /// push service has no token to give: [deviceObstacle] then says which, and
  /// neither is a failure of a call.
  Future<PlatformAdminFailure?> registerThisDevice() async {
    if (_stage != PlatformAdminStage.signedIn || _registeringDevice || _forgettingDeviceId != null) return null;

    final PlatformDevicePlatform? platform = PlatformDevicePlatform.ofBuild(_buildPlatform);
    if (platform == null) {
      _deviceObstacle = PlatformDeviceObstacle.notAPhone;
      notifyListeners();
      return null;
    }

    final int session = _sessionEpoch;
    _registeringDevice = true;
    _deviceObstacle = null;
    _devicesFailure = null;
    notifyListeners();

    final String? pushToken = await _readPushToken();

    if (session != _sessionEpoch) return null;

    if (pushToken == null || pushToken.trim().isEmpty) {
      _registeringDevice = false;
      _deviceObstacle = PlatformDeviceObstacle.noPushToken;
      notifyListeners();
      return null;
    }

    final PlatformAdminResult<PlatformDeviceRegistration> result =
        await platformAdminServiceInterface.registerDevice(platform: platform, pushToken: pushToken.trim());

    if (session != _sessionEpoch) return result.failure;

    _registeringDevice = false;
    if (_endedBy(result.failure)) return result.failure;

    final PlatformDeviceRegistration? registration = result.value;
    if (registration != null) _thisPhoneId = registration.id;
    _devicesFailure = result.failure;
    notifyListeners();

    // The list is read again on success: registering the same phone twice
    // replaces its topics rather than adding a row, so the answer is not enough
    // to work out what the list now holds.
    if (registration != null) await loadDevices(force: true);
    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    return result.failure;
  }

  /// Stops sending alerts to one phone of this session. Null when it is gone;
  /// otherwise why it is not. A phone that was already forgotten is gone from the
  /// list as well, so the list is read again either way.
  Future<PlatformAdminFailure?> forgetDevice(int id) async {
    if (_stage != PlatformAdminStage.signedIn || _forgettingDeviceId != null || _registeringDevice) return null;

    final int session = _sessionEpoch;
    _forgettingDeviceId = id;
    _deviceObstacle = null;
    notifyListeners();

    final PlatformAdminResult<int> result = await platformAdminServiceInterface.forgetDevice(id);

    if (session != _sessionEpoch) return result.failure;

    _forgettingDeviceId = null;
    if (_endedBy(result.failure)) return result.failure;

    final PlatformAdminFailure? failure = result.failure;
    final bool gone = failure == null || failure.kind == PlatformAdminFailureKind.deviceNotFound;
    if (gone && _thisPhoneId == id) _thisPhoneId = null;
    notifyListeners();

    if (gone) await loadDevices(force: true);
    await _readAgainIfRefused(<PlatformAdminFailure?>[failure]);
    return failure;
  }

  /// ONE market's orders of the window in view, taken off the platform as the
  /// file the server streams. Null when it was refused or never asked for, and
  /// [exportFailure] then says why.
  ///
  /// The file is handed back and held nowhere. It is a market's own rows rather
  /// than a figure on a screen, the server keeps no copy of it either, and a
  /// field here would keep one for as long as the screen lives.
  ///
  /// It needs the `export` part of the grant AND the second factor proved again
  /// minutes ago. The second is the one refusal this screen can clear itself:
  /// [exportNeedsStepUp] then says so, and the same call made after a successful
  /// [stepUp] is answered.
  Future<PlatformExportFile?> exportOrders() async {
    // The same rule the orders list follows, for the same reason: a file holds
    // one named market, and the server refuses `all` with a 422 the app can see
    // coming.
    if (_stage != PlatformAdminStage.signedIn || _exporting || ordersNeedOneMarket) return null;

    final int session = _sessionEpoch;
    final String market = _market;
    _exporting = true;
    _exportFailure = null;
    notifyListeners();

    // A file names the window it covers, so both ends are sent and there is no
    // "no window chosen" to send: with none chosen the server's own default goes
    // out, which is the window the list in view is showing.
    final PlatformAdminResult<PlatformExportFile> result = await platformAdminServiceInterface.exportOrders(
      market: market,
      windowDays: _windowDays ?? PlatformWindows.defaultDays,
    );

    if (session != _sessionEpoch) return null;

    _exporting = false;
    if (_endedBy(result.failure)) return null;

    _exportFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    return result.value;
  }

  /// Proves the second factor again on the session in hand, for the file the
  /// server refused. Null when the proof was made; otherwise why it was not.
  ///
  /// The code is passed through and kept nowhere: no field holds it, and the
  /// answer carries none of it back.
  ///
  /// A wrong code is the same 401 a dead token is, and the session is NOT ended
  /// on it: an admin who mistypes a digit stays signed in, and the next ordinary
  /// call ends the session if the token really has gone.
  Future<PlatformAdminFailure?> stepUp({
    required PlatformAdminMfaMethod method,
    required String code,
  }) async {
    if (_stage != PlatformAdminStage.signedIn || _steppingUp) return null;

    final int session = _sessionEpoch;
    _steppingUp = true;
    _stepUpFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformStepUp> result =
        await platformAdminServiceInterface.stepUp(method: method, code: code);

    if (session != _sessionEpoch) return result.failure;

    _steppingUp = false;
    _stepUpFailure = result.failure;

    final PlatformStepUp? proof = result.value;
    if (proof != null) {
      _stepUpFreshUntil = proof.freshUntil;
      // The refusal this proof answers is no longer the state of anything: the
      // screen asks for the file again, and a failure left behind would have it
      // ask for a code a second time.
      if (exportNeedsStepUp) _exportFailure = null;
    }
    notifyListeners();

    return result.failure;
  }

  Future<void> loadAuditLog({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn || _loadingAudit || (!force && _auditLines != null)) return;

    final int session = _sessionEpoch;
    _loadingAudit = true;
    _auditFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformAuditPage> result = await platformAdminServiceInterface.auditLogs(page: 1);

    if (session != _sessionEpoch) return;

    _loadingAudit = false;
    if (_endedBy(result.failure)) return;

    final PlatformAuditPage? page = result.value;
    if (page != null) {
      _auditLines = page.lines;
      _auditPage = page.page;
      _auditHasMore = page.hasMore;
    }
    _auditFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadMoreAuditLog() async {
    final List<PlatformAuditLine>? lines = _auditLines;
    if (lines == null || !_auditHasMore || _loadingMoreAudit) return;

    final int session = _sessionEpoch;
    _loadingMoreAudit = true;
    notifyListeners();

    final PlatformAdminResult<PlatformAuditPage> result =
        await platformAdminServiceInterface.auditLogs(page: _auditPage + 1);

    if (session != _sessionEpoch) return;

    _loadingMoreAudit = false;
    if (_endedBy(result.failure)) return;

    final PlatformAuditPage? page = result.value;
    if (page != null && identical(_auditLines, lines)) {
      _auditLines = <PlatformAuditLine>[...lines, ...page.lines];
      _auditPage = page.page;
      _auditHasMore = page.hasMore;
    }
    _auditFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadSupportIssues({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (supportIssuesNeedOneMarket) {
      _forgetSupportIssues();
      // Nothing is asked for, and the screen asks the viewer to choose ONE market,
      // so it still needs the markets to offer them.
      await _readTheMarketDirectory();
      notifyListeners();
      return;
    }

    final String market = _market;
    if (_loadingSupportIssues || (!force && _supportIssues != null && _supportIssuesMarket == market)) return;

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingSupportIssues = true;
    _supportIssuesFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformSupportIssuePage> result =
        await platformAdminServiceInterface.supportIssues(market: market, page: 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingSupportIssues = false;
    if (_endedBy(result.failure)) return;

    final PlatformSupportIssuePage? page = result.value;
    if (page != null) {
      _supportIssues = page.issues;
      _supportIssuesMarket = market;
      _supportIssuesPage = page.page;
      _supportIssuesTotal = page.total;
      _supportIssuesHaveMore = page.hasMore;
    }
    _supportIssuesFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadMoreSupportIssues() async {
    final List<PlatformSupportIssueModel>? issues = _supportIssues;
    final String? market = _supportIssuesMarket;
    if (issues == null || market == null || !_supportIssuesHaveMore || _loadingMoreSupportIssues) return;

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingMoreSupportIssues = true;
    notifyListeners();

    final PlatformAdminResult<PlatformSupportIssuePage> result =
        await platformAdminServiceInterface.supportIssues(market: market, page: _supportIssuesPage + 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingMoreSupportIssues = false;
    if (_endedBy(result.failure)) return;

    final PlatformSupportIssuePage? page = result.value;
    if (page != null && identical(_supportIssues, issues)) {
      _supportIssues = <PlatformSupportIssueModel>[...issues, ...page.issues];
      _supportIssuesPage = page.page;
      _supportIssuesTotal = page.total;
      _supportIssuesHaveMore = page.hasMore;
    }
    _supportIssuesFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Assigns one support issue to one employee (GCC-20 level 2, L2-1), and answers
  /// the refusal where there was one, so the screen can say which it was.
  ///
  /// The market is NOT sent: it is the issue's own and the server checks it
  /// against the grant, so an issue of a market this operator may not see is
  /// refused there and not here. On success the page is read again rather than
  /// the row being edited in place, because what the row now says -- who has it,
  /// and when they took it -- is the server's answer and not this app's guess.
  Future<PlatformAdminFailure?> assignSupportIssue({required int issueId, required int assigneeId}) async {
    if (_stage != PlatformAdminStage.signedIn || _assigningIssueId != null) return null;

    final int session = _sessionEpoch;
    _assigningIssueId = issueId;
    _assignmentFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformSupportAssignment> result =
        await platformAdminServiceInterface.assignSupportIssue(issueId: issueId, assigneeId: assigneeId);

    if (session != _sessionEpoch) return null;

    _assigningIssueId = null;
    if (_endedBy(result.failure)) return result.failure;

    _assignmentFailure = result.failure;
    notifyListeners();

    if (result.failure == null) {
      await loadSupportIssues(force: true);
    } else {
      await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    }

    return result.failure;
  }

  Future<void> loadStockReviews({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (stockReviewsNeedOneMarket) {
      _forgetStockReviews();
      await _readTheMarketDirectory();
      notifyListeners();
      return;
    }

    final String market = _market;
    if (_loadingStockReviews || (!force && _stockReviews != null && _stockReviewsMarket == market)) return;

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingStockReviews = true;
    _stockReviewsFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformStockReviewPage> result =
        await platformAdminServiceInterface.stockReviews(market: market, page: 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingStockReviews = false;
    if (_endedBy(result.failure)) return;

    final PlatformStockReviewPage? page = result.value;
    if (page != null) {
      _stockReviews = page.reviews;
      _stockReviewsMarket = market;
      _stockReviewsPage = page.page;
      _stockReviewsTotal = page.total;
      _stockReviewsHaveMore = page.hasMore;
    }
    _stockReviewsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadMoreStockReviews() async {
    final List<PlatformStockReviewModel>? reviews = _stockReviews;
    final String? market = _stockReviewsMarket;
    if (reviews == null || market == null || !_stockReviewsHaveMore || _loadingMoreStockReviews) return;

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingMoreStockReviews = true;
    notifyListeners();

    final PlatformAdminResult<PlatformStockReviewPage> result =
        await platformAdminServiceInterface.stockReviews(market: market, page: _stockReviewsPage + 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingMoreStockReviews = false;
    if (_endedBy(result.failure)) return;

    final PlatformStockReviewPage? page = result.value;
    if (page != null && identical(_stockReviews, reviews)) {
      _stockReviews = <PlatformStockReviewModel>[...reviews, ...page.reviews];
      _stockReviewsPage = page.page;
      _stockReviewsTotal = page.total;
      _stockReviewsHaveMore = page.hasMore;
    }
    _stockReviewsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Asks the seller of one product to review its stock, and answers the refusal
  /// where there was one.
  ///
  /// **It writes no stock**, here or on the server. The market is not sent: it is
  /// the product's own. On success the page is read again rather than a row being
  /// made up, because what the list now holds is the server's answer.
  Future<PlatformAdminFailure?> askForAStockReview({required int productId, String? note}) async {
    if (_stage != PlatformAdminStage.signedIn || _askingAboutProductId != null) return null;

    final int session = _sessionEpoch;
    _askingAboutProductId = productId;
    _askFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformStockReviewAsked> result =
        await platformAdminServiceInterface.askStockReview(productId: productId, note: note);

    if (session != _sessionEpoch) return null;

    _askingAboutProductId = null;
    if (_endedBy(result.failure)) return result.failure;

    _askFailure = result.failure;
    notifyListeners();

    if (result.failure == null) {
      await loadStockReviews(force: true);
    } else {
      await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    }

    return result.failure;
  }

  /// Records that this operator has SEEN one alert, and answers the refusal where
  /// there was one.
  ///
  /// **It silences nothing.** The alert stays in the list at its severity; what
  /// changes is that it now names whoever said they had seen it. No market is
  /// sent: the alert's market is the alert's own. On success the list is read
  /// again rather than a row being edited here, because what the list now holds
  /// is the server's answer (L2-3).
  Future<PlatformAdminFailure?> acknowledgeAlert({required String alertId, String? note}) async {
    if (_stage != PlatformAdminStage.signedIn || _acknowledgingAlertId != null) return null;

    final int session = _sessionEpoch;
    _acknowledgingAlertId = alertId;
    _acknowledgeFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformAlertAcknowledged> result =
        await platformAdminServiceInterface.acknowledgeAlert(alertId: alertId, note: note);

    if (session != _sessionEpoch) return null;

    _acknowledgingAlertId = null;
    if (_endedBy(result.failure)) return result.failure;

    _acknowledgeFailure = result.failure;
    notifyListeners();

    if (result.failure == null) {
      await loadAlerts(force: true);
    } else {
      await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    }

    return result.failure;
  }

  /// ONE market's operational log, newest first. `all` reads nothing, as every
  /// drill-down of this shell does (L2-4).
  Future<void> loadMarketNotes({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (marketNotesNeedOneMarket) {
      _forgetMarketNotes();
      await _readTheMarketDirectory();
      notifyListeners();
      return;
    }

    final String market = _market;
    if (_loadingMarketNotes || (!force && _marketNotes != null && _marketNotesMarket == market)) return;

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingMarketNotes = true;
    _marketNotesFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformMarketNotePage> result =
        await platformAdminServiceInterface.marketNotes(market: market, page: 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingMarketNotes = false;
    if (_endedBy(result.failure)) return;

    final PlatformMarketNotePage? page = result.value;
    if (page != null) {
      _marketNotes = page.notes;
      _marketNotesMarket = market;
      _marketNotesPage = page.page;
      _marketNotesTotal = page.total;
      _marketNotesHaveMore = page.hasMore;
    }
    _marketNotesFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadMoreMarketNotes() async {
    final List<PlatformMarketNoteModel>? notes = _marketNotes;
    final String? market = _marketNotesMarket;
    if (notes == null || market == null || !_marketNotesHaveMore || _loadingMoreMarketNotes) return;

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingMoreMarketNotes = true;
    notifyListeners();

    final PlatformAdminResult<PlatformMarketNotePage> result =
        await platformAdminServiceInterface.marketNotes(market: market, page: _marketNotesPage + 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingMoreMarketNotes = false;
    if (_endedBy(result.failure)) return;

    final PlatformMarketNotePage? page = result.value;
    if (page != null && _marketNotesMarket == market) {
      _marketNotes = <PlatformMarketNoteModel>[...notes, ...page.notes];
      _marketNotesPage = page.page;
      _marketNotesTotal = page.total;
      _marketNotesHaveMore = page.hasMore;
    }
    _marketNotesFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Writes one note on this market's log, and answers the refusal where there
  /// was one.
  ///
  /// **It changes nothing anybody acts on** -- not a setting, not a figure, not a
  /// gate, not a notification. On success the log is read again rather than a row
  /// being made up, because what the log now holds is the server's answer.
  Future<PlatformAdminFailure?> writeMarketNote({required String note}) async {
    if (_stage != PlatformAdminStage.signedIn || _writingMarketNote || marketNotesNeedOneMarket) return null;

    final int session = _sessionEpoch;
    final String market = _market;
    _writingMarketNote = true;
    _writeNoteFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformMarketNoteModel> result =
        await platformAdminServiceInterface.writeMarketNote(market: market, note: note);

    if (session != _sessionEpoch) return null;

    _writingMarketNote = false;
    if (_endedBy(result.failure)) return result.failure;

    _writeNoteFailure = result.failure;
    notifyListeners();

    if (result.failure == null) {
      await loadMarketNotes(force: true);
    } else {
      await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    }

    return result.failure;
  }

  /// ONE market's operational settings, with the scope the server declares.
  Future<void> loadMarketSettings({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (marketSettingsNeedOneMarket) {
      _forgetMarketSettings();
      await _readTheMarketDirectory();
      notifyListeners();
      return;
    }

    final String market = _market;
    if (_loadingMarketSettings || (!force && _marketSettings != null && _marketSettingsMarket == market)) return;

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingMarketSettings = true;
    _marketSettingsFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformMarketSettingsPage> result =
        await platformAdminServiceInterface.marketSettings(market: market);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingMarketSettings = false;
    if (_endedBy(result.failure)) return;

    if (result.value != null) {
      _marketSettings = result.value;
      _marketSettingsMarket = market;
    }
    _marketSettingsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Changes one operational setting of this market. A null [value] CLEARS it.
  ///
  /// **It moves no money, opens or closes no market, publishes no legal text and
  /// alters no tax** -- the server's scope is three keys and it refuses every
  /// other, so a client cannot widen this by naming one (L2-5). On success the
  /// settings are read again rather than a value being patched in here.
  Future<PlatformAdminFailure?> changeMarketSetting({required String setting, required String? value}) async {
    if (_stage != PlatformAdminStage.signedIn || _changingSetting != null || marketSettingsNeedOneMarket) return null;

    final int session = _sessionEpoch;
    final String market = _market;
    _changingSetting = setting;
    _changeSettingFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformMarketSettingChanged> result =
        await platformAdminServiceInterface.writeMarketSetting(market: market, setting: setting, value: value);

    if (session != _sessionEpoch) return null;

    _changingSetting = null;
    if (_endedBy(result.failure)) return result.failure;

    _changeSettingFailure = result.failure;
    notifyListeners();

    if (result.failure == null) {
      await loadMarketSettings(force: true);
    } else {
      await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    }

    return result.failure;
  }

  /// ONE market's decisions about its shops' delegated tasks, with the scope the
  /// server declares.
  Future<void> loadSellerTaskApprovals({bool force = false}) async {
    if (_stage != PlatformAdminStage.signedIn) return;

    if (sellerTaskApprovalsNeedOneMarket) {
      _forgetSellerTaskApprovals();
      await _readTheMarketDirectory();
      notifyListeners();
      return;
    }

    final String market = _market;
    if (_loadingSellerTaskApprovals ||
        (!force && _sellerTaskApprovals != null && _sellerTaskApprovalsMarket == market)) {
      return;
    }

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingSellerTaskApprovals = true;
    _sellerTaskApprovalsFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformSellerTaskApprovalPage> result =
        await platformAdminServiceInterface.sellerTaskApprovals(market: market, page: 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingSellerTaskApprovals = false;
    if (_endedBy(result.failure)) return;

    final PlatformSellerTaskApprovalPage? page = result.value;
    if (page != null) {
      _sellerTaskApprovals = page.approvals;
      _sellerTaskApprovalScope = page;
      _sellerTaskApprovalsMarket = market;
      _sellerTaskApprovalsPage = page.page;
      _sellerTaskApprovalsTotal = page.total;
      _sellerTaskApprovalsHaveMore = page.hasMore;
    }
    _sellerTaskApprovalsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  Future<void> loadMoreSellerTaskApprovals() async {
    final List<PlatformSellerTaskApprovalModel>? approvals = _sellerTaskApprovals;
    final String? market = _sellerTaskApprovalsMarket;
    if (approvals == null || market == null || !_sellerTaskApprovalsHaveMore || _loadingMoreSellerTaskApprovals) {
      return;
    }

    final int session = _sessionEpoch;
    final int marketEpoch = _marketEpoch;
    _loadingMoreSellerTaskApprovals = true;
    notifyListeners();

    final PlatformAdminResult<PlatformSellerTaskApprovalPage> result = await platformAdminServiceInterface
        .sellerTaskApprovals(market: market, page: _sellerTaskApprovalsPage + 1);

    if (session != _sessionEpoch || marketEpoch != _marketEpoch) return;

    _loadingMoreSellerTaskApprovals = false;
    if (_endedBy(result.failure)) return;

    final PlatformSellerTaskApprovalPage? page = result.value;
    if (page != null && _sellerTaskApprovalsMarket == market) {
      _sellerTaskApprovals = <PlatformSellerTaskApprovalModel>[...approvals, ...page.approvals];
      _sellerTaskApprovalScope = page;
      _sellerTaskApprovalsPage = page.page;
      _sellerTaskApprovalsTotal = page.total;
      _sellerTaskApprovalsHaveMore = page.hasMore;
    }
    _sellerTaskApprovalsFailure = result.failure;
    notifyListeners();

    await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
  }

  /// Records the platform's decision about one delegated task of one shop.
  ///
  /// **It grants nothing**: the task is already a key of the shop's own permission
  /// catalogue, an approval only lets a permission the shop's OWNER delegated go
  /// on applying, and withholding one narrows. The server's scope is three keys and
  /// it refuses every other, so a client cannot widen this by naming one (L2-6). On
  /// success the log is read again rather than a row being made up here.
  Future<PlatformAdminFailure?> decideSellerTask({
    required int sellerId,
    required String task,
    required String decision,
    String? note,
  }) async {
    if (_stage != PlatformAdminStage.signedIn || _decidingSellerTask || sellerTaskApprovalsNeedOneMarket) return null;

    final int session = _sessionEpoch;
    final String market = _market;
    _decidingSellerTask = true;
    _decideSellerTaskFailure = null;
    notifyListeners();

    final PlatformAdminResult<PlatformSellerTaskDecided> result = await platformAdminServiceInterface.decideSellerTask(
      market: market,
      sellerId: sellerId,
      task: task,
      decision: decision,
      note: note,
    );

    if (session != _sessionEpoch) return null;

    _decidingSellerTask = false;
    if (_endedBy(result.failure)) return result.failure;

    _decideSellerTaskFailure = result.failure;
    notifyListeners();

    if (result.failure == null) {
      await loadSellerTaskApprovals(force: true);
    } else {
      await _readAgainIfRefused(<PlatformAdminFailure?>[result.failure]);
    }

    return result.failure;
  }

  /// What was held for one market's decisions, and any refusal of one.
  void _forgetSellerTaskApprovals() {
    _sellerTaskApprovals = null;
    _sellerTaskApprovalScope = null;
    _sellerTaskApprovalsMarket = null;
    _sellerTaskApprovalsPage = 0;
    _sellerTaskApprovalsTotal = 0;
    _sellerTaskApprovalsHaveMore = false;
    _sellerTaskApprovalsFailure = null;
    _decideSellerTaskFailure = null;
    _decidingSellerTask = false;
  }

  /// What was held for one market's operational settings, and any refusal of a change.
  void _forgetMarketSettings() {
    _marketSettings = null;
    _marketSettingsMarket = null;
    _marketSettingsFailure = null;
    _changeSettingFailure = null;
    _changingSetting = null;
  }

  /// What was held for one market's operational log, and any refusal of a note.
  void _forgetMarketNotes() {
    _marketNotes = null;
    _marketNotesMarket = null;
    _marketNotesPage = 0;
    _marketNotesTotal = 0;
    _marketNotesHaveMore = false;
    _marketNotesFailure = null;
    _writeNoteFailure = null;
  }

  /// What was held for one market's stock reviews, and any refusal of an ask.
  void _forgetStockReviews() {
    _stockReviews = null;
    _stockReviewsMarket = null;
    _stockReviewsPage = 0;
    _stockReviewsTotal = 0;
    _stockReviewsHaveMore = false;
    _loadingStockReviews = false;
    _loadingMoreStockReviews = false;
    _stockReviewsFailure = null;
    _askingAboutProductId = null;
    _askFailure = null;
  }

  /// What was held for one market's support issues, and any refusal of an
  /// assignment, which is the state of nothing once the market has changed.
  void _forgetSupportIssues() {
    _supportIssues = null;
    _supportIssuesMarket = null;
    _supportIssuesPage = 0;
    _supportIssuesTotal = 0;
    _supportIssuesHaveMore = false;
    _loadingSupportIssues = false;
    _loadingMoreSupportIssues = false;
    _supportIssuesFailure = null;
    _assigningIssueId = null;
    _assignmentFailure = null;
  }

  /// Reads who the admin is and what they may do again, which the app does when the server says that a part it offered is not included
  /// in the grant: the list it holds is out of date. What was held for what is no longer included is thrown away with the rest.
  Future<void> refreshProfile() async {
    if (_stage != PlatformAdminStage.signedIn || _refreshingProfile) return;

    final int session = _sessionEpoch;
    _refreshingProfile = true;
    final PlatformAdminResult<PlatformAdminProfile> result = await platformAdminServiceInterface.profile();

    if (session != _sessionEpoch) return;

    _refreshingProfile = false;
    if (_endedBy(result.failure)) return;

    final PlatformAdminProfile? current = result.value;
    if (current != null) _applyProfile(current);
    notifyListeners();
  }

  void onAppBackgrounded() {
    if (_stage == PlatformAdminStage.signedIn) _backgroundedAt ??= _now();
  }

  /// True when the app was away long enough that what it held has been thrown
  /// away, and the screen in front has to ask again.
  Future<bool> onAppResumed() async {
    final DateTime? since = _backgroundedAt;
    _backgroundedAt = null;

    final bool awayLongEnough = since != null && _now().difference(since) >= backgroundGrace;
    if (_stage != PlatformAdminStage.signedIn || !awayLongEnough) return false;

    final int session = _sessionEpoch;
    _forgetResponses();
    notifyListeners();

    final PlatformAdminResult<PlatformAdminProfile> result = await platformAdminServiceInterface.profile();

    if (session + 1 != _sessionEpoch) return false;
    if (_endedBy(result.failure)) return false;

    final PlatformAdminProfile? current = result.value;
    if (current != null) _applyProfile(current);
    notifyListeners();
    return true;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _forgetEverything();
    super.dispose();
  }

  /// A session is open. The answer that opened it says who signed in and nothing of what they may do: that is read
  /// from the API now, before anything is shown, so that the shell offers only what the grant includes.
  Future<bool> _enter(PlatformAdminSignIn signIn) async {
    final PlatformAdminResult<PlatformAdminProfile> result = await platformAdminServiceInterface.profile();
    if (_disposed) return false;
    if (_endedBy(result.failure)) return false;

    _forgetEverything();
    final PlatformAdminProfile? profile = result.value;

    if (profile == null) {
      // The session is open and could not be checked: the shell asks again, from the session it has kept.
      _restoreFailure = result.failure;
      _stage = PlatformAdminStage.restoreFailed;
      notifyListeners();
      return false;
    }

    _applyProfile(profile);
    _recoveryCodesLeft = signIn.recoveryCodesLeft;
    _stage = PlatformAdminStage.signedIn;
    notifyListeners();
    return true;
  }

  void _endSecondFactor(PlatformAdminSecondFactorEnd end) {
    _resetSecondFactor();
    _secondFactorEnd = end;
    _stage = PlatformAdminStage.signedOut;
    notifyListeners();
  }

  /// Everything of the second step, the challenge first: nothing of it outlives the step.
  void _resetSecondFactor() {
    _challenge = null;
    _triesLeft = PlatformAdminMfaChallenge.maxTries;
    _verifyingSecondFactor = false;
    _secondFactorFailure = null;
    _secondFactorWaitEndsAt = null;
  }

  /// Ends the session of this app after the server has refused it, and says so. The
  /// token was dropped by the repository that met the refusal.
  bool _endedBy(PlatformAdminFailure? failure) {
    if (failure?.kind != PlatformAdminFailureKind.unauthenticated) return false;

    _endSession();
    return true;
  }

  /// What a part of the shell with a controller of its own was refused is heard here, as every refusal of a call made
  /// here is: a session the server ended is over, and a grant that lost a part is read again.
  Future<void> hear(PlatformAdminFailure? failure) async {
    if (!_endedBy(failure)) await _readAgainIfRefused(<PlatformAdminFailure?>[failure]);
  }

  void _endSession() {
    _forgetEverything();
    _sessionEnded = true;
    _stage = PlatformAdminStage.signedOut;
    notifyListeners();
  }

  /// A refusal for a part of the API the grant leaves out, once, however many calls met it together.
  Future<void> _readAgainIfRefused(Iterable<PlatformAdminFailure?> failures) async {
    final bool refused =
        failures.any((PlatformAdminFailure? failure) => failure?.kind == PlatformAdminFailureKind.capabilityNotAllowed);
    if (refused) await refreshProfile();
  }

  void _applyProfile(PlatformAdminProfile profile) {
    final PlatformAdminProfile? previous = _profile;
    _profile = profile;

    final bool accessChanged = previous != null &&
        (previous.scope != profile.scope ||
            !listEquals(previous.markets, profile.markets) ||
            !setEquals(previous.capabilities, profile.capabilities));
    if (!accessChanged) return;

    _accessEpoch++;
    _forgetResponses();
    if (!profile.canSee(_market)) _putInView(PlatformMarketCode.all);
  }

  /// What was counted for the market the viewer was looking at.
  void _forgetMarketData() {
    _marketEpoch++;
    _overviews.clear();
    _health.clear();
    _loadingOverview = null;
    _loadingHealth = null;
    _overviewFailure = null;
    _healthFailure = null;
    _alerts.clear();
    _loadingAlerts = null;
    _loadingMoreAlerts = false;
    _alertsFailure = null;
    _openingAlertId = null;
    _openAlertFailure = null;
    _acknowledgingAlertId = null;
    _acknowledgeFailure = null;
    _orders.clear();
    _ordersEnvelopes.clear();
    _loadingOrders = null;
    _loadingMoreOrders = false;
    _ordersFailure = null;
    _returns.clear();
    _returnsEnvelopes.clear();
    _loadingReturns = null;
    _loadingMoreReturns = false;
    _returnsFailure = null;
    _products.clear();
    _productsEnvelopes.clear();
    _loadingProducts = null;
    _loadingMoreProducts = false;
    _productsFailure = null;
    _inventory.clear();
    _inventoryEnvelopes.clear();
    _loadingInventory = null;
    _loadingMoreInventory = false;
    _inventoryFailure = null;
    _sellers.clear();
    _sellersEnvelopes.clear();
    _loadingSellers = null;
    _loadingMoreSellers = false;
    _sellersFailure = null;
    _logistics.clear();
    _loadingLogistics = null;
    _logisticsFailure = null;
    _configuration.clear();
    _loadingConfiguration = null;
    _configurationFailure = null;
    _reports.clear();
    _loadingReport = null;
    _reportFailure = null;
  }

  /// Every answer the server has given, and everything about asking for them again.
  void _forgetResponses() {
    _sessionEpoch++;
    _forgetMarketData();
    _directory = null;
    _directoryRefused = false;
    _refreshingProfile = false;
    _sessions = null;
    _loadingSessions = false;
    _endingSessionId = null;
    _endingOtherSessions = false;
    _sessionsFailure = null;
    _devices = null;
    _loadingDevices = false;
    _registeringDevice = false;
    _forgettingDeviceId = null;
    _devicesFailure = null;
    _deviceObstacle = null;
    _thisPhoneId = null;
    _exporting = false;
    _steppingUp = false;
    _exportFailure = null;
    _stepUpFailure = null;
    _stepUpFreshUntil = null;
    _auditLines = null;
    _auditPage = 0;
    _auditHasMore = false;
    _loadingAudit = false;
    _loadingMoreAudit = false;
    _auditFailure = null;
    _forgetSupportIssues();
    _forgetStockReviews();
    _forgetMarketNotes();
    _forgetMarketSettings();
    _forgetSellerTaskApprovals();
  }

  /// Every answer, and who it was for, and what the viewer had chosen.
  void _forgetEverything() {
    _forgetResponses();
    _profile = null;
    _putInView(PlatformMarketCode.all);
    _windowDays = null;
    _alertSeverity = null;
    _backgroundedAt = null;
    _signInFailure = null;
    _restoreFailure = null;
    _resetSecondFactor();
    _secondFactorEnd = null;
    _recoveryCodesLeft = null;
    _recoveryWarningDismissed = false;
  }
}
