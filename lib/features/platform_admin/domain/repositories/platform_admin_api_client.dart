import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_config.dart';

/// What a successful call answered: `data`, and `meta` for a list.
class PlatformAdminReply {
  final Object? data;
  final Map<String, dynamic> meta;

  const PlatformAdminReply({required this.data, required this.meta});
}

/// What a successful call answered when it answered a FILE and not JSON: the
/// name the server gave it, and its text exactly as it arrived.
class PlatformAdminFileReply {
  /// From `Content-Disposition`, or null where the server named none. Never
  /// invented from what was asked for: a name the app makes up would say the
  /// window the app asked about and not the window the server exported.
  final String? name;

  final String text;

  const PlatformAdminFileReply({required this.name, required this.text});
}

/// The app's only way to the platform admin API.
///
/// A second principal reaches the same host as the seller, so this is a client of
/// its own and not a use of the seller's: its own Dio, with no interceptor, so
/// that nothing which logs, counts or signs a seller request touches it, and no
/// header it did not set itself. The bearer token is handed to every call and is
/// never kept here, so there is no standing credential to leak, and the seller's
/// token, storefront, language headers and version are not within its reach.
///
/// Nothing here prints. A request of this client carries a password or the keys
/// to every market, and a log line is a copy nobody can take back.
///
/// The one header it adds of its own is the contract level this build speaks. It
/// is the shell declaring itself, not a seller header: it says nothing about the
/// seller, the storefront, the language of the seller app or this binary's
/// version, and the server reads it to decide whether this build can be given
/// answers it understands.
class PlatformAdminApiClient {
  static const String apiPath = '/api/platform-admin/v1';

  /// What this build tells the server it can read (`PlatformAdminConfig.contractLevel`).
  /// Sent on every call, the sign-in included, because the server's refusal of a
  /// build too old to read its answers comes before any session exists.
  static const String contractHeader = 'X-Platform-Admin-Contract';

  /// Public so that a test can give it an adapter that answers from a script.
  final Dio dio;

  final String Function() _languageCode;

