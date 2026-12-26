import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';

/// What one variant of a product costs, and how many there are of it.
class PlatformVariantFigures {
  final String key;
  final String price;
  final int stock;
  final int held;

  const PlatformVariantFigures(
      {required this.key,
      required this.price,
      required this.stock,
      required this.held});

  factory PlatformVariantFigures.fromJson(Map<String, dynamic> json) =>
      PlatformVariantFigures(
        key: PlatformJson.string(json['key']) ?? '',
        price: PlatformJson.string(json['price']) ?? '',
        stock: PlatformJson.count(json['stock']),
        held: PlatformJson.count(json['held']),
      );
}

/// The price, the discount and the stock of a product, as the server wrote them.
///
/// An amount is the server's own text, in the money of the market and with its decimals, and is sent back letter for
/// letter: that is how the server knows what this phone was looking at. The app works nothing out of it.
class PlatformProductFigures {
  final int id;
  final String name;
  final String market;
  final String currency;
  final int decimals;
  final String price;
  final String discount;
  final String discountType;
  final int stock;
  final int held;
  final List<PlatformVariantFigures> variants;

  /// The word of the API for why the price, or the stock, is looked after somewhere else; null where it is set here.
  final String? priceIsNotSetHere;
  final String? stockIsNotSetHere;

  /// The reasons a change of stock can give.
  final List<String> reasons;

  const PlatformProductFigures({
    required this.id,
    required this.name,
    required this.market,
    required this.currency,
    required this.decimals,
    required this.price,
    required this.discount,
    required this.discountType,
    required this.stock,
    required this.held,
    required this.variants,
    required this.reasons,
    this.priceIsNotSetHere,
    this.stockIsNotSetHere,
  });

  static const String percent = 'percent';
  static const String flat = 'flat';

  factory PlatformProductFigures.fromJson(Map<String, dynamic> json) =>
      PlatformProductFigures(
        id: PlatformJson.count(json['id']),
        name: PlatformJson.string(json['name']) ?? '',
        market: PlatformJson.string(json['market']) ?? '',
        currency: PlatformJson.string(json['currency']) ?? '',
        decimals: PlatformJson.count(json['decimals']),
        price: PlatformJson.string(json['price']) ?? '',
        discount: PlatformJson.string(json['discount']) ?? '',
        discountType: PlatformJson.string(json['discount_type']) ?? flat,
        stock: PlatformJson.count(json['stock']),
        held: PlatformJson.count(json['held']),
        variants: PlatformJson.maps(json['variants'])
            .map(PlatformVariantFigures.fromJson)
            .toList(),
        reasons: PlatformJson.strings(json['reasons']),
        priceIsNotSetHere: PlatformJson.string(json['price_is_not_set_here']),
        stockIsNotSetHere: PlatformJson.string(json['stock_is_not_set_here']),
      );

  PlatformProductPrice get asPrice => PlatformProductPrice(
        price: price,
        discount: discount,
        discountType: discountType,
        variants: <String, String>{
          for (final PlatformVariantFigures variant in variants)
            variant.key: variant.price
        },
      );

  int stockOf(String? variant) => _ofVariant(variant)?.stock ?? stock;

  int heldOf(String? variant) => _ofVariant(variant)?.held ?? held;

  PlatformVariantFigures? _ofVariant(String? variant) => variants
      .where((PlatformVariantFigures each) => each.key == variant)
      .firstOrNull;
}

/// A price as it is typed or as it was read, in the amounts of the page.
class PlatformProductPrice {
  final String price;
  final String discount;
  final String discountType;
  final Map<String, String> variants;

  const PlatformProductPrice(
      {required this.price,
      required this.discount,
      required this.discountType,
      required this.variants});

  Map<String, Object?> toJson() => <String, Object?>{
        'price': price,
        'discount': discount,
        'discount_type': discountType,
        if (variants.isNotEmpty)
          'variants': <Map<String, String>>[
            for (final MapEntry<String, String> variant in variants.entries)
              <String, String>{'key': variant.key, 'price': variant.value},
          ],
      };
}

/// One change of a stock: what it becomes, what it was when the page was read, and why.
class PlatformStockChange {
  final int stock;
  final int seen;
  final String reason;
  final String note;
  final String? variant;

  const PlatformStockChange(
      {required this.stock,
      required this.seen,
      required this.reason,
      this.note = '',
      this.variant});
}

