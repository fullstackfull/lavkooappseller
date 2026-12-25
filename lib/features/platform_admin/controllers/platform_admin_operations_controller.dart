import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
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

  @override
  void forget() => drop(order);
}
