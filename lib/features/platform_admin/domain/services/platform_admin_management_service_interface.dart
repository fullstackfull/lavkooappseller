import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_settling_models.dart';

/// The daily management of the platform, as the screens ask for it (F-036).
abstract interface class PlatformAdminManagementServiceInterface {
  Future<PlatformAdminResult<List<PlatformReadinessRequirement>>>
      marketReadiness({required String market});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformOwnProduct>>>
      ownProducts({
    required String market,
    required int page,
    String? state,
    String search = '',
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> ownProduct(
      {required int productId});

  Future<PlatformAdminResult<PlatformOwnProduct>> draftProduct({
    required String market,
    required PlatformNewProduct product,
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductWords({
    required int productId,
    required PlatformProductWords words,
  });

  /// Sends only what is not as it was in [seen].
  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductDetails({
    required int productId,
    required PlatformProductDetails seen,
    required PlatformProductDetails details,
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> addProductPicture({
    required int productId,
    required bool isMain,
    required PlatformPickedPicture picture,
  });

  Future<PlatformAdminResult<PlatformOwnProduct>> showOrHideProduct(
      {required int productId, required bool isVisible});

  Future<PlatformAdminResult<PlatformOrderStep>> orderStep(
      {required int orderId});

  Future<PlatformAdminResult<PlatformOrderStep>> moveOrder(
      {required PlatformOrderStep order, required String to});

  Future<PlatformAdminResult<bool>> openOrCloseSupportIssue(
      {required int issueId, required bool isOpen});

  Future<PlatformAdminResult<PlatformOrderEnding>> orderEnding(
      {required int orderId, required PlatformOrderEnd end});

  Future<PlatformAdminResult<PlatformOrderEnding>> endOrder(
      {required PlatformOrderEnding order, required PlatformOrderEnd end});

  Future<PlatformAdminResult<PlatformOrderRider>> orderRider(
      {required int orderId});

  Future<PlatformAdminResult<PlatformOrderRider>> appointRider(
      {required PlatformOrderRider order, required int riderId});

  Future<PlatformAdminResult<PlatformOfflinePayment>> offlinePayment(
      {required int orderId});

  Future<PlatformAdminResult<PlatformOfflinePayment>> confirmOfflinePayment(
      {required PlatformOfflinePayment payment});

  Future<PlatformAdminResult<PlatformConversation>> conversation(
      {required int issueId});

  Future<PlatformAdminResult<PlatformConversation>> answerCustomer(
      {required PlatformConversation conversation, required String text});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformBannerModel>>>
      banners({
    required String market,
    required int page,
  });

  Future<PlatformAdminResult<PlatformBannerModel>> draftBanner({
    required String market,
    required PlatformNewBanner banner,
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
    required bool isShown,
  });

  Future<PlatformAdminResult<PlatformManagedPage<PlatformCouponDraft>>>
      couponDrafts({
    required String market,
    required int page,
  });

  Future<PlatformAdminResult<PlatformCouponDraft>> draftCoupon({
    required String market,
    required PlatformNewCoupon coupon,
  });

  Future<PlatformAdminResult<PlatformManagedPage<PlatformCampaignDraft>>>
      campaignDrafts({
    required String market,
    required int page,
  });

  Future<PlatformAdminResult<PlatformCampaignDraft>> draftCampaign({
    required String market,
    required PlatformNewCampaign campaign,
  });

  /// A picture out of the phone's gallery, or null where none was chosen.
  Future<PlatformPickedPicture?> pickPicture();
}
