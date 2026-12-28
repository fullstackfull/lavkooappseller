import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/services/refund_service_interface.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_details_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';

import '../support/a_page_of_the_shop.dart';
import '../support/a_page_with_words.dart';

Map<String, dynamic> _aRefund({String status = 'pending'}) => <String, dynamic>{
      'id': 41,
      'order_id': 102999,
      'order_details_id': 17,
      'status': status,
      'amount': 128.5,
      'refund_reason': 'It leaks',
      'created_at': '2026-12-20T09:15:00.000000Z',
      'customer': <String, Object?>{
        'id': 7,
        'f_name': 'Reem',
        'l_name': 'Al-Harbi',
        'phone': '+966500000000',
        'email': 'reem@example.test',
      },
      'product': <String, Object?>{'id': 3, 'name': 'Rose oil'},
    };

class _Server implements RefundServiceInterface {
  final List<(int?, String, String)> decisions = <(int?, String, String)>[];
  final List<String?> periodsAsked = <String?>[];
  ApiResponse toADecision = answered(<String, Object>{'message': 'done'});
  ApiResponse Function() toOneRequest = _oneRequest;

  static ApiResponse _oneRequest([String changedBy = 'seller']) =>
      answered(<String, Object?>{
        'product_price': 64.25,
        'quntity': 2,
        'subtotal': 128.5,
        'refund_amount': 128.5,
        'refund_request': <Object>[
          <String, Object?>{
            'id': 41,
            'order_details_id': 17,
            'status': 'approved',
            'refund_reason': 'It leaks',
            'refund_status': <Object>[
              <String, Object?>{
                'id': 1,
                'status': 'approved',
                'message': 'Send it back, please',
                'change_by': changedBy,
                'created_at': '2026-12-20T10:15:00.000000Z',
              },
            ],
          },
        ],
      });

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final List<Object?> told = invocation.positionalArguments;
    switch (invocation.memberName) {
      case #getRefundList:
        periodsAsked.add(told.first as String?);
        return Future<ApiResponse>.value(answered(<Object>[_aRefund()]));
      case #getSingleRefundModel:
        return Future<ApiResponse>.value(answered(_aRefund()));
      case #getRefundReqDetails:
        return Future<ApiResponse>.value(toOneRequest());
      case #refundStatus:
        decisions.add((told[0] as int?, '${told[1]}', '${told[2]}'));
        return Future<ApiResponse>.value(toADecision);
    }
    throw UnimplementedError('${invocation.memberName}');
  }
}

class _Days extends ChangeNotifier implements VatController {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Shop extends ChangeNotifier implements ShopController {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late _Server server;
  late RefundController refunds;

  setUp(() {
    server = _Server();
    refunds = RefundController(refundServiceInterface: server);
  });

  Future<void> open(WidgetTester tester, WidgetBuilder page) async {
    await openInTheShop(tester, page, providers: <SingleChildWidget>[
      ChangeNotifierProvider<RefundController>.value(value: refunds),
      ChangeNotifierProvider<VatController>.value(value: _Days()),
      ChangeNotifierProvider<ShopController>.value(value: _Shop()),
    ]);
    await tester.pumpAndSettle();
  }

  Future<void> openThePage(WidgetTester tester) => open(
      tester,
      (_) => const RefundDetailsScreen(
          refundModel: null, orderDetailsId: 17, fromNotification: true));

  testWidgets(
      'a request in the list says who asks, for what, and in their words',
      (WidgetTester tester) async {
    await open(tester, (_) => const RefundScreen(fromNotification: false));

    for (final String words in <String>[
      'Reem Al-Harbi',
      'Order 102999',
      'It leaks',
      'Rose oil',
      '1 refund request',
    ]) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
  });

  testWidgets('a request pushed aside is approved, for the days that are shown',
      (WidgetTester tester) async {
    await open(tester, (_) => const RefundScreen(fromNotification: false));
    await refunds.getRefundList(tester.element(find.byType(RefundScreen)),
        type: 'this_week');
    await tester.pumpAndSettle();

    await tester.drag(find.text('It leaks'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(server.decisions, isEmpty, reason: 'it asks first');

    await tester.tap(find.widgetWithText(FilledButton, 'Approve'));
    await tester.pumpAndSettle();
    expect(server.decisions, <(int, String, String)>[(41, 'approved', '')]);
    expect(server.periodsAsked, <String>['all', 'this_week', 'this_week']);
    expect(find.text('Close'), findsOneWidget);
  });

  testWidgets(
      'a refusal without a reason is not sent, and says so at the field',
      (WidgetTester tester) async {
    await openThePage(tester);

    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reject').last);
    await tester.pumpAndSettle();
    expect(find.text('Write a note with the reason first'), findsOneWidget);
    expect(server.decisions, isEmpty);

    await tester.enterText(find.byType(TextFormField), 'It was opened');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reject').last);
    await tester.pumpAndSettle();
    expect(server.decisions,
        <(int, String, String)>[(41, 'rejected', 'It was opened')]);
  });

  testWidgets('why the server refused stays where it was asked',
      (WidgetTester tester) async {
    server.toADecision = answered(<String, Object>{
      'errors': <Object>[
        <String, String>{'code': 'note', 'message': 'The money went back.'}
      ],
    });
    await openThePage(tester);
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'It was opened');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reject').last);
    await tester.pumpAndSettle();

    expect(find.text('The money went back.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('once the platform has decided there is nothing left to answer',
      (WidgetTester tester) async {
    server.toOneRequest = () => _Server._oneRequest('admin');
    await openThePage(tester);

    expect(find.text('Send it back, please'), findsOneWidget);
    expect(find.text('Reject'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Approve'), findsNothing);
  });

  testWidgets('a request that cannot be read says why, and can be asked again',
      (WidgetTester tester) async {
    server.toOneRequest = () => ApiResponse.withError('The line is gone');
    await openThePage(tester);
    expect(find.byType(LavkooUnreadWidget), findsOneWidget);

    server.toOneRequest = _Server._oneRequest;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Send it back, please'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });
}
