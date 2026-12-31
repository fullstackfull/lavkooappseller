import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_body.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/repositories/profile_repository_interface.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:syriacosmeticsmanger/data/datasource/remote/upload.dart';

class ProfileRepository implements ProfileRepositoryInterface{
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  ProfileRepository({required this.dioClient, required this.sharedPreferences});

  @override
  Future<ApiResponse> getSellerInfo() async {
    try {
      final response = await dioClient!.get(AppConstants.sellerUri);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> agree(String version) async {
    try {
      return ApiResponse.withSuccess(await dioClient!.post(AppConstants.agreementUri, data: <String, String>{'version': version}));
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<http.StreamedResponse> updateProfile(ProfileInfoModel userInfoModel, ProfileBody seller,  File? file, String token, String password, {String presentPassword = ''}) async {
    http.MultipartRequest request = http.MultipartRequest('POST', Uri.parse('${AppConstants.baseUrl}${AppConstants.sellerAndBankUpdate}'));
    request.headers.addAll(dioClient!.multipartHeaders(token: token));
    Map<String, String> fields = {};
    if(file != null) {
      request.files.add(http.MultipartFile('image', file.readAsBytes().asStream(), file.lengthSync(), filename: file.path.split('/').last));
    }
    fields.addAll(<String, String>{
      '_method': 'put', 'f_name': userInfoModel.fName!, 'l_name': userInfoModel.lName!, 'phone': userInfoModel.phone!,
    });
    // The server sets the account the shop is paid to by what this form names: left out, it would be deleted by a new name.
    final Map<String, String?> account = <String, String?>{
      'bank_name': seller.bankName, 'branch': seller.branch, 'holder_name': seller.holderName, 'account_no': seller.accountNo,
    };
    for (final MapEntry<String, String?> known in account.entries) {
      if (known.value != null) fields[known.key] = known.value!;
    }
    if(password.isNotEmpty) {
      fields.addAll({'password': password});
    }
    if (presentPassword.isNotEmpty) fields['current_password'] = presentPassword;
    request.fields.addAll(fields);
    http.StreamedResponse response = await Upload.send(request);
    return response;
  }


  @override
  Future<ApiResponse> deleteUserAccount() async {
    try {
      // DELETE, not GET: deleting an account is not a read, and a GET can be
      // replayed by a retry layer or a proxy in a way this must never be.
      final response = await dioClient!.delete(AppConstants.deleteAccount);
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