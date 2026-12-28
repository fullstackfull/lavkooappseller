import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';

/// The sales over time, the prices, the stock, the offers, the coupons and the sets of products of the platform, as the platform admin API serves them.
abstract class PlatformAdminCommerceRepositoryInterface {
  Future<PlatformAdminResult<PlatformTrends>> trends(
      {required String market, String? from});

  Future<PlatformAdminResult<PlatformProductFigures>> figures(
      {required int productId});

  Future<PlatformAdminResult<PlatformProductFigures>> setPrice(
      {required int productId, required Map<String, Object?> body});

  Future<PlatformAdminResult<PlatformProductFigures>> setStock(
      {required int productId, required Map<String, Object?> body});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformOffer>>> offers(
      {required String market, required int page, required int perPage});

  Future<PlatformAdminResult<PlatformOffer>> offer(
      {required String market, required int offerId, String? search});

  /// A new offer where [offerId] is null.
  Future<PlatformAdminResult<PlatformOffer>> writeOffer({
    required String market,
    required Map<String, String?> fields,
    int? offerId,
    PlatformPickedPicture? picture,
  });

  Future<PlatformAdminResult<PlatformOffer>> writeOfferProducts(
      {required String market,
      required int offerId,
      required Map<String, Object?> body});

  Future<PlatformAdminResult<PlatformOffer>> switchOffer(
      {required String market,
      required int offerId,
      required String stamp,
      required String state});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformCoupon>>> coupons(
      {required String market,
      required int page,
      required int perPage,
      String? state});

  Future<PlatformAdminResult<PlatformCoupon>> writeCoupon(
      {required String market,
      required int couponId,
      required Map<String, Object?> body});

  Future<PlatformAdminResult<PlatformCoupon>> switchCoupon(
      {required String market,
      required int couponId,
      required String stamp,
      required String state});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformProductSet>>>
      productSets(
          {required String market, required int page, required int perPage});

  Future<PlatformAdminResult<PlatformProductSet>> productSet(
      {required String market, required int setId});

  /// A new set where [setId] is null.
  Future<PlatformAdminResult<PlatformProductSet>> writeProductSet(
      {required String market, required Map<String, Object?> body, int? setId});

  Future<PlatformAdminResult<PlatformProductSet>> switchProductSet(
      {required String market,
      required int setId,
      required String stamp,
      required String state});
}
