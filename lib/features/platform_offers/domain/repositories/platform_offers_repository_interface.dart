import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';

abstract class PlatformOffersRepositoryInterface {
  Future<ApiResponse> getOffers();

  Future<ApiResponse> answer(
      {required String offerKey, required bool isAgreed});

  /// [until] is the last day, as `2026-12-31`.
  Future<ApiResponse> agreeBeforehand(
      {required double shopPercentUpTo,
      required double discountPercentUpTo,
      required String until});

  Future<ApiResponse> endTheAgreement();

  Future<ApiResponse> getHistory({required int offset, required int limit});
}
