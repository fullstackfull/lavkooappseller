import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_staff_panel.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_seller_tile.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One market's shops, the largest holding first: who sells here, and who may
/// work here.
///
/// It is the stock screen with shops for rows, and it carries no window for the
/// same reason. What it adds is a panel above the rows for the two answers that
/// are the market's and not a shop's: the platform's own catalogue, which is not
/// a seventh shop, and the counts of who holds this market, which are about
/// people. Everything in that panel says whether it is recorded before it shows
/// a figure.
class PlatformAdminSellersScreen extends StatelessWidget {
  const PlatformAdminSellersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final int? inHouseProducts = controller.inHouseProducts;
        final PlatformEmployeeScope? employees = controller.marketEmployees;
        final PlatformShopPrincipalScope? shopPrincipals =
            controller.marketShopPrincipals;

        return PlatformAdminMarketDrilldown(
          controller: controller,
          place: PlatformAlertPlace.sellers,
          failure: controller.sellersFailure,
          hasList: controller.hasSellerList,
          needOneMarket: controller.sellersNeedOneMarket,
          onLoad: controller.loadSellers,
          onLoadMore: controller.loadMoreSellers,
          haveMore: controller.sellersHaveMore,
          loadingMore: controller.isLoadingMoreSellers,
          window: null,
          generatedAt: controller.sellersGeneratedAt,
          // Nothing of the market is drawn before the server has answered: an
          // empty panel would be figures nobody gave.
          header: inHouseProducts == null ||
                  employees == null ||
                  shopPrincipals == null
              ? null
              : PlatformMarketStaffPanel(
                  inHouseProducts: inHouseProducts,
                  employees: employees,
                  shopPrincipals: shopPrincipals,
                ),
          chooseOneMarket:
              getTranslated('platform_admin_sellers_one_market', context)!,
          nothingHere: getTranslated('platform_admin_no_sellers', context)!,
          emptyScene: LavkooScene.door,
          rows: <Widget>[
            for (final PlatformSellerModel seller in controller.sellers)
              Padding(
                padding:
                    const EdgeInsets.only(bottom: 24),
                child: PlatformSellerTile(seller: seller),
              ),
          ],
        );
      },
    );
  }
}
