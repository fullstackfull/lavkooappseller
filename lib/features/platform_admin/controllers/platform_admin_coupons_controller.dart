import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service_interface.dart';

/// The platform's coupons of the market in view, on and off.
class PlatformAdminCouponsController extends PlatformAdminPartController {
  PlatformAdminCouponsController(
      {required super.session, required this.service});

  final PlatformAdminCommerceServiceInterface service;

  final PlatformAdminHeld<PlatformManagedPage<PlatformCoupon>> coupons =
      PlatformAdminHeld<PlatformManagedPage<PlatformCoupon>>();

  String? _state;

  String? get state => _state;

  PlatformCoupon? couponOf(int couponId) => coupons.value?.rows
      .where((PlatformCoupon coupon) => coupon.id == couponId)
      .firstOrNull;

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<PlatformManagedPage<PlatformCoupon>>(coupons,
        of: '${session.market}/$_state', force: force, ask: () => _ask(1));
  }

  Future<void> loadMore() => readMore<PlatformCoupon>(coupons, _ask);

  Future<PlatformAdminResult<PlatformManagedPage<PlatformCoupon>>> _ask(
          int page) =>
      service.coupons(market: session.market, page: page, state: _state);

  void show({String? state}) {
    if (_state == state) return;

    _state = state;
    load();
  }

  Future<bool> change(PlatformCoupon seen, PlatformNewCoupon form) =>
      _written(() =>
          service.changeCoupon(market: session.market, seen: seen, form: form));

  Future<bool> switchIt(PlatformCoupon seen) =>
      _written(() => service.switchCoupon(market: session.market, seen: seen));

  /// Reads the list again after somebody else changed a coupon of it.
  Future<void> readAgain() {
    forgetRefusal();
    return load(force: true);
  }

  Future<bool> _written(
      Future<PlatformAdminResult<PlatformCoupon>> Function() act) async {
    if (await write<PlatformCoupon>(act) == null) return false;

    await load(force: true);
    return true;
  }

  @override
  void forget() => drop(coupons);
}
