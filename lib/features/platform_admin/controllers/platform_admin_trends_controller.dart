import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service_interface.dart';

/// The orders and the sales of the market in view, day by day over the overview's window.
class PlatformAdminTrendsController extends PlatformAdminPartController {
  PlatformAdminTrendsController(
      {required super.session, required this.service});

  final PlatformAdminCommerceServiceInterface service;
  final PlatformAdminHeld<PlatformTrends> _held =
      PlatformAdminHeld<PlatformTrends>();
  bool _isUnknownToTheServer = false;

  String get _inView => '${session.market}/${session.windowDays}';

  /// What was answered for the market and the window in view, and for no other.
  PlatformTrends? get trends => _held.isOf(asked(_inView)) ? _held.value : null;

  /// Whether an answer may still come. A server that does not know the route is not asked twice.
  bool get isAwaited =>
      !_isUnknownToTheServer &&
      (!_held.isOf(asked(_inView)) || (_held.isLoading && _held.value == null));

  Future<void> load({bool force = false}) async {
    if (_isUnknownToTheServer) return;

    await read<PlatformTrends>(_held,
        of: _inView,
        force: force,
        ask: () => service.trends(
            market: session.market, windowDays: session.windowDays));
    if (_held.failure?.kind == PlatformAdminFailureKind.notAvailable) {
      _isUnknownToTheServer = true;
      tell();
    }
  }

  @override
  void forget() => drop(_held);
}
