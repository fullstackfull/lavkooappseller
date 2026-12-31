import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/repositories/wholesale_repository_interface.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

class WholesaleRepository implements WholesaleRepositoryInterface {
  const WholesaleRepository({required this.dioClient});

  static const String _uri = AppConstants.wholesaleUri;

  final DioClient dioClient;

  @override
  Future<ApiResponse> getGroups() => _asked(() => dioClient.get(_uri));

  @override
  Future<ApiResponse> getProducts(int group, {required int page}) =>
      _asked(() => dioClient.get('$_uri/$group?page=$page'));

  @override
  Future<ApiResponse> findGoods(String words) => _asked(() =>
      dioClient.get('$_uri/goods?search=${Uri.encodeQueryComponent(words)}'));

  @override
  Future<ApiResponse> write(int group,
          {required int product,
          required String variant,
          required int from,
          required double price}) =>
      _asked(
          () => dioClient.post('$_uri/$group/prices', data: <String, dynamic>{
                'product_id': product,
                'variant': variant,
                'from_quantity': from,
                'price': price,
              }));

  @override
  Future<ApiResponse> takeAway(int group, int price) =>
      _asked(() => dioClient.delete('$_uri/$group/prices/$price'));

  Future<ApiResponse> _asked(Future<dynamic> Function() ask) async {
    try {
      return ApiResponse.withSuccess(await ask());
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
