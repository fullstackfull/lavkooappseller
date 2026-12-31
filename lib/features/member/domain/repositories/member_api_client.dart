import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';

/// The app's only way to the addresses of a member, apart from the client of the sellers: it holds no token, and nothing that
/// logs, counts or signs a request of a shop touches it.
class MemberApiClient {
  MemberApiClient(
      {required String baseUrl, required String Function() languageCode})
      : _languageCode = languageCode,
        dio = Dio(BaseOptions(
          baseUrl: '$baseUrl$apiPath',
          connectTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          // A redirect would carry the token to wherever it points.
          followRedirects: false,
          headers: <String, Object>{
            Headers.acceptHeader: Headers.jsonContentType
          },
        ));

  static const String apiPath = '/api/v3/member/';

  /// The one refusal that leaves the member signed in: this part of the page is not theirs to change.
  static const String partNotTheirs = 'member-part-not-yours';

  /// Public so that a test can give it an adapter that answers from a script.
  final Dio dio;

  final String Function() _languageCode;

  Future<MemberAnswer> send(String method, String path,
      {required String token,
      Map<String, Object?>? query,
      Object? body}) async {
    try {
      final String language = _languageCode();
      final Response<Object?> answer = await dio.request<Object?>(path,
          data: body,
          queryParameters: query,
          options: Options(method: method, headers: <String, Object>{
            'Authorization': 'Bearer $token',
            'lang': language,
            'X-localization': language,
            'Accept-Language': language,
          }));

      return answer.data is Map
          ? MemberAnswer.taken(mapOf(answer.data))
          : const MemberAnswer.refused('something_went_wrong');
    } on DioException catch (error) {
      return _refusal(error);
    }
  }

  static MemberAnswer _refusal(DioException error) {
    final Response<Object?>? answer = error.response;
    if (answer == null) {
      return MemberAnswer.refused('${ApiErrorHandler.getMessage(error)}');
    }

    final Map<String, dynamic> body = mapOf(answer.data);
    final Object? errors = body['errors'];
    final Map<String, dynamic> first =
        errors is List && errors.isNotEmpty ? mapOf(errors.first) : body;
    final int status = answer.statusCode ?? 0;

    return MemberAnswer.refused(
      switch (status) {
        429 => 'too_many_requests',
        >= 500 && != 503 => 'server_error',
        _ => wordsOf(first['message']) ?? _wordsFor(status),
      },
      faults: <String, String>{
        if (errors is Map)
          for (final MapEntry<String, dynamic> field in mapOf(errors).entries)
            field.key: '${listOf(field.value).firstOrNull ?? field.value}',
      },
      isOver:
          status == 401 || (status == 403 && first['code'] != partNotTheirs),
    );
  }

  static String _wordsFor(int status) => switch (status) {
        401 || 403 => 'member_sign_in_is_over',
        503 => 'service_unavailable',
        _ => 'something_went_wrong',
      };
}
