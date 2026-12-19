import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';

/// The selling company a market trades as.
///
/// Its own name and the name it trades under are separate facts and only the
/// first is always there: a company that has no trade name is not a company
/// whose trade name is its own.
class PlatformLegalEntity {
  final int? id;
  final String? name;
  final String? tradeName;

  const PlatformLegalEntity({this.id, this.name, this.tradeName});

  factory PlatformLegalEntity.fromJson(Map<String, dynamic> json) =>
      PlatformLegalEntity(
        id: PlatformJson.integer(json['id']),
        name: PlatformJson.string(json['name']),
        tradeName: PlatformJson.string(json['trade_name']),
      );
}

/// The activation state a market is recorded in, and when.
///
/// [implicit] is the whole point of the block: a market with no record of its
/// own is not in no state, it is in the platform's default one, and an operator
/// reading `draft` needs to know whether anybody decided that. [stopMode] is
/// only a paused market's, so it is null for every other state rather than
/// carrying a word that would read as a second verdict.
///
/// The operator who made the change and the message written for shoppers are
/// deliberately not here: the API does not send them, because neither is needed
/// to say whether a market is selling.
class PlatformLifecycleState {
  final String? state;
  final String? stopMode;
  final DateTime? changedAt;

  /// Whether the state is the platform's default rather than a recorded
  /// decision. Null where the server says nothing, which is not the same as a
  /// recorded one.
  final bool? implicit;

  const PlatformLifecycleState(
      {this.state, this.stopMode, this.changedAt, this.implicit});

  factory PlatformLifecycleState.fromJson(Map<String, dynamic> json) =>
      PlatformLifecycleState(
        state: PlatformJson.string(json['state']),
        stopMode: PlatformJson.string(json['stop_mode']),
        changedAt: PlatformJson.moment(json['changed_at']),
        implicit: json['implicit'] is bool ? json['implicit'] as bool : null,
      );
}

/// What one market is configured to be: where it is served, in what money, by
/// which company, and whether it is selling.
class PlatformMarketSettings {
  final String? path;
  final String? currency;
  final bool active;

  /// Whether the platform's storefront switch is on at all. A market may be
  /// active while the platform serves no storefront, which is two facts and not
  /// one.
  ///
  /// **Named `storefrontsOn` and not `storefrontsEnabled`** although the server's
  /// member is `storefronts_enabled`: this app already has a
  /// `storefrontsEnabled`, the compile-time flag that decides whether the market
  /// selector exists at all, and `test/market_selector/market_source_rules_test`
  /// forbids any file under `lib` from naming it as an argument, so that no
  /// screen can state an answer of its own instead of following the build. This
  /// field is the SERVER's report about one market and decides nothing here;
  /// spelling it the same way would have made the two indistinguishable to that
  /// guard, and the guard is right to be that blunt.
  final bool storefrontsOn;

  final PlatformLegalEntity? legalEntity;
  final PlatformLifecycleState lifecycle;

  const PlatformMarketSettings({
    required this.active,
    required this.storefrontsOn,
    required this.lifecycle,
    this.path,
    this.currency,
    this.legalEntity,
  });

  factory PlatformMarketSettings.fromJson(Map<String, dynamic> json) =>
      PlatformMarketSettings(
        path: PlatformJson.string(json['path']),
        currency: PlatformJson.string(json['currency']),
        active: PlatformJson.flag(json['active']),
        storefrontsOn: PlatformJson.flag(json['storefronts_enabled']),
        // Null where no company is recorded for the market, which is a thing to
        // say and not an empty company to draw.
        legalEntity: json['legal_entity'] is Map
            ? PlatformLegalEntity.fromJson(
                PlatformJson.map(json['legal_entity']))
            : null,
        lifecycle: PlatformLifecycleState.fromJson(
            PlatformJson.map(json['lifecycle'])),
      );
}

/// The campaigns that are this market's own.
///
/// [couponsOfThisMarket] is null, never zero, while the installation keeps no
/// campaign per market: a market with no coupons of its own and a platform whose
/// coupons belong to nobody in particular are different facts, and only the
/// first is a market's to fix.
class PlatformCampaignState {
  final bool recorded;
  final bool keptPerMarket;
  final int? couponsOfThisMarket;
  final String? reason;

