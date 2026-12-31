import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_settling_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_management_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_session_holder.dart';

/// Asks for the daily management of the platform. It keeps nothing, the token included: the session is asked for with every call.
class PlatformAdminManagementRepository
    implements PlatformAdminManagementRepositoryInterface {
  final PlatformAdminApiClient apiClient;
  final PlatformAdminSessionHolder session;

  const PlatformAdminManagementRepository(
      {required this.apiClient, required this.session});

  @override
  Future<PlatformAdminResult<List<PlatformReadinessRequirement>>>
      marketReadiness({required String market}) =>
          session.asTheOperator<List<PlatformReadinessRequirement>>(
            (String token) => apiClient.get(
              '/market-readiness',
              bearerToken: token,
              query: <String, String>{'market': market},
            ),
            (PlatformAdminReply reply) => reply.data is List
                ? PlatformJson.maps(reply.data)
                    .map(PlatformReadinessRequirement.fromJson)
                    .toList()
                : null,
          );

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformOwnProduct>>>
      ownProducts({
    required String market,
    required int page,
    required int perPage,
    String? state,
    String? search,
  }) =>
          session.asTheOperator<PlatformManagedPage<PlatformOwnProduct>>(
            (String token) => apiClient.get(
              '/own-products',
              bearerToken: token,
              query: <String, String>{
                'market': market,
                'page': '$page',
                'per_page': '$perPage',
                if (state != null) 'state': state,
                if (search != null) 'search': search,
              },
            ),
            _page(PlatformOwnProduct.fromJson),
          );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> ownProduct(
          {required int productId}) =>
      session.asTheOperator<PlatformOwnProduct>(
        (String token) =>
            apiClient.get('/own-products/$productId', bearerToken: token),
        _row(PlatformOwnProduct.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> draftProduct({
    required String market,
    required Map<String, String?> fields,
    PlatformPickedPicture? picture,
  }) =>
      session.asTheOperator<PlatformOwnProduct>(
        (String token) => apiClient.postForm(
          '/own-products',
          bearerToken: token,
          query: <String, String>{'market': market},
          fields: fields,
          pictures: <String, PlatformPickedPicture?>{'picture': picture},
        ),
        _row(PlatformOwnProduct.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductWords({
    required int productId,
    required String locale,
    required String name,
    required String description,
  }) =>
      session.asTheOperator<PlatformOwnProduct>(
        (String token) => apiClient.post(
          '/own-products/$productId/words',
          bearerToken: token,
          body: <String, Object?>{
            'locale': locale,
            'name': name,
            'description': description
          },
        ),
        _row(PlatformOwnProduct.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> writeProductDetails(
          {required int productId, required Map<String, Object?> changed}) =>
      session.asTheOperator<PlatformOwnProduct>(
        (String token) => apiClient.post('/own-products/$productId/details',
            bearerToken: token, body: changed),
        _row(PlatformOwnProduct.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> addProductPicture({
    required int productId,
    required String place,
    required PlatformPickedPicture picture,
  }) =>
      session.asTheOperator<PlatformOwnProduct>(
        (String token) => apiClient.postForm(
          '/own-products/$productId/pictures',
          bearerToken: token,
          fields: <String, String?>{'place': place},
          pictures: <String, PlatformPickedPicture?>{'picture': picture},
        ),
        _row(PlatformOwnProduct.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOwnProduct>> showOrHideProduct(
          {required int productId, required String state}) =>
      session.asTheOperator<PlatformOwnProduct>(
        (String token) => apiClient.post(
          '/own-products/$productId/visibility',
          bearerToken: token,
          body: <String, Object?>{'state': state},
        ),
        _row(PlatformOwnProduct.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOrderStep>> orderStep(
          {required int orderId}) =>
      session.asTheOperator<PlatformOrderStep>(
        (String token) =>
            apiClient.get('/orders/$orderId/step', bearerToken: token),
        _row(PlatformOrderStep.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOrderStep>> moveOrder({
    required int orderId,
    required String from,
    required String to,
  }) =>
      session.asTheOperator<PlatformOrderStep>(
        (String token) => apiClient.post(
          '/orders/$orderId/step',
          bearerToken: token,
          body: <String, Object?>{'from': from, 'to': to},
        ),
        _row(PlatformOrderStep.fromJson),
      );

  @override
  Future<PlatformAdminResult<bool>> openOrCloseSupportIssue(
          {required int issueId, required String status}) =>
      session.asTheOperator<bool>(
        (String token) => apiClient.post(
          '/support-issues/$issueId/status',
          bearerToken: token,
          body: <String, Object?>{'status': status},
        ),
        (PlatformAdminReply reply) => reply.data is Map ? true : null,
      );

  @override
  Future<PlatformAdminResult<PlatformOrderEnding>> orderEnding(
          {required int orderId, required PlatformOrderEnd end}) =>
      session.asTheOperator<PlatformOrderEnding>(
        (String token) =>
            apiClient.get('/orders/$orderId/${end.path}', bearerToken: token),
        _row(PlatformOrderEnding.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOrderEnding>> endOrder({
    required int orderId,
    required PlatformOrderEnd end,
    required String from,
  }) =>
      session.asTheOperator<PlatformOrderEnding>(
        (String token) => apiClient.post(
          '/orders/$orderId/${end.path}',
          bearerToken: token,
          body: <String, Object?>{'from': from},
        ),
        _row(PlatformOrderEnding.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOrderRider>> orderRider(
          {required int orderId}) =>
      session.asTheOperator<PlatformOrderRider>(
        (String token) =>
            apiClient.get('/orders/$orderId/rider', bearerToken: token),
        _row(PlatformOrderRider.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOrderRider>> appointRider({
    required int orderId,
    required int riderId,
    required int seen,
  }) =>
      session.asTheOperator<PlatformOrderRider>(
        (String token) => apiClient.post(
          '/orders/$orderId/rider',
          bearerToken: token,
          body: <String, Object?>{'rider_id': riderId, 'seen': seen},
        ),
        _row(PlatformOrderRider.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOfflinePayment>> offlinePayment(
          {required int orderId}) =>
      session.asTheOperator<PlatformOfflinePayment>(
        (String token) => apiClient.get('/orders/$orderId/offline-payment',
            bearerToken: token),
        _row(PlatformOfflinePayment.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOfflinePayment>> confirmOfflinePayment(
          {required int orderId, required String stamp}) =>
      session.asTheOperator<PlatformOfflinePayment>(
        (String token) => apiClient.post(
          '/orders/$orderId/offline-payment',
          bearerToken: token,
          body: <String, Object?>{'stamp': stamp},
        ),
        _row(PlatformOfflinePayment.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformConversation>> conversation(
          {required int issueId}) =>
      session.asTheOperator<PlatformConversation>(
        (String token) => apiClient.get('/support-issues/$issueId/answers',
            bearerToken: token),
        _row(PlatformConversation.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformConversation>> answerCustomer({
    required int issueId,
    required String text,
    required int seen,
  }) =>
      session.asTheOperator<PlatformConversation>(
        (String token) => apiClient.post(
          '/support-issues/$issueId/answers',
          bearerToken: token,
          body: <String, Object?>{'text': text, 'seen': seen},
        ),
        _row(PlatformConversation.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformBannerModel>>>
      banners({
    required String market,
    required int page,
    required int perPage,
  }) =>
          session.asTheOperator<PlatformManagedPage<PlatformBannerModel>>(
            (String token) => apiClient.get(
              '/banners',
              bearerToken: token,
              query: <String, String>{
                'market': market,
                'page': '$page',
                'per_page': '$perPage'
              },
            ),
            _page(PlatformBannerModel.fromJson),
          );

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> draftBanner({
    required String market,
    required Map<String, String?> fields,
    required Map<String, PlatformPickedPicture?> pictures,
  }) =>
      session.asTheOperator<PlatformBannerModel>(
        (String token) => apiClient.postForm(
          '/banners',
          bearerToken: token,
          query: <String, String>{'market': market},
          fields: fields,
          pictures: pictures,
        ),
        _row(PlatformBannerModel.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> writeBannerWords({
    required String market,
    required int bannerId,
    required String title,
    required String subTitle,
    required String buttonText,
  }) =>
      session.asTheOperator<PlatformBannerModel>(
        (String token) => apiClient.post(
          '/banners/$bannerId/words',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{
            'title': title,
            'sub_title': subTitle,
            'button_text': buttonText
          },
        ),
        _row(PlatformBannerModel.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> replaceBannerPictures({
    required String market,
    required int bannerId,
    PlatformPickedPicture? picture,
    PlatformPickedPicture? mobilePicture,
  }) =>
      session.asTheOperator<PlatformBannerModel>(
        (String token) => apiClient.postForm(
          '/banners/$bannerId/picture',
          bearerToken: token,
          query: <String, String>{'market': market},
          fields: const <String, String?>{},
          pictures: <String, PlatformPickedPicture?>{
            'picture': picture,
            'mobile_picture': mobilePicture,
          },
        ),
        _row(PlatformBannerModel.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformBannerModel>> showOrHideBanner({
    required String market,
    required int bannerId,
    required String state,
  }) =>
      session.asTheOperator<PlatformBannerModel>(
        (String token) => apiClient.post(
          '/banners/$bannerId/visibility',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: <String, Object?>{'state': state},
        ),
        _row(PlatformBannerModel.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformCouponDraft>>>
      couponDrafts({
    required String market,
    required int page,
    required int perPage,
  }) =>
          session.asTheOperator<PlatformManagedPage<PlatformCouponDraft>>(
            (String token) => apiClient.get(
              '/coupon-drafts',
              bearerToken: token,
              query: <String, String>{
                'market': market,
                'page': '$page',
                'per_page': '$perPage'
              },
            ),
            _page(PlatformCouponDraft.fromJson),
          );

  @override
  Future<PlatformAdminResult<PlatformCouponDraft>> draftCoupon({
    required String market,
    required Map<String, String?> fields,
  }) =>
      session.asTheOperator<PlatformCouponDraft>(
        (String token) => apiClient.post(
          '/coupon-drafts',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: fields,
        ),
        _row(PlatformCouponDraft.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformCampaignDraft>>>
      campaignDrafts({
    required String market,
    required int page,
    required int perPage,
  }) =>
          session.asTheOperator<PlatformManagedPage<PlatformCampaignDraft>>(
            (String token) => apiClient.get(
              '/campaign-drafts',
              bearerToken: token,
              query: <String, String>{
                'market': market,
                'page': '$page',
                'per_page': '$perPage'
              },
            ),
            _page(PlatformCampaignDraft.fromJson),
          );

  @override
  Future<PlatformAdminResult<PlatformCampaignDraft>> draftCampaign({
    required String market,
    required Map<String, String?> fields,
  }) =>
      session.asTheOperator<PlatformCampaignDraft>(
        (String token) => apiClient.post(
          '/campaign-drafts',
          bearerToken: token,
          query: <String, String>{'market': market},
          body: fields,
        ),
        _row(PlatformCampaignDraft.fromJson),
      );

  static T? Function(PlatformAdminReply reply) _row<T>(
          T Function(Map<String, dynamic> json) read) =>
      (PlatformAdminReply reply) =>
          reply.data is Map ? read(PlatformJson.map(reply.data)) : null;

  static PlatformManagedPage<T>? Function(PlatformAdminReply reply) _page<T>(
          T Function(Map<String, dynamic> json) read) =>
      (PlatformAdminReply reply) => reply.data is List
          ? PlatformManagedPage<T>.fromJson(reply.data, reply.meta, read)
          : null;
}
