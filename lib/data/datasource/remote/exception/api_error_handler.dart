import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/helper/refused_for_good.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/error_response.dart';

class ApiErrorHandler {
  /// DioExceptionType.unknown wraps whatever the transport threw. A SocketException
  /// underneath means the device could not reach the server at all, which deserves
  /// the "no internet" message rather than a generic failure.
  static bool _isOfflineError(DioException error) {
    final Object? cause = error.error;
    if (cause is SocketException) return true;
    return cause.toString().contains('SocketException');
  }

  /// Safely reads a 'message' string out of a response body whose shape is not
  /// guaranteed (Laravel returns JSON maps, proxies and 500s often return HTML).
  static String? _messageFromBody(DioException error) {
    final dynamic data = error.response?.data;
    final dynamic message = data is Map ? _sentenceOf(data['message']) : null;
    if (message != null && message.toString().isNotEmpty) {
      return message.toString();
    }
    return null;
  }

  /// The sentence an answer that is NOT a JSON object carries, or null when it
  /// carries none.
  ///
  /// Several seller v3 endpoints answer `response()->json('some sentence')`,
  /// which is a bare JSON string and not an object -- a refused close of a
  /// withdraw request is one ("Withdraw request is invalid", 403), and its own
  /// success answer is another. A page is deliberately not a sentence: an HTML
  /// error page from a proxy is not something to show a seller.
  static String? _textOfANonObjectBody(dynamic body) {
    if (body is! String) {
      return null;
    }

    final String text = body.trim();

    return text.isEmpty || text.startsWith('<') ? null : text;
  }

  /// The sentence a refusal carries, whatever shape its body has.
  ///
  /// A refusal is not always a JSON object, and reading one as though it were is
  /// a `NoSuchMethodError` from inside the calling repository's own catch block,
  /// so it escapes the repository: the seller taps, the server refuses, and the
  /// app throws with nothing shown and the button left spinning (K-V1). That was
  /// fixed for 403 and left in place for 401, 404 and the default branch, each
  /// of which still indexed the body directly -- and the seller v3 answers add
  /// 404s (`assign_delivery_man` answers `{"success":0,"message":...}`, the
  /// digital-file routes answer `{"errors":[...]}`) as well as bare JSON
  /// strings, so every branch now reads a body of unknown shape through here.
  ///
  /// An object is read exactly as it always was -- its own first key, then
  /// `errors`, then `message` -- so no answer that used to work reads
  /// differently now. A list of errors that is present but empty is no message
  /// rather than a range error.
  static dynamic _messageOfRefusal(dynamic body,
      {String? firstKey, required String whenNotAnObject}) {
    if (body is! Map) {
      return _textOfANonObjectBody(body) ?? whenNotAnObject;
    }

    if (firstKey != null && body.containsKey(firstKey)) {
      return body[firstKey];
    }

    if (body['errors'] != null) {
      final List<Errors>? errors = ErrorResponse.fromJson(body).errors;
      return errors == null || errors.isEmpty ? null : errors[0].message;
    }

    return _sentenceOf(body['message']);
  }

  /// `message` is a sentence, or the list of what was wrong when the server
  /// validated by hand (`{"message":[{"code":"code","message":"..."}]}`).
  static dynamic _sentenceOf(dynamic message) {
    if (message is! List) {
      return message;
    }

    final dynamic first = message.isEmpty ? null : message.first;

    return first is Map ? first['message'] : first;
  }

  static dynamic getMessage(dynamic error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        if (error is DioException) {
          switch (error.type) {
            case DioExceptionType.cancel:
              errorDescription = 'request_cancelled';
              break;
            case DioExceptionType.connectionTimeout:
              errorDescription = 'connection_timeout';
              break;
            case DioExceptionType.sendTimeout:
              errorDescription = 'connection_timeout';
              break;
            case DioExceptionType.receiveTimeout:
              errorDescription = 'connection_timeout';
              break;
            case DioExceptionType.badResponse:
              switch (error.response!.statusCode) {
                case 403:
                  if (kDebugMode) {
                    print("===403===>>${error.response!.data}");
                  }
                  // A refusal is not always a JSON object. `close-withdraw-request`
                  // answers a bare JSON string, and `containsKey` on a String is a
                  // NoSuchMethodError -- which the `on FormatException` below does
                  // not hold, and which is raised from inside the calling
                  // repository's own catch block, so it escaped the repository: the
                  // seller tapped "close request", the server refused, and the app
                  // threw with nothing shown and the button left spinning (K-V1).
                  //
                  // An object is read exactly as it always was, key before errors
                  // before message, so no answer that used to work reads
                  // differently now.
                  errorDescription =
                      RefusedForGood.wordsIn(error.response!.data) ??
                          _messageOfRefusal(
                            error.response!.data,
                            firstKey: 'key',
                            whenNotAnObject: 'something_went_wrong',
                          );
                  break;
                case 401:
                  if (kDebugMode) {
                    print("==401==>>401");
                  }

                  errorDescription = _messageOfRefusal(
                    error.response!.data,
                    firstKey: 'loginStatus',
                    whenNotAnObject: 'unauthorized',
                  );

                  errorDescription ??= 'unauthorized';

                  if (kDebugMode) {
                    print("===ErrorDescription====>>$errorDescription");
                  }

                  break;
                case 405:
                  if (kDebugMode) {
                    print("==Responce=405=>>${error.response!.data}");
                  }
                  errorDescription =
                      _messageFromBody(error) ?? 'something_went_wrong';
                  break;
                case 404:
                  errorDescription = _messageOfRefusal(
                    error.response!.data,
                    whenNotAnObject: 'something_went_wrong',
                  );
                  break;
                case 500:
                  if (kDebugMode) {
                    print("==Responce=500=>>${error.response!.data}");
                  }
                  errorDescription = _messageFromBody(error) ?? 'server_error';
                  break;
                case 503:
                  errorDescription =
                      _messageFromBody(error) ?? 'service_unavailable';
                  break;
                case 429:
                  errorDescription = 'too_many_requests';
                  break;
                default:
                  // The one branch that hands the whole ErrorResponse over rather
                  // than a sentence, because a validation answer carries a message
                  // per field and the screens read them by code. Guarded all the
                  // same: a body that is not an object has no fields to read.
                  if (error.response!.data is Map) {
                    ErrorResponse errorResponse =
                        ErrorResponse.fromJson(error.response!.data);
                    errorDescription = errorResponse.errors != null &&
                            errorResponse.errors!.isNotEmpty
                        ? errorResponse
                        : _messageFromBody(error) ?? 'something_went_wrong';
                  } else {
                    errorDescription =
                        _textOfANonObjectBody(error.response!.data) ??
                            'something_went_wrong';
                  }
              }
              break;
            case DioExceptionType.badCertificate:
              errorDescription = 'secure_connection_failed';
              break;
            case DioExceptionType.connectionError:
              errorDescription = 'no_internet_connection';
              break;
            case DioExceptionType.unknown:
              errorDescription = _isOfflineError(error)
                  ? 'no_internet_connection'
                  : 'something_went_wrong';
              break;
          }
        } else {
          errorDescription = 'something_went_wrong';
        }
      } on FormatException {
        errorDescription = 'something_went_wrong';
      }
    } else {
      errorDescription = 'something_went_wrong';
    }
    return errorDescription;
  }
}