/// A row that is off or on, and the stamp it was read with, which goes back with every change of it.
abstract interface class PlatformSwitchable {
  static const String active = 'active';
  static const String draft = 'draft';

  int get id;
  String get title;
  String get stamp;
  bool get isOn;
}

class PlatformOfferProduct {
  final int id;
  final String name;
  final String? code;
  final bool isOwn;
  final String? picture;

  const PlatformOfferProduct(
      {required this.id,
      required this.name,
      required this.isOwn,
      this.code,
      this.picture});

  static List<PlatformOfferProduct> listFrom(Object? value) =>
      <PlatformOfferProduct>[
        for (final Map<String, dynamic> row in PlatformJson.maps(value))
          PlatformOfferProduct(
            id: PlatformJson.count(row['id']),
            name: PlatformJson.string(row['name']) ?? '',
            code: PlatformJson.string(row['code']),
            isOwn: PlatformJson.flag(row['is_own']),
            picture: PlatformJson.string(row['picture']),
          ),
      ];
}

/// An offer of one market: its name in each language, its days, its picture and the products in it.
class PlatformOffer implements PlatformSwitchable {
  static const String flash = 'flash_deal';
  static const String featured = 'feature_deal';

  @override
  final int id;
  @override
  final String title;
  @override
  final String stamp;
  final String kind;
  final String state;
  final Map<String, String> words;
  final String startDate;
  final String endDate;
  final String? picture;
  final int productsCount;

  /// False for an offer that also runs in a market this operator does not see.
  final bool mayChange;

  /// Only of an offer that was opened, and [found] only where a search was asked.
  final List<PlatformOfferProduct> products;
  final List<PlatformOfferProduct> found;

  /// The offers that were switched off so that this one could be on.
  final int stoodDown;

  const PlatformOffer({
    required this.id,
    required this.title,
    required this.stamp,
    required this.kind,
    required this.state,
    required this.words,
    required this.startDate,
    required this.endDate,
    required this.productsCount,
    required this.mayChange,
    this.picture,
    this.products = const <PlatformOfferProduct>[],
    this.found = const <PlatformOfferProduct>[],
    this.stoodDown = 0,
  });

  @override
  bool get isOn => state == PlatformSwitchable.active;

  factory PlatformOffer.fromJson(Map<String, dynamic> json) => PlatformOffer(
        id: PlatformJson.count(json['id']),
        title: PlatformJson.string(json['title']) ?? '',
        stamp: PlatformJson.string(json['stamp']) ?? '',
        kind: PlatformJson.string(json['kind']) ?? '',
        state: PlatformJson.string(json['state']) ?? PlatformSwitchable.draft,
        words: <String, String>{
          for (final MapEntry<String, dynamic> word
              in PlatformJson.map(json['words']).entries)
            word.key: PlatformJson.string(word.value) ?? '',
        },
        startDate: PlatformJson.string(json['start_date']) ?? '',
        endDate: PlatformJson.string(json['end_date']) ?? '',
        picture: PlatformJson.string(json['picture']),
        productsCount: PlatformJson.count(json['products_count']),
        mayChange: PlatformJson.flag(json['may_change']),
        products: PlatformOfferProduct.listFrom(json['products']),
        found: PlatformOfferProduct.listFrom(json['found']),
        stoodDown: PlatformJson.list(json['stood_down']).length,
      );
}

/// What a form of an offer holds. [kind] is chosen once, when the offer is made.
class PlatformOfferForm {
  final String kind;
  final Map<String, String> words;
  final DateTime from;
  final DateTime until;
  final PlatformPickedPicture? picture;

  const PlatformOfferForm(
      {required this.kind,
      required this.words,
      required this.from,
      required this.until,
      this.picture});
}

/// A coupon of the platform in one market, on or off, with its figures as the server wrote them.
class PlatformCoupon implements PlatformSwitchable {
  static const String percentage = 'percentage';

  @override
  final int id;
  @override
  final String title;
  @override
  final String stamp;
  final String code;
  final String state;
  final String discountType;
  final String discount;
  final String minPurchase;
  final String? maxDiscount;
  final int? limit;
  final String startDate;
  final String expireDate;
  final String currency;

  /// False for a coupon that names a seller or a customer: it is switched here and changed on the web.
  final bool mayChange;

