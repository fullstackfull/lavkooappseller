import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service_interface.dart';

/// The price and the stock of the product that is open. What is shown is always the server's last answer.
class PlatformAdminFiguresController extends PlatformAdminPartController {
  PlatformAdminFiguresController(
      {required super.session, required this.service});

  final PlatformAdminCommerceServiceInterface service;

  final PlatformAdminHeld<PlatformProductFigures> figures =
      PlatformAdminHeld<PlatformProductFigures>();

  Future<void> open(int productId, {bool force = false}) =>
      read<PlatformProductFigures>(figures,
          of: '$productId',
          force: force,
          ask: () => service.figures(productId: productId));

  Future<bool> setPrice(
          PlatformProductFigures seen, PlatformProductPrice price) =>
      _written(() => service.setPrice(seen: seen, price: price));

  Future<bool> setStock(int productId, PlatformStockChange change) =>
      _written(() => service.setStock(productId: productId, change: change));

  /// Reads the figures again after somebody else changed them.
  Future<void> readAgain(int productId) {
    forgetRefusal();
    return open(productId, force: true);
  }

  Future<bool> _written(
      Future<PlatformAdminResult<PlatformProductFigures>> Function()
          act) async {
    final PlatformProductFigures? written =
        await write<PlatformProductFigures>(act);
    if (written != null) keep<PlatformProductFigures>(figures, written);

    return written != null;
  }

  @override
  void forget() => drop(figures);
}
