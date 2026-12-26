import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service_interface.dart';

/// The offers of the market in view, and the one that is open.
class PlatformAdminOffersController extends PlatformAdminPartController {
  PlatformAdminOffersController(
      {required super.session, required this.service});

  final PlatformAdminCommerceServiceInterface service;

  final PlatformAdminHeld<PlatformManagedPage<PlatformOffer>> offers =
      PlatformAdminHeld<PlatformManagedPage<PlatformOffer>>();
  final PlatformAdminHeld<PlatformOffer> offer =
      PlatformAdminHeld<PlatformOffer>();

  String _search = '';
  int _stoodDown = 0;

  String get search => _search;

  /// How many offers the last one switched on took the place of.
  int get stoodDown => _stoodDown;

  List<String> get locales =>
      PlatformJson.strings(offers.value?.meta['locales']);

  List<String> get kinds => PlatformJson.strings(offers.value?.meta['kinds']);

  MediaSpecification? get fits =>
      MediaSpecification.orNone(offers.value?.meta['guide']);

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<PlatformManagedPage<PlatformOffer>>(offers,
        of: session.market, force: force, ask: () => _ask(1));
  }

  Future<void> loadMore() => readMore<PlatformOffer>(offers, _ask);

  Future<PlatformAdminResult<PlatformManagedPage<PlatformOffer>>> _ask(
          int page) =>
      service.offers(market: session.market, page: page);

  Future<void> open(int offerId, {bool force = false}) {
    _search = '';
    _stoodDown = 0;
    return _readOffer(offerId, force: force);
  }

  /// Looks for products that can be put into the offer that is open.
  Future<void> find(int offerId, String typed) {
    _search = typed.trim();
    return _readOffer(offerId, force: true);
  }

  Future<void> _readOffer(int offerId, {required bool force}) =>
      read<PlatformOffer>(offer,
          of: '${session.market}/$offerId',
          force: force,
          ask: () => service.offer(
              market: session.market, offerId: offerId, search: _search));

  Future<bool> draft(PlatformOfferForm form) =>
      _written(() => service.draftOffer(market: session.market, form: form));

  Future<bool> change(PlatformOffer seen, PlatformOfferForm form) =>
      _written(() =>
          service.changeOffer(market: session.market, seen: seen, form: form));

  Future<bool> addOrRemove(int offerId, int productId,
          {required bool isAdded}) =>
      _written(() => service.addOrRemoveOfferProduct(
          market: session.market,
          offerId: offerId,
          productId: productId,
          isAdded: isAdded));

  Future<bool> switchIt(PlatformOffer seen) =>
      _written(() => service.switchOffer(market: session.market, seen: seen));

  /// Reads the offer again after somebody else changed it.
  Future<void> readAgain(int offerId) {
    forgetRefusal();
    return _readOffer(offerId, force: true);
  }

  Future<bool> _written(
      Future<PlatformAdminResult<PlatformOffer>> Function() act) async {
    final PlatformOffer? written = await write<PlatformOffer>(act);
    if (written == null) return false;

    _stoodDown = written.stoodDown;
    if (offer.value?.id == written.id) {
      await _readOffer(written.id, force: true);
    }
    await load(force: true);
    return true;
  }

  @override
  void forget() {
    drop(offers);
    drop(offer);
  }
}
