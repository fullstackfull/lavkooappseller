import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_form_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_management_service_interface.dart';

/// The banners of the market in view.
class PlatformAdminBannersController extends PlatformAdminPartController {
  PlatformAdminBannersController(
      {required super.session, required this.service});

  final PlatformAdminManagementServiceInterface service;

  final PlatformAdminHeld<PlatformManagedPage<PlatformBannerModel>> banners =
      PlatformAdminHeld<PlatformManagedPage<PlatformBannerModel>>();

  /// Where a new banner can stand, as the server lists it.
  List<String> get places =>
      PlatformJson.strings(banners.value?.meta['places']);

  /// What fits a picture of a banner of this place: [field] is `picture` or `mobile_picture`.
  MediaSpecification? fits(String? place, {required String field}) =>
      MediaSpecification.orNone(PlatformJson.map(
          PlatformJson.map(banners.value?.meta['guides'])[place])[field]);

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<PlatformManagedPage<PlatformBannerModel>>(
      banners,
      of: session.market,
      force: force,
      ask: () => service.banners(market: session.market, page: 1),
    );
  }

  Future<void> loadMore() => readMore<PlatformBannerModel>(banners,
      (int page) => service.banners(market: session.market, page: page));

  Future<bool> draft(PlatformNewBanner banner) async {
    final PlatformBannerModel? made = await write<PlatformBannerModel>(
        () => service.draftBanner(market: session.market, banner: banner));
    return _readAgain(made != null);
  }

  Future<bool> writeWords(int bannerId,
      {required String title,
      required String subTitle,
      required String buttonText}) async {
    final PlatformBannerModel? written =
        await write<PlatformBannerModel>(() => service.writeBannerWords(
              market: session.market,
              bannerId: bannerId,
              title: title,
              subTitle: subTitle,
              buttonText: buttonText,
            ));
    return _readAgain(written != null);
  }

  Future<bool> replacePictures(int bannerId,
      {PlatformPickedPicture? picture,
      PlatformPickedPicture? mobilePicture}) async {
    final PlatformBannerModel? changed =
        await write<PlatformBannerModel>(() => service.replaceBannerPictures(
              market: session.market,
              bannerId: bannerId,
              picture: picture,
              mobilePicture: mobilePicture,
            ));
    return _readAgain(changed != null);
  }

  Future<bool> showOrHide(int bannerId, {required bool isShown}) async {
    final PlatformBannerModel? written = await write<PlatformBannerModel>(() =>
        service.showOrHideBanner(
            market: session.market, bannerId: bannerId, isShown: isShown));
    return _readAgain(written != null);
  }

  Future<bool> _readAgain(bool isDone) async {
    if (isDone) await load(force: true);
    return isDone;
  }

  @override
  void forget() => drop(banners);
}

/// The coupons of the market in view that are switched off.
class PlatformAdminCouponDraftsController extends PlatformAdminPartController {
  PlatformAdminCouponDraftsController(
      {required super.session, required this.service});

  final PlatformAdminManagementServiceInterface service;

  final PlatformAdminHeld<PlatformManagedPage<PlatformCouponDraft>> coupons =
      PlatformAdminHeld<PlatformManagedPage<PlatformCouponDraft>>();

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<PlatformManagedPage<PlatformCouponDraft>>(
      coupons,
      of: session.market,
      force: force,
      ask: () => service.couponDrafts(market: session.market, page: 1),
    );
  }

  Future<void> loadMore() => readMore<PlatformCouponDraft>(coupons,
      (int page) => service.couponDrafts(market: session.market, page: page));

  Future<bool> draft(PlatformNewCoupon coupon) async {
    final PlatformCouponDraft? made = await write<PlatformCouponDraft>(
        () => service.draftCoupon(market: session.market, coupon: coupon));
    if (made != null) await load(force: true);
    return made != null;
  }

  @override
  void forget() => drop(coupons);
}

/// The campaigns of the market in view that have not been started.
class PlatformAdminCampaignDraftsController
    extends PlatformAdminPartController {
  PlatformAdminCampaignDraftsController(
      {required super.session, required this.service});

  final PlatformAdminManagementServiceInterface service;

  final PlatformAdminHeld<PlatformManagedPage<PlatformCampaignDraft>>
      campaigns =
      PlatformAdminHeld<PlatformManagedPage<PlatformCampaignDraft>>();

  /// The pages a campaign can be about, as the server lists them.
  List<String> get pages =>
      PlatformJson.strings(campaigns.value?.meta['pages']);

  Future<void> load({bool force = false}) async {
    if (needsOneMarket) return;

    await read<PlatformManagedPage<PlatformCampaignDraft>>(
      campaigns,
      of: session.market,
      force: force,
      ask: () => service.campaignDrafts(market: session.market, page: 1),
    );
  }

  Future<void> loadMore() => readMore<PlatformCampaignDraft>(campaigns,
      (int page) => service.campaignDrafts(market: session.market, page: page));

  Future<bool> draft(PlatformNewCampaign campaign) async {
    final PlatformCampaignDraft? made = await write<PlatformCampaignDraft>(() =>
        service.draftCampaign(market: session.market, campaign: campaign));
    if (made != null) await load(force: true);
    return made != null;
  }

  @override
  void forget() => drop(campaigns);
}
