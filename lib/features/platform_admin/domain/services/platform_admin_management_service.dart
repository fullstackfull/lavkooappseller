import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_settling_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_management_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_management_service_interface.dart';

class PlatformAdminManagementService
    implements PlatformAdminManagementServiceInterface {
  /// The most the API gives a page of any of these lists.
  static const int perPage = 50;

  final PlatformAdminManagementRepositoryInterface repository;
  final Future<PlatformPickedPicture?> Function() choosePicture;

  const PlatformAdminManagementService(
      {required this.repository, required this.choosePicture});

  @override
  Future<PlatformAdminResult<List<PlatformReadinessRequirement>>>
      marketReadiness({required String market}) =>
          repository.marketReadiness(market: market);

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformOwnProduct>>>
      ownProducts({
    required String market,
    required int page,
    String? state,
    String search = '',
  }) =>
          repository.ownProducts(
              market: market,
              page: page,
              perPage: perPage,
              state: state,
              search: _given(search));

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> ownProduct(
          {required int productId}) =>
      repository.ownProduct(productId: productId);

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> draftProduct({
    required String market,
    required PlatformNewProduct product,
  }) =>
      repository.draftProduct(
        market: market,
        fields: <String, String?>{
          for (final PlatformProductWords words
              in product.words) ...<String, String?>{
            'words[${words.locale}][name]': _given(words.name),
            'words[${words.locale}][description]': _given(words.description),
          },
          'code': _given(product.code),
          'category_id': product.categoryId?.toString(),
        },
        picture: product.picture,
      );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductWords({
    required int productId,
    required PlatformProductWords words,
  }) =>
      repository.writeProductWords(
        productId: productId,
        locale: words.locale,
        name: words.name.trim(),
        description: words.description.trim(),
      );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductDetails({
    required int productId,
    required PlatformProductDetails seen,
    required PlatformProductDetails details,
  }) =>
      repository.writeProductDetails(
          productId: productId, changed: details.changedFrom(seen));

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> addProductPicture({
    required int productId,
    required bool isMain,
    required PlatformPickedPicture picture,
  }) =>
      repository.addProductPicture(
          productId: productId,
          place: isMain ? 'main' : 'gallery',
          picture: picture);

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> showOrHideProduct({
    required int productId,
    required bool isVisible,
  }) =>
      repository.showOrHideProduct(
        productId: productId,
        state:
            isVisible ? PlatformOwnProduct.visible : PlatformOwnProduct.hidden,
      );

  @override
  Future<PlatformAdminResult<PlatformOrderStep>> orderStep(
          {required int orderId}) =>
      repository.orderStep(orderId: orderId);

  @override
  Future<PlatformAdminResult<PlatformOrderStep>> moveOrder(
          {required PlatformOrderStep order, required String to}) =>
      repository.moveOrder(orderId: order.id, from: order.status, to: to);

  @override
  Future<PlatformAdminResult<bool>> openOrCloseSupportIssue(
          {required int issueId, required bool isOpen}) =>
      repository.openOrCloseSupportIssue(
          issueId: issueId, status: isOpen ? 'open' : 'close');

  @override
  Future<PlatformAdminResult<PlatformOrderEnding>> orderEnding(
          {required int orderId, required PlatformOrderEnd end}) =>
      repository.orderEnding(orderId: orderId, end: end);

  @override
  Future<PlatformAdminResult<PlatformOrderEnding>> endOrder(
          {required PlatformOrderEnding order,
          required PlatformOrderEnd end}) =>
      repository.endOrder(orderId: order.id, end: end, from: order.status);

  @override
  Future<PlatformAdminResult<PlatformOrderRider>> orderRider(
          {required int orderId}) =>
      repository.orderRider(orderId: orderId);

  @override
  Future<PlatformAdminResult<PlatformOrderRider>> appointRider(
          {required PlatformOrderRider order, required int riderId}) =>
      repository.appointRider(
          orderId: order.id, riderId: riderId, seen: order.riderId ?? 0);

  @override
  Future<PlatformAdminResult<PlatformOfflinePayment>> offlinePayment(
          {required int orderId}) =>
      repository.offlinePayment(orderId: orderId);

  @override
  Future<PlatformAdminResult<PlatformOfflinePayment>> confirmOfflinePayment(
          {required PlatformOfflinePayment payment}) =>
      repository.confirmOfflinePayment(
          orderId: payment.id, stamp: payment.stamp);

  @override
  Future<PlatformAdminResult<PlatformConversation>> conversation(
          {required int issueId}) =>
      repository.conversation(issueId: issueId);

  @override
  Future<PlatformAdminResult<PlatformConversation>> answerCustomer(
          {required PlatformConversation conversation, required String text}) =>
      repository.answerCustomer(
          issueId: conversation.id,
          text: text.trim(),
          seen: conversation.lastId);

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformBannerModel>>>
      banners({
    required String market,
    required int page,
  }) =>
          repository.banners(market: market, page: page, perPage: perPage);

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> draftBanner({
    required String market,
    required PlatformNewBanner banner,
  }) =>
      repository.draftBanner(
        market: market,
        fields: <String, String?>{
          'place': banner.place,
          'url': _given(banner.url),
          'title': _given(banner.title),
          'sub_title': _given(banner.subTitle),
          'button_text': _given(banner.buttonText),
        },
        pictures: <String, PlatformPickedPicture?>{
          'picture': banner.picture,
          'mobile_picture': banner.mobilePicture,
        },
      );

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> writeBannerWords({
    required String market,
    required int bannerId,
    required String title,
    required String subTitle,
    required String buttonText,
  }) =>
      repository.writeBannerWords(
        market: market,
        bannerId: bannerId,
        title: title.trim(),
        subTitle: subTitle.trim(),
        buttonText: buttonText.trim(),
      );

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> replaceBannerPictures({
    required String market,
    required int bannerId,
    PlatformPickedPicture? picture,
    PlatformPickedPicture? mobilePicture,
  }) =>
      repository.replaceBannerPictures(
        market: market,
        bannerId: bannerId,
        picture: picture,
        mobilePicture: mobilePicture,
      );

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> showOrHideBanner({
    required String market,
    required int bannerId,
    required bool isShown,
  }) =>
      repository.showOrHideBanner(
        market: market,
        bannerId: bannerId,
        state: isShown ? PlatformBannerModel.shown : PlatformBannerModel.hidden,
      );

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformCouponDraft>>>
      couponDrafts({
    required String market,
    required int page,
  }) =>
          repository.couponDrafts(market: market, page: page, perPage: perPage);

  @override
  Future<PlatformAdminResult<PlatformCouponDraft>> draftCoupon({
    required String market,
    required PlatformNewCoupon coupon,
  }) =>
      repository.draftCoupon(
        market: market,
        fields: <String, String?>{
          'title': _given(coupon.title),
          'code': _given(coupon.code),
          'discount_type': coupon.kind.name,
          'discount': _given(coupon.discount),
          'min_purchase': _given(coupon.leastBasket),
          'max_discount': coupon.kind == PlatformCouponKind.percentage
              ? _given(coupon.mostDiscount)
              : null,
          'limit': _given(coupon.limit),
          'start_date': _day(coupon.from),
          'expire_date': _day(coupon.until),
        },
      );

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformCampaignDraft>>>
      campaignDrafts({
    required String market,
    required int page,
  }) =>
          repository.campaignDrafts(
              market: market, page: page, perPage: perPage);

  @override
  Future<PlatformAdminResult<PlatformCampaignDraft>> draftCampaign({
    required String market,
    required PlatformNewCampaign campaign,
  }) =>
      repository.draftCampaign(
        market: market,
        fields: <String, String?>{
          'name': _given(campaign.name),
          'page': campaign.page,
          'starts_at': _day(campaign.from),
          // The day that is chosen is the last one it runs, so it ends when that day does.
          'ends_at': '${_day(campaign.until)} 23:59:59',
        },
      );

  @override
  Future<PlatformPickedPicture?> pickPicture() => choosePicture();

  static String? _given(String typed) =>
      typed.trim().isEmpty ? null : typed.trim();

  /// A day as the server writes one, in its own digits whatever language the page is in.
  static String _day(DateTime day) =>
      DateFormat('yyyy-MM-dd', 'en').format(day);
}
