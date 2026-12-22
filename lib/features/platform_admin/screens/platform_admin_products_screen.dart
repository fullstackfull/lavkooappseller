import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_product_tile.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// One market's live products and their stock, shortest first: the list behind
/// the stock figures on its card.
///
/// It is the orders and returns screens with other rows, and with one thing left
/// out: this answer carries NO window, so [PlatformAdminMarketDrilldown] is given
/// none and says only when the stock was read. Stock is the state of the shelf
/// now, and a drill-down that named days would answer a question nobody asked.
class PlatformAdminProductsScreen extends StatelessWidget {
  const PlatformAdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        return PlatformAdminMarketDrilldown(
          controller: controller,
          place: PlatformAlertPlace.products,
          failure: controller.productsFailure,
          hasList: controller.hasProductList,
          needOneMarket: controller.productsNeedOneMarket,
          onLoad: controller.loadProducts,
          onLoadMore: controller.loadMoreProducts,
          haveMore: controller.productsHaveMore,
          loadingMore: controller.isLoadingMoreProducts,
          window: null,
          generatedAt: controller.productsGeneratedAt,
          chooseOneMarket:
              getTranslated('platform_admin_products_one_market', context)!,
          nothingHere: getTranslated('platform_admin_no_products', context)!,
          rows: <Widget>[
            for (final PlatformProductModel product in controller.products)
              Padding(
                padding:
                    const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                child: PlatformProductTile(product: product),
              ),
          ],
        );
      },
    );
  }
}
