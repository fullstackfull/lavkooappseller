import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/domain/repositories/shared_card_repository_interface.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

class SharedCardRepository implements SharedCardRepositoryInterface {
  const SharedCardRepository({required this.dioClient});

  final DioClient dioClient;

  static const String _uri = AppConstants.sharedCardsUri;

  @override
  Future<ApiResponse> getOffers(int page) =>
      _asked(() => dioClient.get('$_uri?limit=10&offset=$page'));

  @override
  Future<ApiResponse> getRequests(int page) =>
      _asked(() => dioClient.get('$_uri/requests?limit=10&offset=$page'));

  @override
  Future<ApiResponse> find(String words, {int? forProduct}) => _asked(
      () => dioClient.get('$_uri/find', queryParameters: <String, dynamic>{
            'words': words,
            if (forProduct != null) 'product_id': forProduct,
          }));

  @override
  Future<ApiResponse> ask(int productId, int withProductId) =>
      _asked(() => dioClient.post('$_uri/ask', data: <String, dynamic>{
            'product_id': productId,
            'with_product_id': withProductId
          }));

  @override
  Future<ApiResponse> withdraw(int requestId) =>
      _asked(() => dioClient.post('$_uri/requests/$requestId/withdraw'));

  @override
  Future<ApiResponse> leave(int offerId) =>
      _asked(() => dioClient.post('$_uri/offers/$offerId/leave'));

  Future<ApiResponse> _asked(Future<Response<dynamic>> Function() ask) async {
    try {
      return ApiResponse.withSuccess(await ask());
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
