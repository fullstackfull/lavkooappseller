import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/action_center/controllers/action_center_controller.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/services/action_center_service_interface.dart';
import 'package:syriacosmeticsmanger/features/action_center/screens/action_center_screen.dart';

import 'support/a_page_with_words.dart';

class _Service implements ActionCenterServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(path: '/'),
        statusCode: 200,
        data: <String, dynamic>{
          'counts': <String, int>{'total': 0},
          'severities': <String>['critical', 'high', 'medium', 'low'],
          'insights': <Object>[],
        },
      )));
}

void main() {
  testWidgets(
      'the action centre opened while another page listens to it asks for its insights without an error',
      (WidgetTester tester) async {
    final ActionCenterController centre =
        ActionCenterController(actionCenterServiceInterface: _Service());
    await openWithWords(
      tester,
      Consumer<ActionCenterController>(
          builder: (_, ActionCenterController one, __) =>
              const ActionCenterScreen()),
      providers: <ChangeNotifierProvider<ActionCenterController>>[
        ChangeNotifierProvider<ActionCenterController>.value(value: centre)
      ],
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(centre.actionCenter, isNotNull);
  });
}
