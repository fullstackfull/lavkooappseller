import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_settling_models.dart';

/// The daily management of the platform (F-036): what may be read and changed, with a market named wherever there is no row to take one from.
abstract interface class PlatformAdminManagementRepositoryInterface {
  Future<PlatformAdminResult<List<PlatformReadinessRequirement>>>
      marketReadiness({required String market});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformOwnProduct>>>
      ownProducts({
    required String market,
    required int page,
    required int perPage,
    String? state,
    String? search,
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> ownProduct(
      {required int productId});

  Future<PlatformAdminResult<PlatformOwnProduct>> draftProduct({
    required String market,
    required Map<String, String?> fields,
    PlatformPickedPicture? picture,
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductWords({
    required int productId,
    required String locale,
    required String name,
    required String description,
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> addProductPicture({
    required int productId,
    required String place,
    required PlatformPickedPicture picture,
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductDetails(
      {required int productId, required Map<String, Object?> changed});

  Future<PlatformAdminResult<PlatformOwnProduct>> showOrHideProduct(
      {required int productId, required String state});

  Future<PlatformAdminResult<PlatformOrderStep>> orderStep(
      {required int orderId});

  Future<PlatformAdminResult<PlatformOrderStep>> moveOrder({
    required int orderId,
    required String from,
    required String to,
  });

  Future<PlatformAdminResult<bool>> openOrCloseSupportIssue(
      {required int issueId, required String status});

  Future<PlatformAdminResult<PlatformOrderEnding>> orderEnding(
      {required int orderId, required PlatformOrderEnd end});

  Future<PlatformAdminResult<PlatformOrderEnding>> endOrder({
    required int orderId,
    required PlatformOrderEnd end,
    required String from,
  });

  Future<PlatformAdminResult<PlatformOrderRider>> orderRider(
      {required int orderId});

  Future<PlatformAdminResult<PlatformOrderRider>> appointRider({
    required int orderId,
    required int riderId,
    required int seen,
  });

  Future<PlatformAdminResult<PlatformOfflinePayment>> offlinePayment(
      {required int orderId});

  Future<PlatformAdminResult<PlatformOfflinePayment>> confirmOfflinePayment(
      {required int orderId, required String stamp});

  Future<PlatformAdminResult<PlatformConversation>> conversation(
      {required int issueId});

  Future<PlatformAdminResult<PlatformConversation>> answerCustomer({
    required int issueId,
    required String text,
    required int seen,
  });

  Future<PlatformAdminResult<PlatformManagedPage<PlatformBannerModel>>>
      banners({
    required String market,
    required int page,
    required int perPage,
  });

  Future<PlatformAdminResult<PlatformBannerModel>> draftBanner({
    required String market,
    required Map<String, String?> fields,
    required Map<String, PlatformPickedPicture?> pictures,
  });

  Future<PlatformAdminResult<PlatformBannerModel>> writeBannerWords({
    required String market,
    required int bannerId,
    required String title,
    required String subTitle,
    required String buttonText,
  });

  Future<PlatformAdminResult<PlatformBannerModel>> replaceBannerPictures({
    required String market,
    required int bannerId,
    PlatformPickedPicture? picture,
    PlatformPickedPicture? mobilePicture,
  });

  Future<PlatformAdminResult<PlatformBannerModel>> showOrHideBanner({
    required String market,
    required int bannerId,
    required String state,
  });

  Future<PlatformAdminResult<PlatformManagedPage<PlatformCouponDraft>>>
      couponDrafts({
    required String market,
    required int page,
    required int perPage,
  });

  Future<PlatformAdminResult<PlatformCouponDraft>> draftCoupon({
    required String market,
    required Map<String, String?> fields,
  });

  Future<PlatformAdminResult<PlatformManagedPage<PlatformCampaignDraft>>>
      campaignDrafts({
    required String market,
    required int page,
    required int perPage,
  });

  Future<PlatformAdminResult<PlatformCampaignDraft>> draftCampaign({
    required String market,
    required Map<String, String?> fields,
  });
}
