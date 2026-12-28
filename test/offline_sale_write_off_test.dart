import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/outbox_policy.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/unsent_sale_authority.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/unsent_sale_server.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/failed_sales_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/offline_sales_banner.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/write_off_sale_dialog.dart';

/// Who lets a sale go that never reached the server (K-12, `k:468`), and that a sale which waits too long is shown before it has
/// failed (K-06, `k:467`). The rule is the server's; these pin what the phone does with its answers.
void main() {
  setUpAll(initializeDateFormatting);

  final DateTime now = DateTime(2026, 12, 23, 12);
  const String storageKey = 'offline_pos_orders';

  late _FakeServer server;
  late SharedPreferences preferences;
  late OfflineSalesController controller;
  late int session;

  PendingPosOrder sale(String id,
          {int daysOld = 0,
          String? takenBy,
          String? storefront,
          String customer = 'Layla',
          String? key = 'key'}) =>
      PendingPosOrder(
        id: id,
        body: <String, dynamic>{
          'cart': <String>[id]
        },
        createdAt: now.subtract(Duration(days: daysOld, hours: 1)),
        orderAmount: 25,
        customerName: customer,
        idempotencyKey: key == null ? null : '$key-$id',
        sellerId: 'shop',
        storefront: storefront,
        takenBy: takenBy,
      );

  Future<void> phone(List<PendingPosOrder> queue,
      {Object? me, bool lastTimeItTookWriteOffs = false}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      storageKey: queue.map((PendingPosOrder order) => order.encode()).toList(),
      if (lastTimeItTookWriteOffs) 'unsent_sales_can_be_written_off': true,
    });
    preferences = await SharedPreferences.getInstance();
    session = 0;
    server = _FakeServer(me);
    controller = OfflineSalesController(
      cartServiceInterface: _FakeCartService(),
      sharedPreferences: preferences,
      hasSession: () => true,
      signedInSellerId: () => 'shop',
      sessionsEnded: () => session,
      now: () => now,
      storefrontsEnabled: false,
      server: server,
    )..loadFromStorage();
    await controller.readAuthority();
  }

  List<PendingPosOrder> stored() =>
      (preferences.getStringList(storageKey) ?? <String>[])
          .map(PendingPosOrder.decode)
          .whereType<PendingPosOrder>()
          .toList();

  Map<String, dynamic> me(
          {bool owner = false,
          int staffId = 4,
          List<String> permissions = const <String>['orders.manage'],
          Map<String, Object>? byMarket,
          bool on = true}) =>
      <String, dynamic>{
        'principal_type': owner ? 'owner' : 'staff',
        'staff_id': owner ? null : staffId,
        'permissions': permissions,
        if (byMarket != null) 'permissions_by_market': byMarket,
        if (on) 'unsent_sales_can_be_written_off': true,
      };

  const List<String> manager = <String>[
    'orders.manage',
    UnsentSaleAuthority.permission
  ];

  SaleRemoval removal() => controller.removalOf(controller.pending.single);

  group('who may let a sale go', () {
    test('a cashier takes their own fresh sale off the phone and no other',
        () async {
      await phone(<PendingPosOrder>[sale('mine', takenBy: '4')], me: me());
      expect(removal(), SaleRemoval.byWhoTookIt);

      await phone(<PendingPosOrder>[sale('theirs', takenBy: '5')], me: me());
      expect(removal(), SaleRemoval.none);
      expect(await controller.remove('theirs'), isFalse);

      await phone(<PendingPosOrder>[sale('nobodys')], me: me());
      expect(removal(), SaleRemoval.none);

      await phone(<PendingPosOrder>[sale('old', takenBy: '4', daysOld: 3)],
          me: me());
      expect(removal(), SaleRemoval.none,
          reason: 'after two days it is the shop that answers for it');
      expect(stored().single.id, 'old');
    });

    test('the owner and whoever the owner lets write off the rest', () async {
      for (final Map<String, dynamic> person in <Map<String, dynamic>>[
        me(owner: true),
        me(permissions: manager)
      ]) {
        await phone(<PendingPosOrder>[sale('old', takenBy: '5', daysOld: 3)],
            me: person);
        expect(removal(), SaleRemoval.writtenOff);
        expect(await controller.remove('old'), isFalse,
            reason: 'never without the server');
      }
    });

    test('the permission counts in the market the sale was taken in', () async {
      final Map<String, dynamic> person = me(permissions: const <String>[
        'orders.manage'
      ], byMarket: <String, Object>{
        'SA': <String>['orders.manage'],
        'KW': manager
      });

      await phone(
          <PendingPosOrder>[sale('kuwait', daysOld: 3, storefront: 'KW')],
          me: person);
      expect(removal(), SaleRemoval.writtenOff);

      await phone(
          <PendingPosOrder>[sale('riyadh', daysOld: 3, storefront: 'SA')],
          me: person);
      expect(removal(), SaleRemoval.none);
    });

    test('a server that takes no write-offs leaves the rule as it was',
        () async {
      for (final Object? answer in <Object?>[
        me(on: false),
        me(owner: true, on: false),
        null
      ]) {
        await phone(<PendingPosOrder>[sale('fresh', takenBy: '5')], me: answer);
        expect(removal(), SaleRemoval.byWhoTookIt);

        await phone(<PendingPosOrder>[sale('old', daysOld: 3)], me: answer);
        expect(removal(), SaleRemoval.none);
        expect(await controller.writeOff('old', reason: 'x', amountAsShown: ''),
            WriteOffAnswer.refused);
        expect(server.asked, isEmpty);
      }
    });

    test(
        'a phone that cannot reach the server does not fall back to the wider rule',
        () async {
      await phone(<PendingPosOrder>[sale('fresh', takenBy: '5')],
          lastTimeItTookWriteOffs: true);

      expect(removal(), SaleRemoval.none);
    });

    test('nobody inherits the answer that was read for the person before them',
        () async {
      await phone(<PendingPosOrder>[sale('old', daysOld: 3)],
          me: me(owner: true));
      expect(removal(), SaleRemoval.writtenOff);

      session++;
      expect(removal(), SaleRemoval.none);
    });
  });

  group('the person on a sale', () {
    test('is written on it, and survives the disk', () async {
      await phone(<PendingPosOrder>[], me: me());
      await controller.enqueue(
          orderBody: <String, dynamic>{},
          orderAmount: 5,
          customerName: 'Omar',
          idempotencyKey: 'k');

      expect(stored().single.takenBy, '4');
    });

    test(
        'is added when the server answers after the sale was rung up, and only for that session',
        () async {
      await phone(<PendingPosOrder>[], me: null);
      await controller.enqueue(
          orderBody: <String, dynamic>{},
          orderAmount: 5,
          customerName: 'Omar',
          idempotencyKey: 'k');
      expect(stored().single.takenBy, isNull);

      server.me = me();
      await controller.readAuthority();
      expect(stored().single.takenBy, '4');

      await phone(<PendingPosOrder>[], me: null);
      await controller.enqueue(
          orderBody: <String, dynamic>{},
          orderAmount: 5,
          customerName: 'Omar',
          idempotencyKey: 'k');
      session++;
      server.me = me();
      await controller.readAuthority();
      expect(stored().single.takenBy, isNull,
          reason: 'another person signed in since');
    });
  });

  group('writing a sale off', () {
    test(
        'it leaves the phone on the two answers that settle it, and on no other',
        () async {
      for (final WriteOffAnswer answer in WriteOffAnswer.values) {
        await phone(<PendingPosOrder>[sale('old', daysOld: 3)],
            me: me(owner: true));
        server.answer = answer;

        expect(
            await controller.writeOff('old',
                reason: 'returned', amountAsShown: 'KD 25.000'),
            answer);
        expect(stored(),
            answer == WriteOffAnswer.refused ? hasLength(1) : isEmpty);
      }
    });

    test('a sale that has no key is given one, on the disk, before it is asked',
        () async {
      await phone(<PendingPosOrder>[sale('old', daysOld: 3, key: null)],
          me: me(owner: true));
      server.answer = WriteOffAnswer.refused;

      await controller.writeOff('old', reason: 'returned', amountAsShown: '');

      expect(server.asked.single.idempotencyKey, isNotNull);
      expect(stored().single.idempotencyKey, server.asked.single.idempotencyKey,
          reason: 'a second try asks about the same sale');
    });

    test('what is sent, and what each answer means', () {
      expect(
          SellerApiUnsentSaleServer.requestFor(sale('old', takenBy: '4'),
              reason: 'returned', amountAsShown: 'KD 25.000'),
          <String, dynamic>{
            'sale_key': 'key-old',
            'amount': 25.0,
            'amount_as_shown': 'KD 25.000',
            'taken_at': now
                .subtract(const Duration(hours: 1))
                .toUtc()
                .toIso8601String(),
            'taken_by_staff_id': 4,
            'reason': 'returned',
          });
      expect(
          SellerApiUnsentSaleServer.requestFor(sale('own', takenBy: 'owner'),
              reason: 'returned', amountAsShown: '')['taken_by_staff_id'],
          isNull);

      const WriteOffAnswer Function(int?, Object?) read =
          SellerApiUnsentSaleServer.answerOf;
      expect(read(200, <String, dynamic>{'written_off': true}),
          WriteOffAnswer.writtenOff);
      expect(read(409, <String, dynamic>{'written_off': false, 'order_id': 9}),
          WriteOffAnswer.recorded);
      expect(read(409, <String, dynamic>{'message': 'conflict'}),
          WriteOffAnswer.refused);
      expect(read(200, '<html>'), WriteOffAnswer.refused);
      expect(read(403, <String, dynamic>{}), WriteOffAnswer.refused);
      expect(read(null, null), WriteOffAnswer.refused);
    });
  });

  group('the screen', () {
    Widget app(Widget child) => MaterialApp(
        home: Scaffold(
            body: ChangeNotifierProvider<OfflineSalesController>.value(
                value: controller, child: child)));
    final Widget sheet = FailedSalesSheet(
        formatAmount: (BuildContext _, double amount) => 'KD $amount');
    final Finder writeItOff = find.descendant(
        of: find.byType(WriteOffSaleDialog),
        matching: find.byType(LavkooGraveButtonWidget));

    testWidgets(
        'a sale that waits too long is shown with its age though it has not failed',
        (WidgetTester tester) async {
      await phone(<PendingPosOrder>[sale('old', daysOld: 3), sale('fresh')]);

      await tester.pumpWidget(app(const OfflineSalesBanner()));
      expect(find.textContaining('unsynced_sales: 2'), findsOneWidget);
      expect(find.textContaining('sales_waiting_too_long: 1'), findsOneWidget);
      expect(find.textContaining('sales_not_sent'), findsNothing);
      expect(find.text('details'), findsOneWidget);

      await tester.pumpWidget(app(sheet));
      expect(find.byType(UnsentSaleWidget), findsOneWidget);
      expect(find.textContaining('days_waited: 3'), findsOneWidget);
      expect(find.text('retry'), findsOneWidget);
    });

    testWidgets('a write-off asks for a reason and carries it to the server',
        (WidgetTester tester) async {
      await phone(<PendingPosOrder>[sale('old', daysOld: 3)],
          me: me(owner: true));
      await tester.pumpWidget(app(sheet));

      await tester.tap(find.byIcon(Icons.assignment_late_outlined));
      await tester.pumpAndSettle();
      await tester.tap(writeItOff);
      await tester.pumpAndSettle();
      expect(server.asked, isEmpty, reason: 'no reason, nothing to press');

      await tester.enterText(find.byType(TextField), ' returned ');
      await tester.pump();
      await tester.tap(writeItOff);
      await tester.pumpAndSettle();

      expect(server.reasons, <String>['returned']);
      expect(server.amounts, <String>['KD 25.0']);
      expect(find.byType(UnsentSaleWidget), findsNothing);
      expect(stored(), isEmpty);
    });

    testWidgets('a refused write-off says that the sale is still there',
        (WidgetTester tester) async {
      await phone(<PendingPosOrder>[sale('old', daysOld: 3)],
          me: me(owner: true));
      server.answer = WriteOffAnswer.refused;
      await tester.pumpWidget(app(sheet));

      await tester.tap(find.byIcon(Icons.assignment_late_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'returned');
      await tester.pump();
      await tester.tap(writeItOff);
      await tester.pumpAndSettle();

      expect(find.text('sale_was_not_written_off'), findsOneWidget);
      expect(find.byType(UnsentSaleWidget), findsOneWidget);
    });

    testWidgets(
        'a sale to nobody in particular is named in the words of the app',
        (WidgetTester tester) async {
      await phone(<PendingPosOrder>[
        sale('walk-in', daysOld: 3, customer: PosCustomerId.walkInName)
      ]);
      await tester.pumpWidget(app(sheet));

      expect(find.textContaining('walk_in_customer'), findsOneWidget);
      expect(find.text('KD 25.0'), findsOneWidget);
    });

    testWidgets("another person's sale says whose it is to remove",
        (WidgetTester tester) async {
      await phone(<PendingPosOrder>[
        sale('theirs', takenBy: '5')
            .copyWith(attempts: OutboxPolicy.maxAttempts, lastError: 'refused')
      ], me: me());
      await tester.pumpWidget(app(sheet));

      expect(find.textContaining('sale_of_another_person_explained'),
          findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.assignment_late_outlined), findsNothing);
    });
  });
}

class _FakeServer implements UnsentSaleServer {
  _FakeServer(this.me);

  Object? me;
  WriteOffAnswer answer = WriteOffAnswer.writtenOff;
  final List<PendingPosOrder> asked = <PendingPosOrder>[];
  final List<String> reasons = <String>[];
  final List<String> amounts = <String>[];

  @override
  Future<UnsentSaleAuthority?> authority() async =>
      UnsentSaleAuthority.fromPrincipal(me);

  @override
  Future<WriteOffAnswer> writeOff(PendingPosOrder sale,
      {required String reason, required String amountAsShown}) async {
    asked.add(sale);
    reasons.add(reason);
    amounts.add(amountAsShown);

    return answer;
  }
}

class _FakeCartService implements CartServiceInterface {
  @override
  Future<dynamic> placeOrderRaw(Map<String, dynamic> orderBody,
          {String? idempotencyKey, String? storefront}) async =>
      ApiResponse.withSuccess(Response<dynamic>(
          requestOptions: RequestOptions(path: '/'),
          statusCode: 500,
          data: <String, dynamic>{}));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
