import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/repositories/platform_offers_repository_interface.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

class PlatformOffersRepository implements PlatformOffersRepositoryInterface {
  PlatformOffersRepository({required this.dioClient});

  final DioClient dioClient;

  @override
  Future<ApiResponse> getOffers() =>
      _ask(() => dioClient.get(AppConstants.platformOffersUri));

  @override
  Future<ApiResponse> answer(
          {required String offerKey, required bool isAgreed}) =>
      _ask(() => dioClient.post(AppConstants.platformOffersAnswerUri,
              data: <String, dynamic>{
                'offer': offerKey,
                'decision': isAgreed ? 'accepted' : 'refused',
              }));

  @override
  Future<ApiResponse> agreeBeforehand(
          {required double shopPercentUpTo,
          required double discountPercentUpTo,
          required String until}) =>
      _ask(() => dioClient.put(AppConstants.platformOffersStandingUri,
              data: <String, dynamic>{
                'shop_percent_up_to': shopPercentUpTo,
                'discount_percent_up_to': discountPercentUpTo,
                'until': until,
              }));

  @override
  Future<ApiResponse> endTheAgreement() =>
      _ask(() => dioClient.delete(AppConstants.platformOffersStandingUri));

  @override
  Future<ApiResponse> getHistory({required int offset, required int limit}) =>
      _ask(() => dioClient.get(AppConstants.platformOffersHistoryUri,
              queryParameters: <String, dynamic>{
                'offset': offset,
                'limit': limit
              }));

  Future<ApiResponse> _ask(Future<Response> Function() request) async {
    try {
      return ApiResponse.withSuccess(await request());
    } catch (error) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(error));
    }
  }
}
