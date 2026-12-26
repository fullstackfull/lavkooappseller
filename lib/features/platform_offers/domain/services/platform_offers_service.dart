import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/repositories/platform_offers_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/services/platform_offers_service_interface.dart';

class PlatformOffersService implements PlatformOffersServiceInterface {
  PlatformOffersService({required this.repository});

  final PlatformOffersRepositoryInterface repository;

  @override
  Future<ApiResponse> getOffers() => repository.getOffers();

  @override
  Future<ApiResponse> answer(
          {required String offerKey, required bool isAgreed}) =>
      repository.answer(offerKey: offerKey, isAgreed: isAgreed);

  /// The day goes to the server in Latin digits whatever language the app is read in.
  @override
  Future<ApiResponse> agreeBeforehand(
          {required double shopPercentUpTo,
          required double discountPercentUpTo,
          required DateTime until}) =>
      repository.agreeBeforehand(
          shopPercentUpTo: shopPercentUpTo,
          discountPercentUpTo: discountPercentUpTo,
          until: DateFormat('yyyy-MM-dd', 'en').format(until));

  @override
  Future<ApiResponse> endTheAgreement() => repository.endTheAgreement();

  @override
  Future<ApiResponse> getHistory({required int offset, required int limit}) =>
      repository.getHistory(offset: offset, limit: limit);
}
