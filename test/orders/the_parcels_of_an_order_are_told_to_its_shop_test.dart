import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_parcel_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_parcels_widget.dart';

import '../support/a_page_with_words.dart';
import 'support/an_order_and_its_server.dart';

/// What `/api/v3/seller/orders/{id}/parcels` answers, as far as it is asked here.
class _ServerOfParcels extends OrderServer {
  _ServerOfParcels(this.toParcels);

  final ApiResponse toParcels;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #getParcels
          ? Future<ApiResponse>.value(toParcels)
          : super.noSuchMethod(invocation);
}

void main() {
  const Map<String, Object> twoParcels = <String, Object>{
    'parcels': <Object>[
      <String, Object?>{
        'number': 1,
        'state': 'in_transit',
        'state_label': 'On the way',
        'tracking_number': 'TRK-1',
        'tracking_url': 'https://track.example.test/TRK-1',
        'items': <Object>[
          <String, Object>{
            'order_detail_id': 4,
            'name': 'Rose water',
            'quantity': 2
          },
        ],
      },
      <String, Object?>{
        'number': 2,
        'state': 'awaits_booking',
        'state_label': 'Waiting for the booking to be confirmed',
        'tracking_number': null,
        'tracking_url': 'javascript:alert(1)',
        'items': <Object>[
          <String, Object>{
            'order_detail_id': 5,
            'name': 'Night cream',
            'quantity': 1
          },
        ],
      },
    ],
  };

  Future<void> open(WidgetTester tester, ApiResponse answer) async {
    final OrderDesk desk = OrderDesk(_ServerOfParcels(answer));
    await desk.details.getParcels('102999');
    await desk.open(tester, (_) => const Scaffold(body: OrderParcelsWidget()),
        width: 320);
  }

  testWidgets('each parcel is told with its state, its goods and its number',
      (WidgetTester tester) async {
    await open(tester, answered(twoParcels));

    expect(find.text('On the way'), findsOneWidget);
    expect(find.textContaining('Rose water'), findsOneWidget);
    expect(find.text('TRK-1'), findsOneWidget);
    expect(
        find.text('Waiting for the booking to be confirmed'), findsOneWidget);
    expect(find.byIcon(Icons.content_copy_rounded), findsOneWidget);
    expect(find.byIcon(Icons.open_in_new_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a server that does not know the question changes nothing',
      (WidgetTester tester) async {
    for (final ApiResponse answer in <ApiResponse>[
      answered(<String, Object>{'parcels': <Object>[]}),
      answered(<String, Object>{}),
      ApiResponse.withError('Not found'),
    ]) {
      await open(tester, answer);
      expect(find.byType(Text), findsNothing);
    }
  });

  test('only a page that is opened over https is offered', () {
    final List<OrderParcelModel> parcels =
        OrderParcelModel.listFrom(twoParcels);

    expect(parcels.first.trackingPage?.host, 'track.example.test');
    expect(parcels.last.trackingPage, isNull);
  });
}
