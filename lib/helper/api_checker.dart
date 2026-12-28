import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/upload.dart';

class ApiChecker {
  static void checkApi(ApiResponse apiResponse, {bool firebaseResponse = false, String? otherwise}) {
    // The navigator may not be mounted yet (errors during startup) or may be
    // gone already (errors resolving after teardown). Either way there is no
    // context to show anything with, so bail out instead of crashing on `!`.
    final BuildContext? context = Get.context;
    if (context == null) {
      debugPrint('ApiChecker: no navigator context, dropping error "${apiResponse.error}"');
      return;
    }

    if (apiResponse.error.toString() == 'unauthorized') {
      final AuthController authController = Provider.of<AuthController>(context, listen: false);

      // One sign-out, not one per rejected request. A dashboard load fires
      // about twenty authenticated calls at once, so an expired token arrived
      // here twenty times and started twenty concurrent session wipes — each
      // one able to land on a session the seller had already signed back into.
      // The latch guarded only the navigation; now it guards the wipe as well.
      if (authController.isUnAuthorize == false) {
        authController.setUnAuthorize(true, update: true);
        authController.clearSharedData();

        try {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const AuthScreen()),
            (route) => false,
          );
        } catch (ex) {
          debugPrint("===RouteException==>>$ex");
        }
      }
      return;
    }

    showCustomSnackBarWidget(wordsOf(apiResponse, context, firebaseResponse: firebaseResponse, otherwise: otherwise), context, sanckBarType: SnackBarType.error);
  }

  /// Tells why an upload made outside the client was refused.
  static void checkUpload(int statusCode, String body) => checkApi(refusalOf(statusCode, body));

  /// The refusal of an upload, read as the refusals of every other request are.
  static ApiResponse refusalOf(int statusCode, String body) {
    if (statusCode == Upload.unreachable) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(DioException.connectionError(requestOptions: RequestOptions(), reason: '')));
    }

    Object? data = body;
    try {
      data = jsonDecode(body);
    } on FormatException {
      // A page of a proxy, or nothing: ApiErrorHandler has words for both.
    }

    final RequestOptions request = RequestOptions();

    return ApiResponse.withError(ApiErrorHandler.getMessage(DioException.badResponse(
      statusCode: statusCode,
      requestOptions: request,
      response: Response<Object?>(requestOptions: request, statusCode: statusCode, data: data),
    )));
  }

  /// Why something was refused, for a sheet that tells it itself. A session that has ended signs out here as everywhere else.
  static String reasonOf(ApiResponse answer) {
    if (answer.error.toString() == 'unauthorized') checkApi(answer);
    final BuildContext? context = Get.context;
    return context == null ? '' : wordsOf(answer, context) ?? '';
  }

  /// Why what was sent was not taken, or nothing when it was. A field the server could not do with is answered with 200 and its complaint.
  static String? refusalIn(ApiResponse answer) {
    final int code = answer.response?.statusCode ?? 0;
    if (code < 200 || code >= 300) return reasonOf(answer);
    final Object? said = answer.response!.data;
    final Object? faults = said is Map ? said['errors'] : null;
    if (faults is! List || faults.isEmpty) return null;
    final Object? first = faults.first;

    return first is Map ? '${first['message']}' : '$first';
  }

  /// What went wrong, in the reader's language: for a message that passes and for a page that says it in the place of its content.
  /// [otherwise] is the word for an answer that gives no reason.
  static String? wordsOf(ApiResponse apiResponse, BuildContext context, {bool firebaseResponse = false, String? otherwise}) {
    String? errorMessage;
    if (apiResponse.error is String) {
      errorMessage = apiResponse.error.toString();
    } else {
      try {
        errorMessage = apiResponse.error.errors[0].message;
      } catch (_) {
        errorMessage = null;
      }
    }

    if (firebaseResponse) {
      errorMessage = errorMessage?.replaceAll('_', ' ');
    }

    // An empty message used to mean "show nothing", which silently swallowed
    // every connectivity failure. Fall back to a generic translated message so
    // a failed request is never invisible.
    if (errorMessage == null || errorMessage.trim().isEmpty) {
      errorMessage = otherwise ?? 'something_went_wrong';
    }

    // Known keys resolve to the active language; anything else (a message the
    // server produced) passes through getTranslated unchanged.
    return getTranslated(errorMessage, context);
  }
}