  const PlatformCampaignState({
    required this.recorded,
    required this.keptPerMarket,
    this.couponsOfThisMarket,
    this.reason,
  });

  factory PlatformCampaignState.fromJson(Map<String, dynamic> json) =>
      PlatformCampaignState(
        recorded: PlatformJson.flag(json['recorded']),
        keptPerMarket: PlatformJson.flag(json['kept_per_market']),
        couponsOfThisMarket:
            PlatformJson.integer(json['coupons_of_this_market']),
        reason: PlatformJson.string(json['reason']),
      );
}

/// The legal texts a market has published, by the selling gate's own verdict.
///
/// [requiredDocuments] is how many texts this market needs at all, so a market
/// that is not ready can be told from one that needs nothing. It is read as a
/// number that may be absent rather than as a count, because a missing member
/// read as zero would say this market needs nothing.
class PlatformPolicyState {
  final bool legalReady;

  /// Whether the market keeps the texts it has always had and is ready without
  /// the ones the gate would otherwise require.
  final bool grandfathered;

  final int? requiredDocuments;
  final DateTime? nextTextTakesEffectAt;

  const PlatformPolicyState({
    required this.legalReady,
    required this.grandfathered,
    this.requiredDocuments,
    this.nextTextTakesEffectAt,
  });

  factory PlatformPolicyState.fromJson(Map<String, dynamic> json) =>
      PlatformPolicyState(
        legalReady: PlatformJson.flag(json['legal_ready']),
        grandfathered: PlatformJson.flag(json['grandfathered']),
        requiredDocuments: PlatformJson.integer(json['required_documents']),
        nextTextTakesEffectAt:
            PlatformJson.moment(json['next_text_takes_effect_at']),
      );
}

/// Whether a published theme serves this market's pages, and the gate's own word
/// for why.
///
/// [askedBeforeAMarketMaySell] ships off, so a ready market may be ready because
/// nobody is asking -- which is why [reason] is beside the verdict and not
/// instead of it.
class PlatformThemeState {
  final bool ready;
  final String? reason;
  final bool askedBeforeAMarketMaySell;

  const PlatformThemeState({
    required this.ready,
    required this.askedBeforeAMarketMaySell,
    this.reason,
  });

  factory PlatformThemeState.fromJson(Map<String, dynamic> json) =>
      PlatformThemeState(
        ready: PlatformJson.flag(json['ready']),
        reason: PlatformJson.string(json['reason']),
        askedBeforeAMarketMaySell:
            PlatformJson.flag(json['asked_before_a_market_may_sell']),
      );
}

/// How a customer of this market reaches support.
///
/// The API answers that support is not kept per market on this installation,
/// which is a fact about the platform and not an omission: there is one help
/// desk. Modelled rather than assumed, so an installation that one day keeps a
/// desk per market has somewhere to say so.
class PlatformSupportState {
  final bool recorded;
  final String? reason;

  const PlatformSupportState({required this.recorded, this.reason});

  factory PlatformSupportState.fromJson(Map<String, dynamic> json) =>
      PlatformSupportState(
        recorded: PlatformJson.flag(json['recorded']),
        reason: PlatformJson.string(json['reason']),
      );
}

/// The marketplaces this market sells through.
///
/// [enabledAccounts] is counted apart from [accounts] because an account that
/// exists and is switched off is a market with an integration nobody is using,
/// which reads as neither connected nor absent. Both are null, never zero, while
/// the accounts are not kept per market.
class PlatformMarketplaceIntegration {
  final bool recorded;
  final bool keptPerMarket;
  final int? accounts;
  final int? enabledAccounts;
  final String? reason;

  const PlatformMarketplaceIntegration({
    required this.recorded,
    required this.keptPerMarket,
    this.accounts,
    this.enabledAccounts,
    this.reason,
  });