  const PlatformCoupon({
    required this.id,
    required this.title,
    required this.stamp,
    required this.code,
    required this.state,
    required this.discountType,
    required this.discount,
    required this.minPurchase,
    required this.startDate,
    required this.expireDate,
    required this.currency,
    required this.mayChange,
    this.maxDiscount,
    this.limit,
  });

  @override
  bool get isOn => state == PlatformSwitchable.active;

  bool get isPercentage => discountType == percentage;

  factory PlatformCoupon.fromJson(Map<String, dynamic> json) => PlatformCoupon(
        id: PlatformJson.count(json['id']),
        title: PlatformJson.string(json['title']) ?? '',
        stamp: PlatformJson.string(json['stamp']) ?? '',
        code: PlatformJson.string(json['code']) ?? '',
        state: PlatformJson.string(json['state']) ?? PlatformSwitchable.draft,
        discountType: PlatformJson.string(json['discount_type']) ?? percentage,
        discount: PlatformJson.string(json['discount']) ?? '',
        minPurchase: PlatformJson.string(json['min_purchase']) ?? '',
        maxDiscount: PlatformJson.string(json['max_discount']),
        limit: PlatformJson.integer(json['limit']),
        startDate: PlatformJson.string(json['start_date']) ?? '',
        expireDate: PlatformJson.string(json['expire_date']) ?? '',
        currency: PlatformJson.string(json['currency']) ?? '',
        mayChange: PlatformJson.flag(json['may_change']),
      );
}

/// One thing a rule of a set can be about, as the server lists them.
class PlatformSetField {
  static const String set = 'set';
  static const String boolean = 'boolean';

  final String key;
  final String type;
  final List<String> operators;

  const PlatformSetField(
      {required this.key, required this.type, required this.operators});

  static List<PlatformSetField> listFrom(Object? value) => <PlatformSetField>[
        for (final Map<String, dynamic> row in PlatformJson.maps(value))
          PlatformSetField(
            key: PlatformJson.string(row['key']) ?? '',
            type: PlatformJson.string(row['type']) ?? '',
            operators: PlatformJson.strings(row['operators']),
          ),
      ];
}

/// What a product has to meet to be in a set. The value is a number, a list of ids or a yes, by the kind of its field.
class PlatformSetRule {
  final String field;
  final String operator;
  final Object? value;

  const PlatformSetRule(
      {required this.field, required this.operator, required this.value});

  factory PlatformSetRule.fromJson(Map<String, dynamic> json) =>
      PlatformSetRule(
        field: PlatformJson.string(json['field']) ?? '',
        operator: PlatformJson.string(json['operator']) ?? '',
        value: json['value'],
      );

  Map<String, Object?> toJson() =>
      <String, Object?>{'field': field, 'operator': operator, 'value': value};
}

/// A set of products a section of a theme can be filled from. It belongs to every market at once.
class PlatformProductSet implements PlatformSwitchable {
  @override
  final int id;
  final String name;
  @override
  final String stamp;
  final String state;
  final List<PlatformSetRule> rules;
  final String sortBy;
  final bool mayChange;

  /// Only of a set that was opened: the names of the first products it has in the market in view.
  final List<String> products;

  const PlatformProductSet({
    required this.id,
    required this.name,
    required this.stamp,
    required this.state,
    required this.rules,
    required this.sortBy,
    required this.mayChange,
    this.products = const <String>[],
  });

  @override
  String get title => name;

  @override
  bool get isOn => state == PlatformSwitchable.active;

  factory PlatformProductSet.fromJson(Map<String, dynamic> json) =>
      PlatformProductSet(
        id: PlatformJson.count(json['id']),
        name: PlatformJson.string(json['name']) ?? '',
        stamp: PlatformJson.string(json['stamp']) ?? '',
        state: PlatformJson.string(json['state']) ?? PlatformSwitchable.draft,
        rules: PlatformJson.maps(json['rules'])
            .map(PlatformSetRule.fromJson)
            .toList(),
        sortBy: PlatformJson.string(json['sort_by']) ?? '',
        mayChange: PlatformJson.flag(json['may_change']),
        products: <String>[
          for (final Map<String, dynamic> product
              in PlatformJson.maps(json['products']))
            PlatformJson.string(product['name']) ?? '',
        ],
      );
}

class PlatformSetForm {
  final String name;
  final List<PlatformSetRule> rules;
  final String sortBy;

  const PlatformSetForm(
      {required this.name, required this.rules, required this.sortBy});
}
