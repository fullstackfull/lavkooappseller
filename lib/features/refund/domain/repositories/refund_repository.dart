import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/repositories/refund_repository_interface.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

class RefundRepository implements RefundRepositoryInterface {
  final DioClient? dioClient;
  RefundRepository({required this.dioClient});

  @override
  Future<ApiResponse> getRefundReqDetails(int? orderDetailsId) async {
    try {
      final response = await dioClient!.get(
          '${AppConstants.refundItemDetails}?order_details_id=$orderDetailsId');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> refundStatus(
      int? refundId, String status, String note) async {
    try {
      Response response = await dioClient!.post(
        AppConstants.refundReqStatusUpdate,
        data: {
          'refund_status': status,
          'refund_request_id': refundId,
          'note': note
        },
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getRefundStatusList(String type) async {
    try {
      List<String> refundTypeList = [];
      refundTypeList = [
        'Select Refund Status',
        AppConstants.approved,
        AppConstants.rejected,
      ];
      Response response = Response(
          requestOptions: RequestOptions(path: ''),
          data: refundTypeList,
          statusCode: 200);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future add(value) {
    // TODO: implement add
    throw UnimplementedError();
  }

  @override
  Future delete(int id) {
    // TODO: implement delete
    throw UnimplementedError();
  }

  @override
  Future get(String id) {
    // TODO: implement get
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset = 1}) async {
    try {
      final response = await dioClient!.get(AppConstants.refundListUri);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future update(Map<String, dynamic> body, int id) {
    // TODO: implement update
    throw UnimplementedError();
  }

  @override
  Future<ApiResponse> getSingleRefundModel(int? refundId) async {
    try {
      final response =
          await dioClient!.get('${AppConstants.getSingleRefundModel}$refundId');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getRefundList(
      String? status, String? startDate, String? endDate) async {
    try {
      final response = await dioClient!.get(
          '${AppConstants.refundListUri}?date_type=$status&start_date=$startDate&end_date=$endDate');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> sendAnother(int? refundId) => _post(
      AppConstants.sendAnotherUri,
      <String, Object?>{'refund_request_id': refundId});

  @override
  Future<ApiResponse> answerSecondLook(int? refundId, String message) => _post(
      AppConstants.answerSecondLookUri,
      <String, Object?>{'refund_request_id': refundId, 'message': message});

  Future<ApiResponse> _post(String address, Map<String, Object?> data) async {
    try {
      return ApiResponse.withSuccess(
          await dioClient!.post(address, data: data));
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
