import 'dart:typed_data';

import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// One page of what a market has, and what the server says beside the rows that a form over them needs.
class PlatformManagedPage<T> {
  final List<T> rows;
  final int page;
  final int total;
  final bool hasMore;
  final Map<String, dynamic> meta;

  const PlatformManagedPage({
    required this.rows,
    required this.page,
    required this.total,
    required this.hasMore,
    this.meta = const <String, dynamic>{},
  });

  factory PlatformManagedPage.fromJson(
    Object? data,
    Map<String, dynamic> meta,
    T Function(Map<String, dynamic> row) read,
  ) =>
      PlatformManagedPage<T>(
        rows: PlatformJson.maps(data).map(read).toList(),
        page: PlatformJson.integer(meta['page']) ?? 1,
        total: PlatformJson.count(meta['total']),
        hasMore: PlatformJson.flag(meta['has_more']),
        meta: meta,
      );

  /// These rows with the ones of [next] after them.
  PlatformManagedPage<T> followedBy(PlatformManagedPage<T> next) =>
      PlatformManagedPage<T>(
        rows: <T>[...rows, ...next.rows],
        page: next.page,
        total: next.total,
        hasMore: next.hasMore,
        meta: next.meta,
      );
}

/// A picture chosen on this phone and not sent yet. It is held in memory and written nowhere.
class PlatformPickedPicture {
  final String name;
  final Uint8List bytes;

  const PlatformPickedPicture({required this.name, required this.bytes});
}

class PlatformProductCategory {
  final int id;
  final String name;

  const PlatformProductCategory({required this.id, required this.name});

  static List<PlatformProductCategory> listFrom(Object? value) =>
      <PlatformProductCategory>[
        for (final Map<String, dynamic> row in PlatformJson.maps(value))
          if (PlatformJson.integer(row['id']) case final int id)
            PlatformProductCategory(
                id: id, name: PlatformJson.string(row['name']) ?? '#$id'),
      ];
}

/// The name and the description of a product in one language of the shop.
class PlatformProductWords {
  final String locale;
  final String name;
  final String description;

  const PlatformProductWords(
      {required this.locale, required this.name, required this.description});
}

/// One of the platform's OWN products, with what may be looked after from here: its words, its pictures and
/// whether customers see it. The server sends no price and no stock of it, and there is no place for one.
class PlatformOwnProduct {
  static const String visible = 'visible';
  static const String hidden = 'hidden';

  final int id;
  final String name;
  final String? code;
  final String state;
  final String? picture;
  final DateTime? updatedAt;

  /// Only of a product that was opened; empty and null for a row of the list.
  final String? market;
  final List<PlatformProductWords> words;
  final List<String> pictures;
  final int mostPictures;
  final bool hasPrice;
  final PlatformProductDetails? details;

  /// The units the platform sells in.
  final List<String> units;

  const PlatformOwnProduct({
    required this.id,
    required this.name,
    required this.state,
    this.code,
    this.picture,
    this.updatedAt,
    this.market,
    this.words = const <PlatformProductWords>[],
    this.pictures = const <String>[],
    this.mostPictures = 0,
    this.hasPrice = false,
    this.details,
    this.units = const <String>[],
  });

  bool get isVisible => state == visible;

  factory PlatformOwnProduct.fromJson(Map<String, dynamic> json) =>
      PlatformOwnProduct(
        id: PlatformJson.count(json['id']),
        name: PlatformJson.string(json['name']) ?? '',
        code: PlatformJson.string(json['code']),
        state: PlatformJson.string(json['state']) ?? hidden,
        picture: PlatformJson.string(json['picture']),
        updatedAt: PlatformJson.moment(json['updated_at']),
        market: PlatformJson.string(json['market']),
        words: <PlatformProductWords>[
          for (final Map<String, dynamic> row
              in PlatformJson.maps(json['words']))
            PlatformProductWords(
              locale: PlatformJson.string(row['locale']) ?? '',
              name: PlatformJson.string(row['name']) ?? '',
              description: PlatformJson.string(row['description']) ?? '',
            ),
        ],
        pictures: PlatformJson.strings(json['pictures']),
        mostPictures: PlatformJson.count(json['most_pictures']),
        hasPrice: PlatformJson.flag(json['has_price']),
        details: PlatformProductDetails.orNone(json['details']),
        units: PlatformJson.strings(json['units']),
      );
}

/// How a product is filed: its code, its category, the unit it is sold in and the least a customer may order.
class PlatformProductDetails {
  final String? code;
  final int? categoryId;
  final String? unit;
  final int leastQuantity;

  const PlatformProductDetails(
      {required this.code,
      required this.categoryId,
      required this.unit,
      required this.leastQuantity});

