import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/product_questions/domain/repositories/product_question_repository_interface.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

class ProductQuestionRepository implements ProductQuestionRepositoryInterface {
  const ProductQuestionRepository({required this.dioClient});

  final DioClient dioClient;

  @override
  Future<ApiResponse> getQuestions({required int page, String? status}) async {
    try {
      return ApiResponse.withSuccess(await dioClient.get(
          '${AppConstants.productQuestionsUri}?limit=10&offset=$page${status == null ? '' : '&status=$status'}'));
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> answer(int id, String words) async {
    try {
      return ApiResponse.withSuccess(await dioClient.post(
          '${AppConstants.productQuestionsUri}/$id',
          data: <String, dynamic>{'answer': words}));
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
