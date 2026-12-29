import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_commerce_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service_interface.dart';

class PlatformAdminCommerceService
    implements PlatformAdminCommerceServiceInterface {
  /// The most the API gives a page of any of these lists.
  static const int perPage = 50;

  final PlatformAdminCommerceRepositoryInterface repository;
  final Future<PlatformPickedPicture?> Function() choosePicture;

  final DateTime Function() now;

  const PlatformAdminCommerceService(
      {required this.repository,
      required this.choosePicture,
      this.now = DateTime.now});

  @override
  Future<PlatformAdminResult<PlatformTrends>> trends(
          {required String market, int? windowDays}) =>
      repository.trends(
        market: market,
        from: windowDays == null
            ? null
            : PlatformWindows.firstDay(days: windowDays, today: now()),
      );

  @override
  Future<PlatformAdminResult<PlatformProductFigures>> figures(
          {required int productId}) =>
      repository.figures(productId: productId);

  @override
  Future<PlatformAdminResult<PlatformProductFigures>> setPrice(
          {required PlatformProductFigures seen,
          required PlatformProductPrice price}) =>
      repository.setPrice(productId: seen.id, body: <String, Object?>{
        ...price.toJson(),
        'seen': seen.asPrice.toJson()
      });

  @override
  Future<PlatformAdminResult<PlatformProductFigures>> setStock(
          {required int productId, required PlatformStockChange change}) =>
      repository.setStock(productId: productId, body: <String, Object?>{
        'stock': change.stock,
        'seen': change.seen,
        'reason': change.reason,
        if (change.note.trim().isNotEmpty) 'note': change.note.trim(),
        if (change.variant != null) 'variant': change.variant,
      });

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformOffer>>> offers(
          {required String market, required int page}) =>
      repository.offers(market: market, page: page, perPage: perPage);

  @override
  Future<PlatformAdminResult<PlatformOffer>> offer(
          {required String market, required int offerId, String search = ''}) =>
      repository.offer(
          market: market,
          offerId: offerId,
          search: search.trim().isEmpty ? null : search.trim());

  @override
  Future<PlatformAdminResult<PlatformOffer>> draftOffer(
          {required String market, required PlatformOfferForm form}) =>
      repository.writeOffer(
        market: market,
        fields: <String, String?>{'kind': form.kind, ..._fieldsOf(form)},
        picture: form.picture,
      );

  @override
  Future<PlatformAdminResult<PlatformOffer>> changeOffer(
          {required String market,
          required PlatformOffer seen,
          required PlatformOfferForm form}) =>
      repository.writeOffer(
        market: market,
        offerId: seen.id,
        fields: <String, String?>{'stamp': seen.stamp, ..._fieldsOf(form)},
        picture: form.picture,
      );

  @override
  Future<PlatformAdminResult<PlatformOffer>> addOrRemoveOfferProduct(
          {required String market,
          required int offerId,
          required int productId,
          required bool isAdded}) =>
      repository.writeOfferProducts(
          market: market,
          offerId: offerId,
          body: <String, Object?>{
            isAdded ? 'add' : 'remove': <int>[productId]
          });

  @override
  Future<PlatformAdminResult<PlatformOffer>> switchOffer(
          {required String market, required PlatformOffer seen}) =>
      repository.switchOffer(
          market: market,
          offerId: seen.id,
          stamp: seen.stamp,
          state: _otherStateOf(seen));

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformCoupon>>> coupons(
          {required String market, required int page, String? state}) =>
      repository.coupons(
          market: market, page: page, perPage: perPage, state: state);

  @override
  Future<PlatformAdminResult<PlatformCoupon>> changeCoupon(
          {required String market,
          required PlatformCoupon seen,
          required PlatformNewCoupon form}) =>
      repository.writeCoupon(
          market: market,
          couponId: seen.id,
          body: <String, Object?>{
            'stamp': seen.stamp,
            'title': form.title.trim(),
            'code': form.code.trim(),
            'discount_type': form.kind.name,
            'discount': form.discount.trim(),
            'min_purchase': form.leastBasket.trim(),
            if (form.kind == PlatformCouponKind.percentage)
              'max_discount': form.mostDiscount.trim(),
            'limit': form.limit.trim(),
            'start_date': _day(form.from),
            'expire_date': _day(form.until),
          });

  @override
  Future<PlatformAdminResult<PlatformCoupon>> switchCoupon(
          {required String market, required PlatformCoupon seen}) =>
      repository.switchCoupon(
          market: market,
          couponId: seen.id,
          stamp: seen.stamp,
          state: _otherStateOf(seen));

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformProductSet>>>
      productSets({required String market, required int page}) =>
          repository.productSets(market: market, page: page, perPage: perPage);

  @override
  Future<PlatformAdminResult<PlatformProductSet>> productSet(
          {required String market, required int setId}) =>
      repository.productSet(market: market, setId: setId);

  @override
  Future<PlatformAdminResult<PlatformProductSet>> writeProductSet(
          {required String market,
          required PlatformSetForm form,
          PlatformProductSet? seen}) =>
      repository.writeProductSet(
          market: market,
          setId: seen?.id,
          body: <String, Object?>{
            if (seen != null) 'stamp': seen.stamp,
            'name': form.name.trim(),
            'rules': <Map<String, Object?>>[
              for (final PlatformSetRule rule in form.rules) rule.toJson()
            ],
            'sort_by': form.sortBy,
          });

  @override
  Future<PlatformAdminResult<PlatformProductSet>> switchProductSet(
          {required String market, required PlatformProductSet seen}) =>
      repository.switchProductSet(
          market: market,
          setId: seen.id,
          stamp: seen.stamp,
          state: _otherStateOf(seen));

  @override
  Future<PlatformPickedPicture?> pickPicture() => choosePicture();

  static Map<String, String?> _fieldsOf(PlatformOfferForm form) =>
      <String, String?>{
        for (final MapEntry<String, String> word in form.words.entries)
          'words[${word.key}]':
              word.value.trim().isEmpty ? null : word.value.trim(),
        'start_date': _day(form.from),
        'end_date': _day(form.until),
      };

  static String _otherStateOf(PlatformSwitchable row) =>
      row.isOn ? PlatformSwitchable.draft : PlatformSwitchable.active;

  /// A day as the server writes one, in its own digits whatever language the page is in.
  static String _day(DateTime day) =>
      DateFormat('yyyy-MM-dd', 'en').format(day);
}
