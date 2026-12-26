double? _number(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('${value ?? ''}');

String? _text(Object? value) {
  final String text = '${value ?? ''}'.trim();
  return text.isEmpty ? null : text;
}

Map<String, dynamic> _map(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

List<T> _each<T>(Object? rows, T Function(Map<String, dynamic>) read) =>
    rows is List
        ? rows
            .whereType<Map>()
            .map((Map row) => read(Map<String, dynamic>.from(row)))
            .toList()
        : <T>[];

/// Who answered, where and when. Everyone of the shop reads the same answer.
class OfferAnswerModel {
  const OfferAnswerModel({this.by, this.byType, this.through, this.at});

  factory OfferAnswerModel.fromJson(Map<String, dynamic> json) =>
      OfferAnswerModel(
        by: _text(json['by']),
        byType: _text(json['by_type']),
        through: _text(json['through']),
        at: _text(json['at']),
      );

  final String? by;

  /// `seller` for the account holder, `seller_staff` for a person of the staff.
  final String? byType;

  /// `seller_app` or `vendor_panel`.
  final String? through;
  final String? at;
}

/// How an offer stands with this shop.
enum PlatformOfferState {
  waiting('waiting'),
  agreed('agreed'),
  agreedBeforehand('agreed_beforehand'),
  refused('refused');

  const PlatformOfferState(this.key);

  final String key;

  /// A state this build has never heard of is read from the one thing that matters about it: whether the shop pays.
  static PlatformOfferState parse(Object? value, {required bool shopPaysNow}) =>
      values
          .where((PlatformOfferState state) => state.key == value)
          .firstOrNull ??
      (shopPaysNow ? agreed : waiting);
}

/// When and where an offer holds.
class OfferTermsModel {
  const OfferTermsModel(
      {this.isFreeDelivery = false, this.starts, this.ends, this.market});

  factory OfferTermsModel.fromJson(Map<String, dynamic> json) =>
      OfferTermsModel(
        isFreeDelivery: json['coupon_type'] == 'free_delivery',
        starts: _text(json['starts']),
        ends: _text(json['ends']),
        market: _text(json['market']),
      );

  final bool isFreeDelivery;
  final String? starts;
  final String? ends;
  final String? market;
}

/// The amounts of a coupon as the server writes them, in the money of the market it is for: the app cannot tell which that is.
class OfferAmountsModel {
  const OfferAmountsModel(
      {this.discount, this.maximumDiscount, this.minimumPurchase});

  factory OfferAmountsModel.fromJson(Map<String, dynamic> json) =>
      OfferAmountsModel(
        discount: _text(json['discount']),
        maximumDiscount: _text(json['maximum_discount']),
        minimumPurchase: _text(json['minimum_purchase']),
      );

  final String? discount;
  final String? maximumDiscount;
  final String? minimumPurchase;
}

/// One discount of the platform that asks this shop to pay a part of it.
class PlatformOfferModel {
  const PlatformOfferModel({
    required this.key,
    required this.isASet,
    required this.shopPercent,
    required this.state,
    required this.shopPaysNow,
    this.title,
    this.code,
    this.discountPercent,
    this.shopPaysOfEachHundredSold,
    this.terms = const OfferTermsModel(),
    this.amounts = const OfferAmountsModel(),
    this.products = const <String>[],
    this.answered,
  });

  factory PlatformOfferModel.fromJson(Map<String, dynamic> json) {
    final bool shopPaysNow = json['shop_pays_now'] == true;

    return PlatformOfferModel(
      key: '${json['key'] ?? ''}',
      isASet: json['source'] == 'set',
      title: _text(json['title']),
      code: _text(json['code']),
      shopPercent: _number(json['shop_percent']) ?? 0,
      discountPercent: _number(json['discount_percent']),
      shopPaysOfEachHundredSold:
          _number(json['shop_pays_of_each_hundred_sold']),
      terms: OfferTermsModel.fromJson(_map(json['terms'])),
      amounts: OfferAmountsModel.fromJson(_map(json['amounts'])),
      products: _each(json['products'],
          (Map<String, dynamic> item) => _text(item['name'])).nonNulls.toList(),
      state: PlatformOfferState.parse(json['state'], shopPaysNow: shopPaysNow),
      shopPaysNow: shopPaysNow,
      answered: json['answered'] is Map
          ? OfferAnswerModel.fromJson(
              Map<String, dynamic>.from(json['answered'] as Map))
          : null,
    );
  }

  /// Names the exact terms. Changed terms are another offer with another key, and an answer to the old one is not taken.
  final String key;
  final bool isASet;
  final String? title;
  final String? code;

  /// The part of the discount the shop is asked for, not of the price.
  final double shopPercent;
  final double? discountPercent;
  final double? shopPaysOfEachHundredSold;
  final OfferTermsModel terms;
  final OfferAmountsModel amounts;

  /// The goods of this shop in a set.
  final List<String> products;
  final PlatformOfferState state;
  final bool shopPaysNow;
  final OfferAnswerModel? answered;
}

/// What the shop agreed to beforehand, and by whom.
class StandingAgreementModel {
  const StandingAgreementModel({
    required this.shopPercentUpTo,
    required this.discountPercentUpTo,
    required this.until,
    required this.answered,
  });

  factory StandingAgreementModel.fromJson(Map<String, dynamic> json) =>
      StandingAgreementModel(
        shopPercentUpTo: _number(json['shop_percent_up_to']) ?? 0,
        discountPercentUpTo: _number(json['discount_percent_up_to']) ?? 0,
        until: _text(json['until']),
        answered: OfferAnswerModel.fromJson(json),
      );

  final double shopPercentUpTo;
  final double discountPercentUpTo;
  final String? until;
  final OfferAnswerModel answered;
}

/// The answer of `platform-offers`.
class PlatformOffersModel {
  const PlatformOffersModel({
    required this.isOffered,
    this.offers = const <PlatformOfferModel>[],
    this.agreedBeforehand,
  });

  factory PlatformOffersModel.fromJson(Map<String, dynamic> json) =>
      PlatformOffersModel(
        isOffered: json['is_offered'] == true,
        offers: _each(json['offers'], PlatformOfferModel.fromJson),
        agreedBeforehand: json['agreed_beforehand'] is Map
            ? StandingAgreementModel.fromJson(
                Map<String, dynamic>.from(json['agreed_beforehand'] as Map))
            : null,
      );

  /// False where the marketplace does not share discounts, and then there is nothing to show.
  final bool isOffered;
  final List<PlatformOfferModel> offers;
  final StandingAgreementModel? agreedBeforehand;

  int get waiting => offers
      .where((PlatformOfferModel offer) =>
          offer.state == PlatformOfferState.waiting)
      .length;
}

/// One decision of the shop, as it was made: the terms are those it was made on, whatever became of the offer since.
class OfferDecisionModel {
  const OfferDecisionModel({
    required this.source,
    required this.decision,
    required this.shopPercent,
    required this.answered,
    this.title,
    this.code,
    this.discountPercentUpTo,
    this.until,
  });

  factory OfferDecisionModel.fromJson(Map<String, dynamic> json) =>
      OfferDecisionModel(
        source: '${json['source'] ?? ''}',
        title: _text(json['title']),
        code: _text(json['code']),
        shopPercent: _number(json['shop_percent']) ?? 0,
        discountPercentUpTo: _number(json['discount_percent_up_to']),
        until: _text(json['until']),
        decision: '${json['decision'] ?? ''}',
        answered: OfferAnswerModel.fromJson(json),
      );

  /// `coupon`, `set`, or `standing` for what was agreed beforehand.
  final String source;

  /// `accepted`, `refused` or `ended`.
  final String decision;
  final double shopPercent;
  final String? title;
  final String? code;
  final double? discountPercentUpTo;
  final String? until;
  final OfferAnswerModel answered;
}

class OfferHistoryModel {
  const OfferHistoryModel({required this.totalSize, required this.decisions});

  factory OfferHistoryModel.fromJson(Map<String, dynamic> json) =>
      OfferHistoryModel(
        totalSize: _number(json['total_size'])?.toInt() ?? 0,
        decisions: _each(json['history'], OfferDecisionModel.fromJson),
      );

  final int totalSize;
  final List<OfferDecisionModel> decisions;
}
