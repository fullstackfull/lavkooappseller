import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_coupons_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_own_products_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_product_sets_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_promotions_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_trends_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_commerce_service_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_management_service_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_theme_service_interface.dart';

/// What the parts of the daily management are made of.
class PlatformAdminPartServices {
  final PlatformAdminManagementServiceInterface management;
  final PlatformAdminThemeServiceInterface themes;
  final PlatformAdminCommerceServiceInterface commerce;

  const PlatformAdminPartServices(
      {required this.management, required this.themes, required this.commerce});
}

/// The controllers of the daily management for one opening of the shell. Each is made when it is first asked for, so a
/// part nobody opens costs nothing.
class PlatformAdminParts {
  PlatformAdminParts({required this.session, required this.services});

  final PlatformAdminController session;
  final PlatformAdminPartServices services;

  final List<PlatformAdminPartController> _made =
      <PlatformAdminPartController>[];

  late final PlatformAdminOwnProductsController ownProducts = _keep(
      PlatformAdminOwnProductsController(
          session: session, service: services.management));
  late final PlatformAdminBannersController banners = _keep(
      PlatformAdminBannersController(
          session: session, service: services.management));
  late final PlatformAdminCouponDraftsController couponDrafts = _keep(
      PlatformAdminCouponDraftsController(
          session: session, service: services.management));
  late final PlatformAdminCampaignDraftsController campaignDrafts = _keep(
      PlatformAdminCampaignDraftsController(
          session: session, service: services.management));
  late final PlatformAdminReadinessController readiness = _keep(
      PlatformAdminReadinessController(
          session: session, service: services.management));
  late final PlatformAdminOperationsController operations = _keep(
      PlatformAdminOperationsController(
          session: session, service: services.management));
  late final PlatformAdminThemesController themes = _keep(
      PlatformAdminThemesController(
          session: session, service: services.themes));

  late final PlatformAdminTrendsController trends = _keep(
      PlatformAdminTrendsController(
          session: session, service: services.commerce));
  late final PlatformAdminFiguresController figures = _keep(
      PlatformAdminFiguresController(
          session: session, service: services.commerce));
  late final PlatformAdminOffersController offers = _keep(
      PlatformAdminOffersController(
          session: session, service: services.commerce));
  late final PlatformAdminCouponsController coupons = _keep(
      PlatformAdminCouponsController(
          session: session, service: services.commerce));
  late final PlatformAdminProductSetsController productSets = _keep(
      PlatformAdminProductSetsController(
          session: session, service: services.commerce));

  T _keep<T extends PlatformAdminPartController>(T part) {
    _made.add(part);
    return part;
  }

  /// Drops what every part holds, for a phone that was put away for longer than the shell keeps anything.
  void forget() {
    for (final PlatformAdminPartController part in _made) {
      part.forget();
    }
  }

  void dispose() {
    for (final PlatformAdminPartController part in _made) {
      part.dispose();
    }
  }
}
