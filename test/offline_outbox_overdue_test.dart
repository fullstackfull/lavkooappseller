import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/outbox_policy.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';

/// How long a queued POS sale may sit unsent, and who may take it off the device.
///
/// The owner's answer to K-06 `k:467` and K-12 `k:468`, taken under his delegation of list C on 2026-12-21 and recorded in
/// `docs/gcc/DECISIONS.md` as "Owner-register decision K-06/K-12": two days, and then the store manager. Before it this app
/// had NO rule in time at all -- `OutboxPolicy.maxAttempts` bounds the REPLAYS and `PendingPosOrder.createdAt` was recorded
/// and read by nothing for a limit -- and whoever had the till open could discard any failed sale of their own.
///
/// What these pin is the half that is buildable in this app. The MANAGER is not: there is no manager, staff member or role
/// anywhere in `lib/`, so the authority has to come from the server. What is built is the refusal, and the refusal alone.
///
/// **Nothing here deletes a sale.** Every case below ends with the sale still on the device, which is the property the whole
/// outbox exists for: an earlier version dropped a sale after its tenth failure without a word, and the seller never learned
/// that money taken at the counter had not been recorded.
void main() {
  const String storageKey = 'offline_pos_orders';
  const String theSeller = 'seller-a';

  /// A sale as the queue holds it: its id, its key and its cart are one word, so a test can say which sale it means.
  PendingPosOrder sale(String key,
          {required DateTime takenAt,
          int attempts = 0,
          String? seller = theSeller}) =>
      PendingPosOrder(
        id: key,
        body: <String, dynamic>{
          'user_id': 0,
          'cart': <String>[key]
        },
        createdAt: takenAt,
        orderAmount: 25,
        customerName: 'Layla',
        attempts: attempts,
        idempotencyKey: key,
        sellerId: seller,
      );

  group('how long a sale may wait (k:467)', () {
    test(
        'the rule is a duration and not a count of replays, and the two are read from different things',
        () {
      final DateTime now = DateTime(2026, 12, 21, 12);
      final PendingPosOrder freshButExhausted = sale('fresh',
          takenAt: now.subtract(const Duration(minutes: 1)),
          attempts: OutboxPolicy.maxAttempts);
      final PendingPosOrder oldButBarelyTried = sale('old',
          takenAt: now.subtract(const Duration(days: 7)), attempts: 1);

      // A minute of bad signal can use all ten attempts, and that sale is not old; a server unreachable for a week leaves a
      // sale with one attempt, and that is the sale the shop needs to see. Asking one question with the other's answer is
      // the mistake this separation exists to prevent.
      expect(OutboxPolicy.hasFailed(freshButExhausted), isTrue);
      expect(OutboxPolicy.isOverdue(freshButExhausted, now: now), isFalse);

      expect(OutboxPolicy.hasFailed(oldButBarelyTried), isFalse);
      expect(OutboxPolicy.isOverdue(oldButBarelyTried, now: now), isTrue);
    });

    test(
        'two days, read from when the sale was taken, and the boundary itself is overdue',
        () {
      final DateTime taken = DateTime(2026, 12, 19, 9);

      expect(OutboxPolicy.overdueAfter, const Duration(days: 2),
          reason:
              "the owner's own figure, recorded in DECISIONS.md; it is the one lever of this whole rule");

      final PendingPosOrder order = sale('one', takenAt: taken);
      expect(OutboxPolicy.isOverdue(order, now: taken), isFalse);
      expect(
          OutboxPolicy.isOverdue(order,
              now: taken
                  .add(const Duration(days: 2) - const Duration(seconds: 1))),
          isFalse);
      expect(
          OutboxPolicy.isOverdue(order,
              now: taken.add(const Duration(days: 2))),
          isTrue,
          reason: 'at exactly two days it has waited two days');
      expect(
          OutboxPolicy.isOverdue(order,
              now: taken.add(const Duration(days: 30))),
          isTrue);
    });

    test(
        'a long enough duration is the off position: no sale is ever overdue, which is every build before this one',
        () {
      // The reversal the decision promises, read as arithmetic rather than asserted: `isOverdue` compares one duration, so a
      // duration nothing can reach leaves the queue exactly as it was. This is what the decision means by one lever.
      final DateTime now = DateTime(2026, 12, 21, 12);
      final PendingPosOrder ancient = sale('ancient', takenAt: DateTime(2020));

      expect(now.difference(ancient.createdAt) >= const Duration(days: 36500),
          isFalse);
      expect(now.difference(ancient.createdAt) >= OutboxPolicy.overdueAfter,
          isTrue);
    });

    test(
        'the overdue sales of a queue are named, whether or not they have used their replays',
        () {
      final DateTime now = DateTime(2026, 12, 21, 12);
      final List<PendingPosOrder> queue = <PendingPosOrder>[
        sale('fresh', takenAt: now.subtract(const Duration(hours: 1))),
        sale('old-and-failed',
            takenAt: now.subtract(const Duration(days: 3)),
            attempts: OutboxPolicy.maxAttempts),
        sale('old-and-waiting',
            takenAt: now.subtract(const Duration(days: 5)), attempts: 2),
      ];

      expect(
          OutboxPolicy.overdueAmong(queue, now: now)
              .map((PendingPosOrder order) => order.id)
              .toList(),
          <String>['old-and-failed', 'old-and-waiting'],
          reason:
              'overdue is about the clock; whether it also failed its replays is a different fact');
    });
  });

  group('who may remove a failed sale (k:468)', () {
    late SharedPreferences preferences;
    late _FakeCartService service;
    late DateTime clock;
    late OfflineSalesController controller;

    Future<void> deviceHolding(List<PendingPosOrder> queue) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        storageKey:
            queue.map((PendingPosOrder order) => order.encode()).toList(),
      });
      preferences = await SharedPreferences.getInstance();
      service = _FakeCartService();
      controller = OfflineSalesController(
        cartServiceInterface: service,
        sharedPreferences: preferences,
        hasSession: () => true,
        signedInSellerId: () => theSeller,
        sessionsEnded: () => 0,
        now: () => clock,
        storefrontsEnabled: false,
      )..loadFromStorage();
    }

    List<String> onTheDisk() =>
        (preferences.getStringList(storageKey) ?? <String>[])
            .map(PendingPosOrder.decode)
            .whereType<PendingPosOrder>()
            .map((PendingPosOrder order) => order.id)
            .toList();

    setUp(() => clock = DateTime(2026, 12, 21, 12));

    test(
        'the seller takes their own fresh sale off the device, as they always could',
        () async {
      await deviceHolding(<PendingPosOrder>[
        sale('fresh', takenAt: clock.subtract(const Duration(hours: 5)))
      ]);

      expect(await controller.remove('fresh'), isTrue);
      expect(controller.pending, isEmpty);
      expect(onTheDisk(), isEmpty,
          reason: 'and it is gone from the disk, not only from memory');
    });

    test(
        'an overdue sale is refused, and the caller is told so rather than led to believe it went',
        () async {
      await deviceHolding(<PendingPosOrder>[
        sale('overdue', takenAt: clock.subtract(const Duration(days: 3)))
      ]);

      expect(await controller.remove('overdue'), isFalse,
          reason:
              'a dialog that answers yes and then does nothing is the silence this outbox exists to end');
      expect(controller.pending.single.id, 'overdue');
      expect(onTheDisk(), <String>['overdue']);
    });

    test(
        'the same sale becomes unremovable as the clock passes two days, and nothing else about it changes',
        () async {
      final DateTime taken = DateTime(2026, 12, 19, 9);
      await deviceHolding(<PendingPosOrder>[sale('one', takenAt: taken)]);

      clock = taken.add(const Duration(days: 2) - const Duration(minutes: 1));
      expect(controller.mayRemove(controller.pending.single), isTrue);
      expect(controller.overdueSales, isEmpty);

      clock = taken.add(const Duration(days: 2, minutes: 1));
      expect(controller.mayRemove(controller.pending.single), isFalse);
      expect(controller.overdueSales.single.id, 'one');
      expect(controller.pending.single.id, 'one',
          reason: 'it is still queued, still listed and still retried');
    });

    test('clearing the queue keeps an overdue sale and takes the fresh ones',
        () async {
      await deviceHolding(<PendingPosOrder>[
        sale('fresh', takenAt: clock.subtract(const Duration(hours: 2))),
        sale('overdue', takenAt: clock.subtract(const Duration(days: 4))),
        sale('also-fresh', takenAt: clock.subtract(const Duration(days: 1))),
      ]);

      await controller.clear();

      // A rule that a sale cannot be discarded one at a time but can be discarded in a batch is not a rule.
      expect(
          controller.pending.map((PendingPosOrder order) => order.id).toList(),
          <String>['overdue']);
      expect(onTheDisk(), <String>['overdue']);
    });

    test(
        'an overdue sale is still SENT when the server will take it, so nothing is stranded',
        () async {
      await deviceHolding(<PendingPosOrder>[
        sale('overdue', takenAt: clock.subtract(const Duration(days: 9)))
      ]);

      expect(await controller.syncPending(), 1);
      expect(service.sales, <String>['overdue'],
          reason: 'the refusal is about discarding it, never about sending it');
      expect(controller.pending, isEmpty,
          reason:
              'and a sale the server recorded leaves the queue as any other does');
    });

    test(
        "another seller's overdue sale is not removed either, and for the older reason as well",
        () async {
      await deviceHolding(<PendingPosOrder>[
        sale('theirs',
            takenAt: clock.subtract(const Duration(days: 4)),
            seller: 'seller-b'),
      ]);

      expect(controller.pending, isEmpty,
          reason:
              "it is not this session's sale, so this session does not list it");
      expect(await controller.remove('theirs'), isFalse);
      expect(onTheDisk(), <String>['theirs']);
    });
  });
}

/// The server, as far as the outbox can tell: it records every sale it is handed.
class _FakeCartService implements CartServiceInterface {
  final List<String> sales = <String>[];

  @override
  Future<dynamic> placeOrderRaw(Map<String, dynamic> orderBody,
      {String? idempotencyKey, String? storefront}) async {
    sales.add((orderBody['cart'] as List<dynamic>).single as String);

    return ApiResponse.withSuccess(Response<dynamic>(
      requestOptions: RequestOptions(path: '/'),
      statusCode: 200,
      data: <String, dynamic>{'order_id': 1},
    ));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
