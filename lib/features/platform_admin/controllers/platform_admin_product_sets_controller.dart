import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service_interface.dart';

/// The sets of products a section of a theme can be filled from, and the one that is open, with its products in the market in view.
class PlatformAdminProductSetsController extends PlatformAdminPartController {
  PlatformAdminProductSetsController(
      {required super.session, required this.service});

  final PlatformAdminCommerceServiceInterface service;

  final PlatformAdminHeld<PlatformManagedPage<PlatformProductSet>> sets =
      PlatformAdminHeld<PlatformManagedPage<PlatformProductSet>>();
  final PlatformAdminHeld<PlatformProductSet> set =
      PlatformAdminHeld<PlatformProductSet>();

  List<PlatformSetField> get fields =>
      PlatformSetField.listFrom(sets.value?.meta['fields']);

  List<String> get sorts => PlatformJson.strings(sets.value?.meta['sorts']);

  /// The names a rule about a category or a brand chooses from, by the key of the field.
  /// What a rule about [field] is chosen from, and nothing where its value is a figure.
  List<PlatformProductCategory> namesFor(String field) =>
      PlatformProductCategory.listFrom(sets.value?.meta[switch (field) {
        'brand' => 'brands',
        'category' => 'categories',
        _ => null,
      }]);

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<PlatformManagedPage<PlatformProductSet>>(sets,
        of: session.market, force: force, ask: () => _ask(1));
  }

  Future<void> loadMore() => readMore<PlatformProductSet>(sets, _ask);

  Future<PlatformAdminResult<PlatformManagedPage<PlatformProductSet>>> _ask(
          int page) =>
      service.productSets(market: session.market, page: page);

  Future<void> open(int setId, {bool force = false}) =>
      read<PlatformProductSet>(set,
          of: '${session.market}/$setId',
          force: force,
          ask: () => service.productSet(market: session.market, setId: setId));

  Future<bool> save(PlatformSetForm form, {PlatformProductSet? seen}) =>
      _written(() => service.writeProductSet(
          market: session.market, form: form, seen: seen));

  Future<bool> switchIt(PlatformProductSet seen) => _written(
      () => service.switchProductSet(market: session.market, seen: seen));

  /// Reads the set again after somebody else changed it.
  Future<void> readAgain(int setId) {
    forgetRefusal();
    return open(setId, force: true);
  }

  Future<bool> _written(
      Future<PlatformAdminResult<PlatformProductSet>> Function() act) async {
    final PlatformProductSet? written = await write<PlatformProductSet>(act);
    if (written == null) return false;

    if (set.value?.id == written.id) await open(written.id, force: true);
    await load(force: true);
    return true;
  }

  @override
  void forget() {
    drop(sets);
    drop(set);
  }
}