  PlatformAdminApiClient({required String baseUrl, required String Function() languageCode})
      : _languageCode = languageCode,
        dio = Dio(
          BaseOptions(
            baseUrl: '$baseUrl$apiPath',
            connectTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 60),
            // A redirect would carry the token to wherever it points.
            followRedirects: false,
            headers: <String, Object>{
              Headers.acceptHeader: Headers.jsonContentType,
              contractHeader: '${PlatformAdminConfig.contractLevel}',
            },
          ),
        );

  Future<PlatformAdminResult<PlatformAdminReply>> get(
    String path, {
    String? bearerToken,
    Map<String, String>? query,
  }) =>
      _send('GET', path, bearerToken: bearerToken, query: query);

  /// A write takes a query as well as a body, because the market a write is OF
  /// is a query parameter on this API and not a field of the thing written. The
  /// server's market selector reads `$request->query('market')` -- the query
  /// string and nothing else -- so a market sent in the body is not read at all,
  /// and the three write routes that need one (`/market-notes`,
  /// `/market-settings`, `/seller-task-approvals`) then see no market, which they
  /// refuse with `422 one_market_only`. Dropping the query to satisfy the
  /// analyzer would have turned every level-2 write into that refusal.
  Future<PlatformAdminResult<PlatformAdminReply>> post(
    String path, {
    String? bearerToken,
    Map<String, String>? query,
    Map<String, Object?>? body,
  }) =>
      _send('POST', path, bearerToken: bearerToken, query: query, body: body);

  /// A write that carries a picture: the same call as [post], with its fields and its pictures sent as a form. A field
  /// that is null is left out, because a form has no way to say null.
  Future<PlatformAdminResult<PlatformAdminReply>> postForm(
    String path, {
    String? bearerToken,
    Map<String, String>? query,
    required Map<String, String?> fields,
    required Map<String, PlatformPickedPicture?> pictures,
  }) =>
      _send(
        'POST',
        path,
        bearerToken: bearerToken,
        query: query,
        body: FormData()
          ..fields.addAll(<MapEntry<String, String>>[
            for (final MapEntry<String, String?> field in fields.entries)
              if (field.value case final String value) MapEntry<String, String>(field.key, value),
          ])
          ..files.addAll(<MapEntry<String, MultipartFile>>[
            for (final MapEntry<String, PlatformPickedPicture?> picture in pictures.entries)
              if (picture.value case final PlatformPickedPicture chosen)
                MapEntry<String, MultipartFile>(
                    picture.key, MultipartFile.fromBytes(chosen.bytes, filename: chosen.name)),
          ]),
      );

  Future<PlatformAdminResult<PlatformAdminReply>> delete(String path, {String? bearerToken}) =>
      _send('DELETE', path, bearerToken: bearerToken);

  /// The one call of this API that does not answer JSON: the orders export is a
  /// CSV, streamed and stored nowhere, so it is asked for and read as text.
  ///
  /// A REFUSAL of it is still JSON, and because the whole answer was asked for as
  /// text the refusal arrives as the TEXT of that JSON. It is decoded here before
  /// the failure is read from it, so that `step_up_required` is not lost to a
  /// response type -- the one refusal this route has that the app must act on
  /// rather than merely report.
  Future<PlatformAdminResult<PlatformAdminFileReply>> getFile(
    String path, {
    String? bearerToken,
    Map<String, String>? query,
  }) async {
    try {
      final Response<String> response = await dio.get<String>(
        path,
        queryParameters: query,
        options: Options(
          headers: <String, Object>{
            Headers.acceptHeader: 'text/csv, application/json',
            'Accept-Language': _languageCode(),
            if (bearerToken != null) 'Authorization': 'Bearer $bearerToken',
          },
          responseType: ResponseType.plain,
        ),
      );
      final String? text = response.data;
      if (text == null) {
        return const PlatformAdminResult<PlatformAdminFileReply>.failure(PlatformAdminFailure.malformed());
      }
      return PlatformAdminResult<PlatformAdminFileReply>.success(
        PlatformAdminFileReply(
          name: _fileName(response.headers.value('content-disposition')),
          text: text,
        ),
      );
    } on DioException catch (error) {
      return PlatformAdminResult<PlatformAdminFileReply>.failure(_failureOf(error, decodeTextBody: true));
    }
  }

  /// The name out of `attachment; filename=lavkoo-orders-sa-...csv`, quoted or
  /// not. Null for a header that carries none, and never a path: a name with a
  /// separator in it is the server's to answer and not a place to write.
  ///
  /// The quoted alternative takes an EMPTY name as well, so that `filename=""`
  /// reads as no name at all. Were it to take one character at least, an empty
  /// one would fall through to the unquoted alternative, which would read the
  /// pair of quote marks itself as the name.
  static String? _fileName(String? contentDisposition) {
    if (contentDisposition == null) return null;

    final RegExpMatch? match =
        RegExp(r'filename\*?=(?:"([^"]*)"|([^;]+))', caseSensitive: false).firstMatch(contentDisposition);
    final String? name = (match?.group(1) ?? match?.group(2))?.trim();
    if (name == null || name.isEmpty || name.contains('/') || name.contains(r'\')) return null;
    return name;
  }

  Future<PlatformAdminResult<PlatformAdminReply>> _send(
    String method,
    String path, {
    String? bearerToken,
    Map<String, String>? query,
    Object? body,
  }) async {
    try {
      final Response<Object?> response = await dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: <String, Object>{
            'Accept-Language': _languageCode(),
            if (bearerToken != null) 'Authorization': 'Bearer $bearerToken',
          },
        ),
      );
      return _reply(response.data);
    } on DioException catch (error) {
      return PlatformAdminResult<PlatformAdminReply>.failure(_failureOf(error));
    }
  }

  PlatformAdminResult<PlatformAdminReply> _reply(Object? body) {
    if (body is! Map || !body.containsKey('data')) {
      return const PlatformAdminResult<PlatformAdminReply>.failure(PlatformAdminFailure.malformed());
    }
    return PlatformAdminResult<PlatformAdminReply>.success(
      PlatformAdminReply(data: body['data'], meta: PlatformJson.map(body['meta'])),
    );
  }

  PlatformAdminFailure _failureOf(DioException error, {bool decodeTextBody = false}) {
    final Response<Object?>? response = error.response;

    if (response != null) {
      return PlatformAdminFailure.fromResponse(
        statusCode: response.statusCode ?? 0,
        body: decodeTextBody ? _decoded(response.data) : response.data,
        retryAfter: response.headers.value('retry-after'),
      );
    }

    // A body that could not be read arrives here too, and is not a lost connection.
    return error.error is FormatException
        ? const PlatformAdminFailure.malformed()
        : const PlatformAdminFailure.network();
  }

  /// The body of a call asked for as text, read as the JSON it is when it is
  /// JSON. A body that is not -- an HTML error page from in front of the API --
  /// is handed on as it came, and is read as a refusal with no code, which is
  /// what it is.
  static Object? _decoded(Object? body) {
    if (body is! String) return body;

    try {
      return jsonDecode(body);
    } on FormatException {
      return body;
    }
  }
}
