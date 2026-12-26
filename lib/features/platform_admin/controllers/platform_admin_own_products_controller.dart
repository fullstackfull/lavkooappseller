import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_management_service_interface.dart';

/// The platform's own products of the market in view, and the one that is open.
class PlatformAdminOwnProductsController extends PlatformAdminPartController {
  PlatformAdminOwnProductsController(
      {required super.session, required this.service});

  final PlatformAdminManagementServiceInterface service;

  final PlatformAdminHeld<PlatformManagedPage<PlatformOwnProduct>> products =
      PlatformAdminHeld<PlatformManagedPage<PlatformOwnProduct>>();
  final PlatformAdminHeld<PlatformOwnProduct> product =
      PlatformAdminHeld<PlatformOwnProduct>();

  String? _state;
  String _search = '';

  String? get state => _state;
  String get search => _search;

  List<String> get locales =>
      PlatformJson.strings(products.value?.meta['locales']);

  List<PlatformProductCategory> get categories =>
      PlatformProductCategory.listFrom(products.value?.meta['categories']);

  /// What fits a picture of a product.
  MediaSpecification? get fits =>
      MediaSpecification.orNone(products.value?.meta['guide']);

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<PlatformManagedPage<PlatformOwnProduct>>(
      products,
      of: '${session.market}/$_state/$_search',
      force: force,
      ask: () => _ask(1),
    );
  }

  Future<void> loadMore() => readMore<PlatformOwnProduct>(products, _ask);

  Future<PlatformAdminResult<PlatformManagedPage<PlatformOwnProduct>>> _ask(
          int page) =>
      service.ownProducts(
          market: session.market, page: page, state: _state, search: _search);

  void show({String? state}) {
    if (_state == state) return;

    _state = state;
    load();
  }

  void find(String typed) {
    if (_search == typed.trim()) return;

    _search = typed.trim();
    load();
  }

  Future<void> open(int productId, {bool force = false}) =>
      read<PlatformOwnProduct>(
        product,
        of: '$productId',
        force: force,
        ask: () => service.ownProduct(productId: productId),
      );

  Future<bool> draft(PlatformNewProduct typed) => _written(
      () => service.draftProduct(market: session.market, product: typed));

  Future<bool> writeWords(int productId, PlatformProductWords words) =>
      _written(
          () => service.writeProductWords(productId: productId, words: words));

  Future<bool> writeDetails(
          PlatformOwnProduct seen, PlatformProductDetails details) =>
      _written(() => service.writeProductDetails(
          productId: seen.id, seen: seen.details!, details: details));

  Future<bool> addPicture(int productId,
          {required bool isMain, required PlatformPickedPicture picture}) =>
      _written(() => service.addProductPicture(
          productId: productId, isMain: isMain, picture: picture));

  Future<bool> showOrHide(int productId, {required bool isVisible}) =>
      _written(() => service.showOrHideProduct(
          productId: productId, isVisible: isVisible));

  Future<bool> _written(
      Future<PlatformAdminResult<PlatformOwnProduct>> Function() act) async {
    final PlatformOwnProduct? written = await write<PlatformOwnProduct>(act);
    if (written == null) return false;

    if (product.value?.id == written.id) {
      keep<PlatformOwnProduct>(product, written);
    }
    await load(force: true);
    return true;
  }

  @override
  void forget() {
    drop(products);
    drop(product);
  }
}
