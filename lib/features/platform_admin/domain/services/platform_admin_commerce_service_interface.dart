import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';

/// Sales over time, prices, stock, offers, coupons and sets of products (F-048). Every change carries what the person was looking at.
abstract class PlatformAdminCommerceServiceInterface {
  /// The days of the overview's window, one by one. Null asks for the window the server chooses.
  Future<PlatformAdminResult<PlatformTrends>> trends(
      {required String market, int? windowDays});

  Future<PlatformAdminResult<PlatformProductFigures>> figures(
      {required int productId});

  Future<PlatformAdminResult<PlatformProductFigures>> setPrice(
      {required PlatformProductFigures seen,
      required PlatformProductPrice price});

  Future<PlatformAdminResult<PlatformProductFigures>> setStock(
      {required int productId, required PlatformStockChange change});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformOffer>>> offers(
      {required String market, required int page});

  Future<PlatformAdminResult<PlatformOffer>> offer(
      {required String market, required int offerId, String search = ''});

  Future<PlatformAdminResult<PlatformOffer>> draftOffer(
      {required String market, required PlatformOfferForm form});

  Future<PlatformAdminResult<PlatformOffer>> changeOffer(
      {required String market,
      required PlatformOffer seen,
      required PlatformOfferForm form});

  Future<PlatformAdminResult<PlatformOffer>> addOrRemoveOfferProduct(
      {required String market,
      required int offerId,
      required int productId,
      required bool isAdded});

  Future<PlatformAdminResult<PlatformOffer>> switchOffer(
      {required String market, required PlatformOffer seen});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformCoupon>>> coupons(
      {required String market, required int page, String? state});

  Future<PlatformAdminResult<PlatformCoupon>> changeCoupon(
      {required String market,
      required PlatformCoupon seen,
      required PlatformNewCoupon form});

  Future<PlatformAdminResult<PlatformCoupon>> switchCoupon(
      {required String market, required PlatformCoupon seen});

  Future<PlatformAdminResult<PlatformManagedPage<PlatformProductSet>>>
      productSets({required String market, required int page});

  Future<PlatformAdminResult<PlatformProductSet>> productSet(
      {required String market, required int setId});

  /// A new set where [seen] is null.
  Future<PlatformAdminResult<PlatformProductSet>> writeProductSet(
      {required String market,
      required PlatformSetForm form,
      PlatformProductSet? seen});

  Future<PlatformAdminResult<PlatformProductSet>> switchProductSet(
      {required String market, required PlatformProductSet seen});

  /// A picture out of the phone's gallery, or null where none was chosen.
  Future<PlatformPickedPicture?> pickPicture();
}
