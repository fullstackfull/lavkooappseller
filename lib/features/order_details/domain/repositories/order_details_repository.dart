import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_setup_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/repositories/order_details_repository_interface.dart';
import 'package:syriacosmeticsmanger/helper/digital_file_address.dart';
import 'package:syriacosmeticsmanger/utill/only_https.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/upload.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';

class OrderDetailsRepository implements OrderDetailsRepositoryInterface{
  final DioClient? dioClient;
  OrderDetailsRepository({required this.dioClient});


  @override
  Future<ApiResponse> getOrderStatusList(String type) async {
    try {
      List<String> addressTypeList = [];
      if(type == 'inhouse_shipping'){
        addressTypeList = [
          'pending',
          'confirmed',
          'processing'
        ];
      }else{
        addressTypeList = [
          'pending',
          'confirmed',
          'processing',
          'out_for_delivery',
          'delivered',
          'returned',
          'failed',
          'canceled',
        ];
      }

      Response response = Response(requestOptions: RequestOptions(path: ''), data: addressTypeList, statusCode: 200);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getOrderDetails(String orderID) async {
    try {
      final response = await dioClient!.get('${AppConstants.orderDetails}$orderID');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getOrderBreakdown(String orderID) async {
    try {
      final response = await dioClient!.get('${AppConstants.orderDetails}$orderID/breakdown');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getShipmentHolds(String orderID) async {
    try {
      final response = await dioClient!.get('${AppConstants.orderDetails}$orderID/shipment-holds');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getParcels(String orderID) async {
    try {
      final response = await dioClient!.get('${AppConstants.orderDetails}$orderID/parcels');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> uploadAfterSellDigitalProduct(File? filePath, String token, String orderId) async {
    http.MultipartRequest request = http.MultipartRequest('POST', Uri.parse('${AppConstants.baseUrl}${AppConstants.digitalProductUploadAfterSell}'));
    request.headers.addAll(dioClient!.multipartHeaders(token: token));
    if (kDebugMode) {
      print('Here is ===>$filePath');
    }
    if(filePath != null) {
      Uint8List list = await filePath.readAsBytes();
      var part = http.MultipartFile('digital_file_after_sell', filePath.readAsBytes().asStream(), list.length, filename: basename(filePath.path));
      request.files.add(part);
    }

    Map<String, String> fields = {};
    fields.addAll(<String, String>{
      'order_id': orderId,
      '_method' :'put'
    });

    request.fields.addAll(fields);

    http.StreamedResponse response = await Upload.send(request);
    if (response.statusCode == Upload.unreachable) return ApiChecker.refusalOf(response.statusCode, '');
    var res = await http.Response.fromStream(response);

    try {
      return ApiResponse.withSuccess(Response(statusCode: response.statusCode,
          requestOptions: RequestOptions(path: ''),
          statusMessage: response.reasonPhrase, data: res.body));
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


  @override
  Future<HttpClientResponse> productDownload(String? url) async {
    HttpClient client = HttpClient();
    final Map<String, String> headers = downloadHeaders(url ?? '');
    final response = await client.getUrl(Uri.parse(onlyHttps(url!))).then((HttpClientRequest request) {
      // The authenticated route of a private digital file needs the credential every other request of this app carries; a
      // public storage address is given none, and neither is any other host (K-17).
      headers.forEach((String name, String value) => request.headers.set(name, value));
      return request.close();
    },
    );
    return response;
  }

  @override
  Map<String, String> downloadHeaders(String url) {
    return DigitalFileAddress.headersFor(
      url,
      baseUrl: dioClient?.baseUrl ?? AppConstants.baseUrl,
      token: dioClient?.token,
    );
  }

  @override
  Future<ApiResponse> setUpOrder(OrderSetupModel orderSetUpModel) async {
    try {
      Response response = await dioClient!.post(AppConstants.setUpOrder,
        data: orderSetUpModel.toJson(),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }


  @override
  Future getOrderInvoice(String orderID) async{
    try {
      final response = await dioClient!.get(
        '${AppConstants.generateInvoice}$orderID${AppConstants.generateInvoiceSuffix}',
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }


}