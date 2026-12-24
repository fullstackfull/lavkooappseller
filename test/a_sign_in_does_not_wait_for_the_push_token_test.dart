import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';

/// Google's push service is asked for this phone's token when a seller signs in. A phone without that service is answered after ten seconds or
/// never, and the seller, already signed in, was kept on the sign-in page all that time.
void main() {
  testWidgets('a seller whose phone never gets a push token is signed in',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final _AnsweringAuthService service = _AnsweringAuthService();
    final AuthController auth = AuthController(authServiceInterface: service);
    await tester.pumpWidget(MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<AuthController>.value(value: auth),
        ChangeNotifierProvider<LocalizationController>(
            create: (_) =>
                LocalizationController(sharedPreferences: preferences)),
      ],
      child: MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()),
    ));

    ApiResponse? answer;
    unawaited(auth
        .login(navigatorKey.currentContext!,
            emailAddress: 'seller@example.test', password: 'typed')
        .then((ApiResponse response) => answer = response));
    await tester.pump(const Duration(seconds: 1));

    expect(answer?.response?.statusCode, 200);
    expect(service.phoneWasNamed, isTrue,
        reason: 'the notices still go to this phone');
  });
}

class _AnsweringAuthService implements AuthServiceInterface {
  bool phoneWasNamed = false;

  @override
  Future<dynamic> login({String? emailAddress, String? password}) async =>
      ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(path: '/api/v3/seller/auth/login'),
        statusCode: 200,
      ));

  @override
  Future<dynamic> updateToken() {
    phoneWasNamed = true;
    return Completer<dynamic>().future;
  }

  @override
  bool isLoggedIn() => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
