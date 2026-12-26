import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';

abstract class PlatformOffersServiceInterface {
  Future<ApiResponse> getOffers();

  Future<ApiResponse> answer(
      {required String offerKey, required bool isAgreed});

  Future<ApiResponse> agreeBeforehand(
      {required double shopPercentUpTo,
      required double discountPercentUpTo,
      required DateTime until});

  Future<ApiResponse> endTheAgreement();

  Future<ApiResponse> getHistory({required int offset, required int limit});
}
