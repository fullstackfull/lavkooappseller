import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/unsent_sale_authority.dart';

/// How a sale that was not sent may leave the device.
enum SaleRemoval {
  /// By the person who took it, on this device alone.
  byWhoTookIt,

  /// Through the server, which writes down who let it go and why.
  writtenOff,

  /// Not by this person.
  none,
}

/// What the offline outbox does with a sale it could not send. A queued sale is the only record of money taken at the counter, so it is never dropped: after [maxAttempts] failed replays it stops
/// being replayed by itself and stays on the device, with its last error, until the seller retries it or removes it. An earlier version deleted it after the tenth failure without a word, and the
/// seller never learned that a sale had not been recorded.
///
/// There are TWO limits here and they are not the same limit. [maxAttempts] bounds the REPLAYS: how many times the app sends a sale before it stops sending it by itself. [overdueAfter] bounds the
/// TIME: how long the sale may sit on the device before the shop has to account for it. Neither deletes anything. A sale that has used its attempts is still on the device; a sale that is overdue is
/// still on the device and can still be retried -- what changes at [overdueAfter] is that the seller may no longer take it off the device themselves.
class OutboxPolicy {
  const OutboxPolicy._();

  static const int maxAttempts = 10;

  /// How long a queued sale may sit unsent before the shop has to account for it.
  ///
  /// Two days, the owner's own figure, recorded under his delegation of list C on
  /// 2026-12-21 -- `docs/gcc/DECISIONS.md`, "Owner-register decision K-06/K-12".
  /// Until then this app had NO rule in time at all: [maxAttempts] bounds how many
  /// times a sale is REPLAYED and says nothing about how long it may wait, and
  /// `PendingPosOrder.createdAt` was recorded and read by nothing for a limit.
  ///
  /// It is ONE constant on purpose, and it is the whole lever. Raise it to a long
  /// duration and no sale is ever overdue, which is exactly the behaviour of every
  /// build before this one: nothing else has to be undone.
  static const Duration overdueAfter = Duration(days: 2);

  /// Whether the sale has waited past [overdueAfter].
  ///
  /// It is read from when the sale was TAKEN and never from its attempts, because
  /// the two answer different questions: a sale can use its ten replays in a minute
  /// of bad signal and be perfectly fresh, and a sale with one attempt against a
  /// server that was unreachable for a week is the one the shop needs to see.
  static bool isOverdue(PendingPosOrder order, {required DateTime now}) =>
      now.difference(order.createdAt) >= overdueAfter;

  /// The sales that have waited too long, whether or not they have failed.
  static List<PendingPosOrder> overdueAmong(List<PendingPosOrder> pending, {required DateTime now}) =>
      pending.where((PendingPosOrder order) => isOverdue(order, now: now)).toList();

  /// How the sale may leave the device without being sent, for the person who is signed in.
  ///
  /// Whoever took a sale removes it until it is overdue. After that it is the shop's to account for: the owner writes it off, or
  /// somebody the owner lets, and the server keeps the line that says who (K-12). A sale of another person, and one that names
  /// nobody, is treated the same way from the first minute.
  ///
  /// A server that takes no write-offs leaves the rule as it was before it could: any fresh sale of the shop may be removed, and an
  /// overdue one by nobody.
  static SaleRemoval removalOf(PendingPosOrder order, {required DateTime now, required UnsentSaleAuthority authority}) {
    final bool overdue = isOverdue(order, now: now);
    if (!authority.serverTakesWriteOffs) {
      return overdue ? SaleRemoval.none : SaleRemoval.byWhoTookIt;
    }
    if (!overdue && order.takenBy != null && order.takenBy == authority.person) {
      return SaleRemoval.byWhoTookIt;
    }

    return authority.mayWriteOffIn(order.storefront) ? SaleRemoval.writtenOff : SaleRemoval.none;
  }

  /// Whether the sale has used its attempts: it is shown to the seller as a sale that could not be sent.
  static bool hasFailed(PendingPosOrder order) => order.attempts >= maxAttempts;

  /// A sale that has failed is not replayed by every return of the connection; the seller decides.
  static bool isReplayedAutomatically(PendingPosOrder order) => !hasFailed(order);

  /// The sales the shop has to look at: those that could not be sent and those that have waited too long, whichever came first.
  static List<PendingPosOrder> needingAttentionAmong(List<PendingPosOrder> pending, {required DateTime now}) =>
      pending.where((PendingPosOrder order) => hasFailed(order) || isOverdue(order, now: now)).toList();

  static List<PendingPosOrder> failedAmong(List<PendingPosOrder> pending) => pending.where(hasFailed).toList();

  /// The queue with every failed sale given its attempts back, so that the next replay tries it again; the others are as they were.
  static List<PendingPosOrder> withFailedSalesReopened(List<PendingPosOrder> pending) => pending.map((PendingPosOrder order) => hasFailed(order) ? order.copyWith(attempts: 0) : order).toList();
}
