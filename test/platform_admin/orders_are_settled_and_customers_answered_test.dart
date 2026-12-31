import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';

import 'support/contract.dart';
import 'support/management_shell.dart';
import 'support/scripted_adapter.dart';

Map<Object?, Object?> bodyOf(RecordedRequest request) =>
    request.data! as Map<Object?, Object?>;

/// Bringing an order to its end, saying who carries it, confirming a transfer and answering a customer (SEL-04). The
/// answers are the backend's own, rendered by its tests into docs/gcc/platform-admin-fixtures/settling.
void main() {
  const Set<PlatformCapability> keys = <PlatformCapability>{
    PlatformCapability.orderDelivery,
    PlatformCapability.orderCancellation,
    PlatformCapability.riderAppointment,
    PlatformCapability.offlinePayments,
    PlatformCapability.customerAnswers,
  };

  ServerAnswer settling(String name,
      [Map<String, Object?> changed = const <String, Object?>{}]) {
    final Map<String, dynamic> answer = contractBody('settling/$name');

    return (
      status: contractStatus('settling/$name'),
      body: <String, Object?>{
        ...answer,
        'data': <String, Object?>{
          ...answer['data'] as Map<String, dynamic>,
          ...changed
        }
      }
    );
  }

  Future<ManagementShell> orders(WidgetTester tester, String route,
      List<ServerAnswer> read, List<ServerAnswer> written,
      {Set<PlatformCapability> without = const <PlatformCapability>{}}) async {
    final ManagementShell shell =
        await ManagementShell.signIn(without: without);
    shell
      ..answer('GET $route', read)
      ..answer('POST $route', written);
    await shell.pump(tester);
    await ManagementShell.press(
        tester, find.byIcon(Icons.receipt_long_outlined));
    return shell;
  }

  Future<void> choose(WidgetTester tester, String deed) async {
    await ManagementShell.press(
        tester, ManagementShell.button('Finish or appoint'));
    await ManagementShell.press(
        tester,
        find.descendant(
            of: find.byType(BottomSheet), matching: find.text(deed)));
  }

  Finder deedButton(String deed) =>
      find.widgetWithText(LavkooBusyButtonWidget, deed);

  testWidgets(
      'none of the five is offered to a grant that does not hold its key',
      (WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn(without: keys);
    await shell.pump(tester);
    await ManagementShell.press(
        tester, find.byIcon(Icons.receipt_long_outlined));

    expect(ManagementShell.button('Move to the next step'), findsOneWidget);
    expect(ManagementShell.button('Finish or appoint'), findsNothing);
  });

  testWidgets('a grant with one key is offered that one only',
      (WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn(
        without: keys.difference(
            <PlatformCapability>{PlatformCapability.orderDelivery}));
    await shell.pump(tester);
    await ManagementShell.press(
        tester, find.byIcon(Icons.receipt_long_outlined));
    await ManagementShell.press(
        tester, ManagementShell.button('Finish or appoint'));

    expect(find.text('Mark as delivered'), findsOneWidget);
    expect(find.text('Cancel the order'), findsNothing);
    expect(find.text('Appoint a delivery man'), findsNothing);
    expect(find.text('Confirm the transfer'), findsNothing);
  });

  testWidgets(
      'an order is delivered from the status it was read in, after it was agreed to and proved again',
      (WidgetTester tester) async {
    final ManagementShell shell =
        await orders(tester, '/orders/7000/delivery', <ServerAnswer>[
      settling('order_delivery')
    ], <ServerAnswer>[
      ManagementShell.stepUpRequired,
      settling('order_delivery',
          <String, Object?>{'status': 'delivered', 'is_paid': true})
    ]);
    await choose(tester, 'Mark as delivered');

    await ManagementShell.press(tester, deedButton('Mark as delivered'));
    expect(shell.writes, isEmpty);
    await ManagementShell.agree(tester);
    expect(find.byType(Dialog), findsOneWidget,
        reason: 'the second factor is asked for again');
    await tester.enterText(
        find.descendant(
            of: find.byType(Dialog), matching: find.byType(TextField)),
        '123456');
    await tester.pump();
    await ManagementShell.press(
        tester,
        find
            .descendant(
                of: find.byType(Dialog),
                matching: find.byWidgetPredicate(
                    (Widget widget) => widget is ButtonStyleButton))
            .last);

    final List<RecordedRequest> sent = shell.sent('POST /orders/7000/delivery');
    expect(
        sent.map(bodyOf), everyElement(<String, Object?>{'from': 'pending'}));
    expect(sent, hasLength(2),
        reason: 'the same act is sent once more after the proof');
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('an order whose money nobody confirmed says so and has no button',
      (WidgetTester tester) async {
    final ManagementShell shell =
        await orders(tester, '/orders/7000/delivery', <ServerAnswer>[
      settling('order_delivery', <String, Object?>{
        'payment_method': 'offline_payment',
        'is_possible': false,
        'why_not': 'money_is_not_confirmed'
      })
    ], const <ServerAnswer>[]);
    await choose(tester, 'Mark as delivered');

    expect(find.textContaining('The money of this order is not confirmed yet.'),
        findsOneWidget);
    expect(deedButton('Mark as delivered'), findsNothing);
    expect(shell.writes, isEmpty);
  });

  testWidgets('a cancelled order goes to its own address',
      (WidgetTester tester) async {
    final ManagementShell shell =
        await orders(tester, '/orders/7000/cancellation', <ServerAnswer>[
      settling('order_cancellation')
    ], <ServerAnswer>[
      settling('order_cancellation', <String, Object?>{'status': 'canceled'})
    ]);
    await choose(tester, 'Cancel the order');
    await ManagementShell.press(tester, deedButton('Cancel the order'));
    await ManagementShell.agree(tester);

    expect(bodyOf(shell.sent('POST /orders/7000/cancellation').single),
        <String, Object?>{'from': 'pending'});
    expect(shell.sent('POST /orders/7000/delivery'), isEmpty);
    expect(find.byType(BottomSheet), findsNothing);
    expect(shell.sent('GET /orders'), hasLength(2));
  });

  testWidgets(
      'a rider is chosen from those the server names, and what stood before is sent along',
      (WidgetTester tester) async {
    final ManagementShell shell =
        await orders(tester, '/orders/7000/rider', <ServerAnswer>[
      settling('order_rider')
    ], <ServerAnswer>[
      settling('order_rider', <String, Object?>{'rider_id': 31})
    ]);
    await choose(tester, 'Appoint a delivery man');
    expect(
        tester
            .widget<LavkooBusyButtonWidget>(
                deedButton('Appoint a delivery man'))
            .onPressed,
        isNull);

    await ManagementShell.press(tester, find.text('Choose a delivery man'));
    await ManagementShell.press(tester, find.text('Sami Hadi'));
    await ManagementShell.press(tester, deedButton('Appoint a delivery man'));
    await ManagementShell.agree(tester);

    expect(bodyOf(shell.sent('POST /orders/7000/rider').single),
        <String, Object?>{'rider_id': 31, 'seen': 0});
  });

  testWidgets('a transfer is confirmed by the stamp of what was read',
      (WidgetTester tester) async {
    final ManagementShell shell =
        await orders(tester, '/orders/7000/offline-payment', <ServerAnswer>[
      settling('offline_payment')
    ], <ServerAnswer>[
      settling('offline_payment', <String, Object?>{'is_paid': true})
    ]);
    await choose(tester, 'Confirm the transfer');
    expect(find.text('TR-55'), findsOneWidget,
        reason: 'what the customer wrote stands above the button');
    await ManagementShell.press(tester, deedButton('Confirm the transfer'));
    await ManagementShell.agree(tester);

    expect(
        bodyOf(shell.sent('POST /orders/7000/offline-payment').single),
        <String, Object?>{
          'stamp': contractData('settling/offline_payment')['stamp']
        });
  });

  group('a support issue', () {
    Future<ManagementShell> conversation(
        WidgetTester tester, List<ServerAnswer> written) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell
        ..answer('GET /support-issues/31/answers', <ServerAnswer>[
          settling('customer_answers', <String, Object?>{'id': 31})
        ])
        ..answer('POST /support-issues/31/answers', written);
      await shell.pump(tester);
      await ManagementShell.open(tester, Icons.support_agent_outlined);
      await ManagementShell.press(tester, find.text('Read and answer'));
      return shell;
    }

    testWidgets('is answered under what was read, and nothing empty is sent',
        (WidgetTester tester) async {
      final ManagementShell shell = await conversation(tester, <ServerAnswer>[
        settling('customer_answers', <String, Object?>{
          'id': 31,
          'last_id': 5,
          'lines': <Object?>[
            <String, Object?>{
              'id': 0,
              'by': 'customer',
              'text': 'Written by the customer',
              'pictures': 0,
              'at': null
            },
            <String, Object?>{
              'id': 5,
              'by': 'desk',
              'text': 'We send it again',
              'pictures': 0,
              'at': null
            },
          ]
        })
      ]);
      expect(find.text('Written by the customer'), findsOneWidget);
      expect(
          tester
              .widget<LavkooBusyButtonWidget>(deedButton('Answer the customer'))
              .onPressed,
          isNull);

      await ManagementShell.type(tester, 'Your answer', '  We send it again ');
      await ManagementShell.settle(tester);
      await ManagementShell.press(tester, deedButton('Answer the customer'));
      expect(shell.writes, isEmpty);
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /support-issues/31/answers').single),
          <String, Object?>{'text': 'We send it again', 'seen': 0});
      expect(find.byType(LavkooBubbleWidget), findsNWidgets(2));
    });

    testWidgets(
        'that somebody wrote in meanwhile is read again first, and the typed words stay',
        (WidgetTester tester) async {
      final ManagementShell shell = await conversation(tester, <ServerAnswer>[
        (
          status: 409,
          body: <String, Object?>{
            'errors': <Object?>[
              <String, Object?>{
                'code': 'support_issue_changed',
                'message': 'x',
                'current': <String, Object?>{'last_id': 4}
              }
            ]
          }
        )
      ]);
      await ManagementShell.type(tester, 'Your answer', 'We send it again');
      await ManagementShell.settle(tester);
      await ManagementShell.press(tester, deedButton('Answer the customer'));
      await ManagementShell.agree(tester);

      expect(
          find.descendant(
              of: find.byType(BottomSheet),
              matching: find.textContaining(
                  'Something new was written in this conversation.')),
          findsOneWidget);
      expect(find.text('We send it again'), findsOneWidget);
      await ManagementShell.press(
          tester, ManagementShell.button('Read it again'));
      expect(shell.sent('GET /support-issues/31/answers'), hasLength(2));
    });
  });
}
