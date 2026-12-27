import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/error_response.dart';

/// Every refusal shape the seller v3 API actually answers, through the one handler that reads them (K-V1).
///
/// The API does not have one refusal shape. Reading the open pull requests against the app turned up five, three of
/// which a release of the server adds or moves:
///
///  - `{"errors":[{"code":..,"message":..}]}`, which is the shape the app's `ErrorResponse` was written for;
///  - `{"message":".."}`, which most of the hand-written guards answer;
///  - `{"success":0,"message":".."}`, which `assign_delivery_man` answers as a 404 that did not exist before (#20,
///    and again in the staged line #78/#81/#86) -- a 404 the app had no guarded path for at all;
///  - `{"code":403,"message":".."}`, with the code at the TOP level and as a NUMBER, which the barcode-sheet route
///    of #78 answers;
///  - and a BARE JSON STRING: `close-withdraw-request` refuses with `"Withdraw request is invalid"` and succeeds
///    with another sentence (#32 moves both inside a transaction and keeps the shapes).
///
/// A body that is not an object used to be indexed anyway, which is a `NoSuchMethodError` -- not a
/// `FormatException`, so the handler's own catch did not hold it, and it was raised from inside the calling
/// repository's catch block and escaped the repository: the seller tapped, the server refused, and the app threw
/// with nothing shown and the button left spinning. That was fixed for 403 and left in place for 401, 404 and the
/// default branch. These tests are the fix for the rest of them, and they are written as a MATRIX of status against
/// body shape rather than as one case per bug, so the next shape the server grows is already covered or is already
/// failing here.
void main() {
  group(
      'a refusal whose body is not a JSON object never throws out of the handler',
      () {
    for (final int status in <int>[400, 401, 403, 404, 405, 422, 500, 503]) {
      test(
          '$status with a bare JSON string is answered as its own kind of status answers one',
          () {
        // A REFUSAL's sentence is written for the person who asked and is shown: "Withdraw request is invalid" is
        // the whole of what the server says. A 405, a 500 and a 503 carry the SERVER's own sentence, which is a
        // fault and not an answer, so those keep showing their generic message -- deliberately, and not because
        // the body was unreadable. Both halves are here so that moving one is a decision somebody makes.
        expect(
          ApiErrorHandler.getMessage(
              _refusal(status, 'Withdraw request is invalid')),
          _showsItsOwnSentence(status)
              ? 'Withdraw request is invalid'
              : _genericFor(status),
        );
      });

      test('$status with an HTML page is a generic failure and never the page',
          () {
        final dynamic message = ApiErrorHandler.getMessage(
            _refusal(status, '<html><body>Bad Gateway</body></html>'));

        expect(message, isA<String>());
        expect(message as String, isNot(contains('<')));
        expect(message, _genericFor(status));
      });

      test('$status with no body at all is a generic failure', () {
        expect(ApiErrorHandler.getMessage(_refusal(status, null)),
            _genericFor(status));
      });

      test('$status with a list body is a generic failure', () {
        expect(ApiErrorHandler.getMessage(_refusal(status, <dynamic>['nope'])),
            _genericFor(status));
      });
    }
  });

  group('the shapes the seller v3 API answers are each read', () {
    test('the errors list is read by its first message, as it always was', () {
      expect(
        ApiErrorHandler.getMessage(_refusal(404, <String, dynamic>{
          'errors': <dynamic>[
            <String, dynamic>{'code': 'file', 'message': 'file_not_found'},
          ],
        })),
        'file_not_found',
      );
    });

    test(
        'an errors list that is present but empty is no message rather than a range error',
        () {
      expect(
          ApiErrorHandler.getMessage(
              _refusal(404, <String, dynamic>{'errors': <dynamic>[]})),
          isNull);
    });

    test(
        'the 404 that assign_delivery_man grew is read by its message and not by its success flag',
        () {
      expect(
        ApiErrorHandler.getMessage(_refusal(404,
            <String, dynamic>{'success': 0, 'message': 'order_not_found'})),
        'order_not_found',
      );
    });

    for (final int status in <int>[403, 405, 500]) {
      test(
          '$status whose message is a list of what was wrong gives the first of it',
          () {
        expect(
          ApiErrorHandler.getMessage(_refusal(status, <String, Object>{
            'message': <Object>[
              <String, String>{
                'code': 'code',
                'message': 'قيمة الكود مستخدمة من قبل.'
              },
            ],
          })),
          'قيمة الكود مستخدمة من قبل.',
        );
      });
    }

    test('a top-level numeric code does not become the message', () {
      expect(
        ApiErrorHandler.getMessage(
          _refusal(403, <String, dynamic>{
            'code': 403,
            'message': 'You can not generate more than 270 barcode'
          }),
        ),
        'You can not generate more than 270 barcode',
      );
    });

    test(
        '403 still reads its own key first, so no answer that used to work reads differently',
        () {
      expect(
        ApiErrorHandler.getMessage(_refusal(403,
            <String, dynamic>{'key': 'access_denied', 'message': 'ignored'})),
        'access_denied',
      );
    });

    test('401 still reads loginStatus first and falls back to unauthorized',
        () {
      expect(
        ApiErrorHandler.getMessage(
            _refusal(401, <String, dynamic>{'loginStatus': 'session_expired'})),
        'session_expired',
      );
      expect(ApiErrorHandler.getMessage(_refusal(401, <String, dynamic>{})),
          'unauthorized');
    });

    test(
        'a validation answer still arrives as the whole ErrorResponse, which the field screens read by code',
        () {
      final dynamic message =
          ApiErrorHandler.getMessage(_refusal(422, <String, dynamic>{
        'errors': <dynamic>[
          <String, dynamic>{
            'code': 'l_name',
            'message': 'The last name field is required.'
          },
          <String, dynamic>{
            'code': 'password',
            'message': 'The password field is required.'
          },
        ],
      }));

      expect(message, isA<ErrorResponse>());
      expect(
          (message as ErrorResponse).errors!.map((Errors error) => error.code),
          <String>['l_name', 'password']);
    });
  });
}

/// Whether a sentence in this status's body was written for the seller, or is the server reporting its own fault.
bool _showsItsOwnSentence(int status) => status < 405 || status == 422;

/// The generic message each status falls back to when its body carries no sentence of its own.
String _genericFor(int status) => switch (status) {
      401 => 'unauthorized',
      500 => 'server_error',
      503 => 'service_unavailable',
      _ => 'something_went_wrong',
    };

DioException _refusal(int status, Object? body) {
  final RequestOptions options =
      RequestOptions(path: '/api/v3/seller/seller-center/withdraw/close');

  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response<dynamic>(
        requestOptions: options, statusCode: status, data: body),
  );
}
