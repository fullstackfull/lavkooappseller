import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';

/// One shop that sells in one market, and how much of this market's catalogue it
/// holds.
///
/// The shop is named and the person behind it is NOT. The trading name is what
/// the storefront publishes to every shopper, as a product's name is; the
/// account holder's own name, e-mail and telephone number are neither shown here
/// nor read to build this, and [sellerId] is what an operator follows into the
/// desktop panel for the rest.
///
/// A shop is in this market because its PRODUCTS are, so a shop that sells in
/// three markets is in three of these lists; [liveProducts] counts only the ones
/// of THIS market.
class PlatformSellerModel {
  /// The account the shop belongs to. An id and never a name.
  final int sellerId;

  /// The shop row itself. Null where this installation keeps no shops table, or
  /// where the account has no shop row: an account with no shop is not a shop
  /// with an id of nothing.
  final int? shopId;

  /// The trading name the storefront publishes. Null for the same reasons
  /// [shopId] is.
  final String? shopName;

  /// Where the shop's approval stands, in the platform's own word for it. Null
  /// where the row records none.
  final String? status;

  /// How many live products of THIS market the shop holds.
  final int liveProducts;

  const PlatformSellerModel({
    required this.sellerId,
    required this.liveProducts,
    this.shopId,
    this.shopName,
    this.status,
  });

  factory PlatformSellerModel.fromJson(Map<String, dynamic> json) =>
      PlatformSellerModel(
        sellerId: PlatformJson.count(json['seller_id']),
        shopId: PlatformJson.integer(json['shop_id']),
        shopName: PlatformJson.string(json['shop_name']),
        status: PlatformJson.string(json['status']),
        liveProducts: PlatformJson.count(json['live_products']),
      );
}

/// How many employees of the platform hold this market, and whether that scope
/// is kept and enforced at all.
///
/// [enforced] is here because a count cannot carry it. Both market scopes ship
/// dormant: while the switch is off, or before the table exists, EVERY principal
/// reaches every market. "Nobody is scoped to Kuwait" and "scopes are off here,
/// so everybody reaches Kuwait" are opposite facts that look identical in a
/// number, so the switch is said beside the figures; and an installation with no
/// table at all answers null rather than nought.
class PlatformEmployeeScope {
  final bool recorded;
  final bool enforced;

  /// How many employees name this market. Null where the scope is not recorded.
  final int? scopedToThisMarket;

  /// How many employees name no market at all, and so reach every one. Null for
  /// the same reason.
  final int? withoutAScope;

  /// The platform's own word for why the figures do not mean what they appear
  /// to, or null when they do.
  final String? reason;

  const PlatformEmployeeScope({
    required this.recorded,
    required this.enforced,
    this.scopedToThisMarket,
    this.withoutAScope,
    this.reason,
  });

  factory PlatformEmployeeScope.fromJson(Map<String, dynamic> json) =>
      PlatformEmployeeScope(
        recorded: PlatformJson.flag(json['recorded']),
        enforced: PlatformJson.flag(json['enforced']),
        scopedToThisMarket: PlatformJson.integer(json['scoped_to_this_market']),
        withoutAScope: PlatformJson.integer(json['without_a_scope']),
        reason: PlatformJson.string(json['reason']),
      );
}

/// How many of the shops' own people hold this market, read the same way and
/// with the same two switches.
///
/// It counts two different things from [PlatformEmployeeScope] and is a shape of
/// its own for that reason: the accounts a market was granted to and the staff
/// those accounts employ are not the platform's employees, and one class with
/// four nameless figures would have hidden which was which.
class PlatformShopPrincipalScope {
  final bool recorded;
  final bool enforced;

  /// How many shop ACCOUNTS were granted this market. Null where the scope is
  /// not recorded.
  final int? shopsGrantedThisMarket;

  /// How many of those shops' STAFF were granted it. Null for the same reason.
  final int? staffGrantedThisMarket;

  final String? reason;

  const PlatformShopPrincipalScope({
    required this.recorded,
    required this.enforced,
    this.shopsGrantedThisMarket,
    this.staffGrantedThisMarket,
    this.reason,
  });

  factory PlatformShopPrincipalScope.fromJson(Map<String, dynamic> json) =>
      PlatformShopPrincipalScope(
        recorded: PlatformJson.flag(json['recorded']),
        enforced: PlatformJson.flag(json['enforced']),
        shopsGrantedThisMarket:
            PlatformJson.integer(json['shops_granted_this_market']),
        staffGrantedThisMarket:
            PlatformJson.integer(json['staff_granted_this_market']),
        reason: PlatformJson.string(json['reason']),
      );
}

/// A page of one market's shops, the largest holding first, with the two figures
/// that are the whole answer's rather than a row's.
///
/// No window, for the reason the stock lists carry none: which shops sell in a
/// market is a state and not something that happened between two dates.
///
/// [inHouseProducts] is apart from the rows on purpose. The platform's own
/// products are not a seventh shop, and giving the platform a seller id of
/// nothing would make it read as one.
class PlatformSellerPage {
  final List<PlatformSellerModel> sellers;

  /// The ONE market this page is of. The server refuses `all` with a 422, as it
  /// does for every other drill-down.
  final String market;
  final DateTime? generatedAt;

  /// How many live products of this market the platform sells itself.
  final int inHouseProducts;

  final PlatformEmployeeScope employees;
  final PlatformShopPrincipalScope shopPrincipals;

  final int page;
  final int perPage;
  final bool hasMore;

  const PlatformSellerPage({
    required this.sellers,
    required this.market,
    required this.inHouseProducts,
    required this.employees,
    required this.shopPrincipals,
    required this.page,
    required this.perPage,
    required this.hasMore,
    this.generatedAt,
  });

  factory PlatformSellerPage.fromJson(
      Map<String, dynamic> data, Map<String, dynamic> meta) {
    final Map<String, dynamic> staff = PlatformJson.map(data['allowed_staff']);

    return PlatformSellerPage(
      sellers: PlatformJson.maps(data['sellers'])
          .map(PlatformSellerModel.fromJson)
          .toList(),
      market: PlatformJson.string(data['market']) ?? PlatformMarketCode.all,
      generatedAt: PlatformJson.moment(data['generated_at']),
      inHouseProducts: PlatformJson.count(data['in_house_products']),
      // An answer with no `allowed_staff` member comes from a server that does
      // not say, and nothing is claimed kept on its behalf: both halves then read
      // as unrecorded, which is the reading that shows no figures at all.
      employees:
          PlatformEmployeeScope.fromJson(PlatformJson.map(staff['admin'])),
      shopPrincipals: PlatformShopPrincipalScope.fromJson(
          PlatformJson.map(staff['seller'])),
      page: PlatformJson.integer(meta['page']) ?? 1,
      perPage: PlatformJson.count(meta['per_page']),
      hasMore: PlatformJson.flag(meta['has_more']),
    );
  }
}
