import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/services/return_service_interface.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/return_details_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/returns_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';

import '../support/a_page_of_the_shop.dart';
import '../support/a_page_with_words.dart';

Map<String, dynamic> _aReturn(int id, {String status = 'authorized'}) =>
    <String, dynamic>{
      'id': id,
      'reference': 'RMA-$id',
      'status': status,
      'product_id': 3,
      'product_name': 'Rose oil $id',
      'qty': 2,
      'reason': 'It leaks',
      'is_open': true,
      'created_at': '2026-12-20T09:15:00.000000Z',
      'tracking_number': 'TRK-55',
    };

class _Server implements ReturnServiceInterface {
  final List<String> told = <String>[];
  final List<int> pagesAsked = <int>[];
  ApiResponse toADeed = answered(<String, Object>{'message': 'done'});
  ApiResponse? toOneReturn;

  @override
  Future<ApiResponse> getReturns({String? status, int offset = 1}) async {
    pagesAsked.add(offset);

    return answered(<String, Object>{
      'total_size': 30,
      'offset': offset,
      'statuses': <String>['authorized', 'in_transit'],
      'returns': <Object>[
        for (int id = 1; id <= (offset == 1 ? 25 : 5); id++)
          _aReturn(offset * 100 + id),
      ],
    });
  }

  @override
  Future<ApiResponse> getReturn(int id) async =>
      toOneReturn ??
      answered(<String, Object>{
        'return': _aReturn(id),
        'ledger': <Object>[
          <String, Object>{'entry_type': 'refund', 'credit': 0, 'debit': 70.71},
        ],
      });

  @override
  Future<ApiResponse> receive(int id, {required bool restock}) async {
    told.add('received $id, back to the shelf: $restock');
    return toADeed;
  }

  @override
  Future<ApiResponse> reject(int id, {required String reason}) async {
    told.add('rejected $id: $reason');
    return toADeed;
  }

  @override
  Future<ApiResponse> markInTransit(int id,
      {String? carrier, String? trackingNumber}) async {
    told.add('on its way $id: $trackingNumber');
    return toADeed;
  }
}

void main() {
  late _Server server;

  setUp(() => server = _Server());

  Future<void> open(WidgetTester tester, Widget page) async {
    await openInTheShop(tester, (_) => page, providers: <SingleChildWidget>[
      ChangeNotifierProvider<ReturnController>.value(
          value: ReturnController(returnServiceInterface: server)),
    ]);
    await tester.pumpAndSettle();
  }

  testWidgets('the list goes on where its first page ends',
      (WidgetTester tester) async {
    await open(tester, const ReturnsScreen());
    expect(find.text('30 returns'), findsOneWidget);
    expect(server.pagesAsked, <int>[1]);

    await tester.scrollUntilVisible(find.text('Rose oil 205'), 700,
        scrollable: find.descendant(
            of: find.byType(ReturnsScreen),
            matching: find.byWidgetPredicate((Widget part) =>
                part is Scrollable &&
                part.axisDirection == AxisDirection.down)));
    await tester.pumpAndSettle();
    expect(server.pagesAsked, <int>[1, 2]);
    expect(find.byType(ReturnCardWidget), findsWidgets);
  });

  testWidgets('goods are received only once it is said where they go',
      (WidgetTester tester) async {
    await open(tester, const ReturnDetailsScreen(returnId: 9));
    await tester.tap(find.widgetWithText(FilledButton, 'Receive return'));
    await tester.pumpAndSettle();
    final Finder go = find.widgetWithText(FilledButton, 'Receive return').last;

    await tester.tap(go);
    await tester.pumpAndSettle();
    expect(find.text('Choose one of the two first.'), findsOneWidget);
    expect(server.told, isEmpty);

    await tester.tap(find.text('No, do not restock'));
    await tester.pumpAndSettle();
    expect(find.text('Choose one of the two first.'), findsNothing);
    await tester.tap(go);
    await tester.pumpAndSettle();
    expect(server.told, <String>['received 9, back to the shelf: false']);
    expect(find.text('The return was received'), findsOneWidget);
  });

  testWidgets('goods that are not taken back need a reason',
      (WidgetTester tester) async {
    await open(tester, const ReturnDetailsScreen(returnId: 9));
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reject').last);
    await tester.pumpAndSettle();
    expect(server.told, isEmpty);

    await tester.enterText(find.byType(TextFormField), 'Not ours');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reject').last);
    await tester.pumpAndSettle();
    expect(server.told, <String>['rejected 9: Not ours']);
  });

  testWidgets('a refusal of the server is told where it was asked',
      (WidgetTester tester) async {
    server.toADeed = ApiResponse.withError('It is closed already');
    await open(tester, const ReturnDetailsScreen(returnId: 9));
    await tester.tap(find.text('Mark as on its way'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'TRK-7');
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pumpAndSettle();

    expect(server.told, <String>['on its way 9: TRK-7']);
    expect(find.text('The return did not change'), findsOneWidget);
    expect(find.text('It is closed already'), findsOneWidget);
  });

  testWidgets('a return that cannot be read says why, and can be asked again',
      (WidgetTester tester) async {
    server.toOneReturn = ApiResponse.withError('No such return');
    await open(tester, const ReturnDetailsScreen(returnId: 9));
    server.toOneReturn = null;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Rose oil 9'), findsOneWidget);
    expect(find.text('TRK-55'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });
}
