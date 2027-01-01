import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/domain/repositories/order_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

class OrderRepository implements OrderRepositoryInterface{
  final DioClient? dioClient;
  OrderRepository({required this.dioClient});

  @override
  Future<ApiResponse> getOrderList(int offset, String status, OrderListFilterModel ? filter) async {
    try {
      final queryParameters = {
        'limit': 10,
        'offset': offset,
        'status': status,
        ...?filter?.toQueryParams(),
      };

      if (status == 'all' && filter?.orderStatus != null && filter!.orderStatus.isNotEmpty) {
        queryParameters.remove('order_status');
        queryParameters.remove('status');
        queryParameters.addAll({'order_current_status': jsonEncode(filter.orderStatus)});
      } else if(status == 'all') {
        queryParameters.remove('order_status');
        queryParameters.remove('order_current_status');
      } else {
        queryParameters.addAll({'order_current_status': jsonEncode([status])});
      }

      debugPrint('----->>$queryParameters<<-----');

      final response = await dioClient!.post(
        AppConstants.orderListUri,
        data: queryParameters,
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }


  @override
  Future<ApiResponse> orderAddressEdit({String? orderID, String? addressType, String? contactPersonName, String? phone, String? city, String? zip,
    String? address, String? email, String? latitude, String? longitude, Map<String, Object>? place,
  }) async {
    try {
      final response = await dioClient!.post(AppConstants.orderAddressEdit, data: {
        "order_id": orderID,
        "contact_person_name": contactPersonName,
        "phone": phone,
        "city" : city,
        "zip" : zip,
        "email" : email,
        "address" : address,
        "latitude": latitude,
        "longitude": longitude,
        "address_type" : addressType,
        ...?place,
      });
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
  Future getList({int? offset = 1}) {
    // TODO: implement getList
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int id) {
    // TODO: implement update
    throw UnimplementedError();
  }


}