  static PlatformProductDetails? orNone(Object? value) {
    if (value is! Map) return null;
    final Map<String, dynamic> json = PlatformJson.map(value);

    return PlatformProductDetails(
      code: PlatformJson.string(json['code']),
      categoryId: PlatformJson.integer(json['category_id']),
      unit: PlatformJson.string(json['unit']),
      leastQuantity: PlatformJson.integer(json['minimum_order_qty']) ?? 1,
    );
  }

  /// Only what is not as it was in [before], so that nothing else is touched.
  Map<String, Object?> changedFrom(PlatformProductDetails before) =>
      <String, Object?>{
        if (code != before.code) 'code': code,
        if (categoryId != before.categoryId) 'category_id': categoryId,
        if (unit != before.unit) 'unit': unit,
        if (leastQuantity != before.leastQuantity)
          'minimum_order_qty': leastQuantity,
      };
}

/// Where one order stands, and the steps the server says are ahead of it. No step that settles money is ever in [next].
class PlatformOrderStep {
  final int id;
  final String market;
  final String status;
  final List<String> next;

  const PlatformOrderStep(
      {required this.id,
      required this.market,
      required this.status,
      required this.next});

  factory PlatformOrderStep.fromJson(Map<String, dynamic> json) =>
      PlatformOrderStep(
        id: PlatformJson.count(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        status: PlatformJson.string(json['status']) ?? '',
        next: PlatformJson.strings(json['next']),
      );
}

/// One thing a market must have before it is sold in, and whether it has it.
class PlatformReadinessRequirement {
  final String name;
  final bool isMet;

  const PlatformReadinessRequirement({required this.name, required this.isMet});

  factory PlatformReadinessRequirement.fromJson(Map<String, dynamic> json) =>
      PlatformReadinessRequirement(
        name: PlatformJson.string(json['requirement']) ?? '',
        isMet: PlatformJson.flag(json['is_met']),
      );
}

class PlatformBannerModel {
  static const String shown = 'shown';
  static const String hidden = 'hidden';

  final int id;
  final String place;
  final String state;
  final String? title;
  final String? subTitle;
  final String? buttonText;
  final String? url;
  final String? picture;

  /// The one phones are shown. None where they are shown [picture].
  final String? mobilePicture;

  /// False for a banner that also runs in a market this operator does not see.
  final bool mayChange;

  const PlatformBannerModel({
    required this.id,
    required this.place,
    required this.state,
    required this.mayChange,
    this.title,
    this.subTitle,
    this.buttonText,
    this.url,
    this.picture,
    this.mobilePicture,
  });

  bool get isShown => state == shown;

  factory PlatformBannerModel.fromJson(Map<String, dynamic> json) =>
      PlatformBannerModel(
        id: PlatformJson.count(json['id']),
        place: PlatformJson.string(json['place']) ?? '',
        state: PlatformJson.string(json['state']) ?? hidden,
        title: PlatformJson.string(json['title']),
        subTitle: PlatformJson.string(json['sub_title']),
        buttonText: PlatformJson.string(json['button_text']),
        url: PlatformJson.string(json['url']),
        picture: PlatformJson.string(json['picture']),
        mobilePicture: PlatformJson.string(json['mobile_picture']),
        mayChange: PlatformJson.flag(json['may_change']),
      );
}

/// A coupon that is switched off. What it takes off a price is not among what the server sends.
class PlatformCouponDraft {
  final int id;
  final String title;
  final String code;
  final String? startDate;
  final String? expireDate;

  const PlatformCouponDraft(
      {required this.id,
      required this.title,
      required this.code,
      this.startDate,
      this.expireDate});

  factory PlatformCouponDraft.fromJson(Map<String, dynamic> json) =>
      PlatformCouponDraft(
        id: PlatformJson.count(json['id']),
        title: PlatformJson.string(json['title']) ?? '',
        code: PlatformJson.string(json['code']) ?? '',
        startDate: PlatformJson.string(json['start_date']),
        expireDate: PlatformJson.string(json['expire_date']),
      );
}

class PlatformCampaignDraft {
  final int id;
  final String name;
  final String page;
  final DateTime? startsAt;
  final DateTime? endsAt;

  const PlatformCampaignDraft(
      {required this.id,
      required this.name,
      required this.page,
      this.startsAt,
      this.endsAt});

  factory PlatformCampaignDraft.fromJson(Map<String, dynamic> json) =>
      PlatformCampaignDraft(
        id: PlatformJson.count(json['id']),
        name: PlatformJson.string(json['name']) ?? '',
        page: PlatformJson.string(json['page']) ?? '',
        startsAt: PlatformJson.moment(json['starts_at']),
        endsAt: PlatformJson.moment(json['ends_at']),
      );
}
