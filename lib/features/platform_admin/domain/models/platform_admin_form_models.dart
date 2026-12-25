import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';

/// What was typed for a new product. The product is made hidden and without a price, whatever is in here.
class PlatformNewProduct {
  /// The words by the language they are in, each with a name and a description.
  final List<PlatformProductWords> words;
  final String code;
  final int? categoryId;
  final PlatformPickedPicture? picture;

  const PlatformNewProduct(
      {required this.words, required this.code, this.categoryId, this.picture});
}

/// What was chosen for a new banner. It is made hidden.
class PlatformNewBanner {
  final String place;
  final String url;
  final String title;
  final String subTitle;
  final String buttonText;
  final PlatformPickedPicture picture;
  final PlatformPickedPicture? mobilePicture;

  const PlatformNewBanner({
    required this.place,
    required this.url,
    required this.title,
    required this.subTitle,
    required this.buttonText,
    required this.picture,
    this.mobilePicture,
  });
}

enum PlatformCouponKind {
  percentage,
  amount;
}

/// What was typed for a new coupon, which is made switched off. The figures are sent as they were typed: this app reads
/// none of them, and the server judges each one by the rules of the panel.
class PlatformNewCoupon {
  final String title;
  final String code;
  final PlatformCouponKind kind;
  final String discount;
  final String leastBasket;
  final String mostDiscount;
  final String limit;
  final DateTime from;
  final DateTime until;

  const PlatformNewCoupon({
    required this.title,
    required this.code,
    required this.kind,
    required this.discount,
    required this.leastBasket,
    required this.mostDiscount,
    required this.limit,
    required this.from,
    required this.until,
  });
}

class PlatformNewCampaign {
  final String name;
  final String page;
  final DateTime from;
  final DateTime until;

  const PlatformNewCampaign(
      {required this.name,
      required this.page,
      required this.from,
      required this.until});
}
