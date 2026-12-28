import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/services/refund_service_interface.dart';
import 'package:syriacosmeticsmanger/notification/models/notification_body.dart';
import 'package:syriacosmeticsmanger/notification/notification_screens.dart';

import 'support/a_page_with_words.dart';

class _Refunds implements RefundServiceInterface {
  _Refunds({this.isGone = false});

  final bool isGone;
  final List<String> asked = <String>[];

  @override
  Future<ApiResponse> getSingleRefundModel(int? refundId) async {
    asked.add('refund $refundId');
    if (isGone) return answered(<String, Object>{});
    return answered(<String, Object>{
      'id': 2,
      'order_details_id': 17,
      'status': 'pending',
      'amount': 5
    });
  }

  @override
  Future<ApiResponse> getRefundReqDetails(int? orderDetailsId) async {
    asked.add('line $orderDetailsId');
    return ApiResponse.withError('enough');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  testWidgets(
      'a notice that names the refund alone asks for its line too, and going back leaves what was open',
      (WidgetTester tester) async {
    final _Refunds server = _Refunds();
    await openWithWords(tester, const Scaffold(body: Text('what was open')),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<RefundController>.value(
              value: RefundController(refundServiceInterface: server)),
        ]);

    final Widget page = NotificationScreens.of(
        NotificationBody.fromJson(
            <String, dynamic>{'type': 'refund', 'refund_id': '2'}),
        signedIn: true)!;
    navigatorKey.currentState!
        .push(MaterialPageRoute<void>(builder: (_) => page));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(server.asked, <String>['refund 2', 'line 17']);

    await navigatorKey.currentState!.maybePop();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
    expect(find.text('what was open'), findsOneWidget);
  });

  testWidgets('a notice about a refund that is gone says so and does not wait',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold(body: Text('what was open')),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<RefundController>.value(
              value: RefundController(
                  refundServiceInterface: _Refunds(isGone: true))),
        ]);
    navigatorKey.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => NotificationScreens.of(
            NotificationBody.fromJson(
                <String, dynamic>{'type': 'refund', 'refund_id': '2'}),
            signedIn: true)!));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
        find.descendant(
            of: find.byType(LavkooUnreadWidget),
            matching: find.byType(LavkooEmptyWidget)),
        findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });
}
