import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart' show RequestOptions, Response;
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_body.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/repositories/delivery_man_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/services/delivery_service.dart';

import 'support/a_page_with_words.dart';

class _Riders implements DeliveryManRepositoryInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => invocation.memberName == #addNewDeliveryMan
      ? Future<ApiResponse>.value(ApiResponse.withSuccess(
          Response<String>(requestOptions: RequestOptions(), statusCode: 403, data: '{"errors":[{"code":"phone","message":"رقم الهاتف مستخدم من قبل"}]}')))
      : throw UnimplementedError();
}

class _Auth implements AuthServiceInterface {
  @override
  String getUserToken() => 't';

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets('a rider the server refuses keeps the form, stops the wheel and says why', (WidgetTester tester) async {
    final DeliveryManController riders = DeliveryManController(deliveryServiceInterface: DeliveryService(deliveryManRepoInterface: _Riders()));
    late BuildContext page;
    await openWithWords(tester, Scaffold(body: Builder(builder: (BuildContext context) => SizedBox(key: ValueKey<BuildContext>(page = context)))), providers: <SingleChildWidget>[
      ChangeNotifierProvider<AuthController>(create: (_) => AuthController(authServiceInterface: _Auth())),
    ]);

    final ResponseModel answer = await riders.addNewDeliveryMan(page, DeliveryManBody());
    await tester.pump(const Duration(milliseconds: 500));

    expect(answer.isSuccess, isFalse);
    expect(riders.isLoading, isFalse);
    expect(find.text('رقم الهاتف مستخدم من قبل'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });
}