  factory PlatformMarketplaceIntegration.fromJson(Map<String, dynamic> json) =>
      PlatformMarketplaceIntegration(
        recorded: PlatformJson.flag(json['recorded']),
        keptPerMarket: PlatformJson.flag(json['kept_per_market']),
        accounts: PlatformJson.integer(json['accounts']),
        enabledAccounts: PlatformJson.integer(json['enabled_accounts']),
        reason: PlatformJson.string(json['reason']),
      );
}

/// Which books this market's figures are drafted into.
///
/// A set of books belongs to a legal person, so the connection is the selling
/// company's: [ownConnection] false means the platform-wide one is standing in
/// for it, and null means there is no connection to belong to anybody. Both are
/// read as nullable booleans on purpose -- a flag would read "nothing is
/// recorded" as "not connected", which is a finding where the truth is a
/// question this installation cannot be asked.
class PlatformAccountingIntegration {
  final bool recorded;
  final bool? connected;
  final bool? ownConnection;
  final String? reason;

  const PlatformAccountingIntegration({
    required this.recorded,
    this.connected,
    this.ownConnection,
    this.reason,
  });

  factory PlatformAccountingIntegration.fromJson(Map<String, dynamic> json) =>
      PlatformAccountingIntegration(
        recorded: PlatformJson.flag(json['recorded']),
        connected: json['connected'] is bool ? json['connected'] as bool : null,
        ownConnection: json['own_connection'] is bool
            ? json['own_connection'] as bool
            : null,
        reason: PlatformJson.string(json['reason']),
      );
}

/// What ONE market is CONFIGURED to be: its settings and activation state, its
/// campaigns, its published policies, its theme, how its customers reach
/// support, and whether its integrations are wired.
///
/// A STATE and not a list: no page and no window, because how a market is set up
/// is not something that happened between two dates.
///
/// Every verdict in it is the verdict of the code that decides it -- the
/// lifecycle record, the legal gate, the theme gate, the accounting connections
/// -- so nothing here is worked out again from the figures beside it. A screen
/// that recomputed any of them would eventually disagree with the thing it
/// describes, and nothing would say which half was lying.
class PlatformConfigurationState {
  final String market;
  final DateTime? generatedAt;

  /// The server's member is `settings`; the field is not, because `.settings` is
  /// the one way a Flutter route carries data and this shell's source rules
  /// forbid the spelling anywhere in it. The rule is a blunt regular expression
  /// on purpose -- a narrower one would be easier to slip past -- so the name
  /// moves and the rule stays.
  final PlatformMarketSettings marketSettings;
  final PlatformCampaignState campaigns;
  final PlatformPolicyState policies;
  final PlatformThemeState theme;
  final PlatformSupportState customerService;
  final PlatformMarketplaceIntegration marketplace;
  final PlatformAccountingIntegration accounting;

  const PlatformConfigurationState({
    required this.market,
    required this.marketSettings,
    required this.campaigns,
    required this.policies,
    required this.theme,
    required this.customerService,
    required this.marketplace,
    required this.accounting,
    this.generatedAt,
  });

  factory PlatformConfigurationState.fromJson(Map<String, dynamic> data) {
    final Map<String, dynamic> integrations =
        PlatformJson.map(data['integrations']);

    return PlatformConfigurationState(
      market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
      generatedAt: PlatformJson.moment(data['generated_at']),
      marketSettings:
          PlatformMarketSettings.fromJson(PlatformJson.map(data['settings'])),
      campaigns:
          PlatformCampaignState.fromJson(PlatformJson.map(data['campaigns'])),
      policies:
          PlatformPolicyState.fromJson(PlatformJson.map(data['policies'])),
      theme: PlatformThemeState.fromJson(PlatformJson.map(data['theme'])),
      customerService: PlatformSupportState.fromJson(
          PlatformJson.map(data['customer_service'])),
      marketplace: PlatformMarketplaceIntegration.fromJson(
          PlatformJson.map(integrations['marketplace'])),
      accounting: PlatformAccountingIntegration.fromJson(
          PlatformJson.map(integrations['accounting'])),
    );
  }
}
