import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_settling_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_management_service_interface.dart';

/// What a market still lacks before it is sold in. It is only read.
class PlatformAdminReadinessController extends PlatformAdminPartController {
  PlatformAdminReadinessController(
      {required super.session, required this.service});

  final PlatformAdminManagementServiceInterface service;

  final PlatformAdminHeld<List<PlatformReadinessRequirement>> requirements =
      PlatformAdminHeld<List<PlatformReadinessRequirement>>();

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<List<PlatformReadinessRequirement>>(
      requirements,
      of: session.market,
      force: force,
      ask: () => service.marketReadiness(market: session.market),
    );
  }

  @override
  void forget() => drop(requirements);
}

/// The step an order is moved on by, and a support issue that is closed or opened again: the acts that belong to a row
/// of a list the shell already has.
class PlatformAdminOperationsController extends PlatformAdminPartController {
  PlatformAdminOperationsController(
      {required super.session, required this.service});

  final PlatformAdminManagementServiceInterface service;

  final PlatformAdminHeld<PlatformOrderStep> order =
      PlatformAdminHeld<PlatformOrderStep>();

  Future<void> openOrder(int orderId) => read<PlatformOrderStep>(
        order,
        of: '$orderId',
        force: true,
        ask: () => service.orderStep(orderId: orderId),
      );

  Future<bool> moveOrder(PlatformOrderStep from, String to) async {
    final PlatformOrderStep? moved = await write<PlatformOrderStep>(
        () => service.moveOrder(order: from, to: to));
    if (moved == null) return false;

    keep<PlatformOrderStep>(order, moved);
    await session.loadOrders(force: true);
    return true;
  }

  Future<bool> openOrCloseSupportIssue(int issueId,
      {required bool isOpen}) async {
    final bool isDone = await write<bool>(() => service.openOrCloseSupportIssue(
            issueId: issueId, isOpen: isOpen)) ??
        false;
    if (isDone) await session.loadSupportIssues(force: true);
    return isDone;
  }

  final PlatformAdminHeld<PlatformOrderEnding> ending =
      PlatformAdminHeld<PlatformOrderEnding>();
  final PlatformAdminHeld<PlatformOrderRider> rider =
      PlatformAdminHeld<PlatformOrderRider>();
  final PlatformAdminHeld<PlatformOfflinePayment> payment =
      PlatformAdminHeld<PlatformOfflinePayment>();
  final PlatformAdminHeld<PlatformConversation> conversation =
      PlatformAdminHeld<PlatformConversation>();

  Future<void> openEnding(int orderId, PlatformOrderEnd end) =>
      read<PlatformOrderEnding>(
        ending,
        of: '$orderId/${end.path}',
        force: true,
        ask: () => service.orderEnding(orderId: orderId, end: end),
      );

  Future<void> openRider(int orderId) => read<PlatformOrderRider>(
        rider,
        of: '$orderId',
        force: true,
        ask: () => service.orderRider(orderId: orderId),
      );

  Future<void> openPayment(int orderId) => read<PlatformOfflinePayment>(
        payment,
        of: '$orderId',
        force: true,
        ask: () => service.offlinePayment(orderId: orderId),
      );

  Future<void> openConversation(int issueId) => read<PlatformConversation>(
        conversation,
        of: '$issueId',
        force: true,
        ask: () => service.conversation(issueId: issueId),
      );

  Future<bool> endOrder(PlatformOrderEnding from, PlatformOrderEnd end) =>
      _settle<PlatformOrderEnding>(
          ending, () => service.endOrder(order: from, end: end));

  Future<bool> appointRider(PlatformOrderRider from, int riderId) =>
      _settle<PlatformOrderRider>(
          rider, () => service.appointRider(order: from, riderId: riderId));

  Future<bool> confirmPayment(PlatformOfflinePayment seen) =>
      _settle<PlatformOfflinePayment>(
          payment, () => service.confirmOfflinePayment(payment: seen));

  Future<bool> answerCustomer(PlatformConversation read, String text) async {
    final PlatformConversation? answered = await write<PlatformConversation>(
        () => service.answerCustomer(conversation: read, text: text));
    if (answered == null) return false;

    keep<PlatformConversation>(conversation, answered);
    await session.loadSupportIssues(force: true);
    return true;
  }

  /// Does something to one order and reads the list anew, where it now stands somewhere else.
  Future<bool> _settle<T>(PlatformAdminHeld<T> held,
      Future<PlatformAdminResult<T>> Function() act) async {
    final T? settled = await write<T>(act);
    if (settled == null) return false;

    keep<T>(held, settled);
    await session.loadOrders(force: true);
    return true;
  }

  @override
  void forget() => <PlatformAdminHeld<Object?>>[
        order,
        ending,
        rider,
        payment,
        conversation
      ].forEach(drop);
}
