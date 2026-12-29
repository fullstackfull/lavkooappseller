import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stock_niche_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The stock of the shop: how many kinds of products there is enough of, little of and nothing of, and
/// under it the ones that run out, each in its bottle.
class StockOnTheShelfWidget extends StatelessWidget {
  const StockOnTheShelfWidget({super.key, required this.onOpenProducts});

  /// Goes to the whole list of the products.
  final VoidCallback? onOpenProducts;

  @override
  Widget build(BuildContext context) {
    final StockFigures? stock =
        context.select<ShopFiguresController, StockFigures?>(
            (ShopFiguresController figures) => figures.stock);
    final List<Product> runningOut =
        context.watch<ProductController>().stockOutProductList ??
            const <Product>[];
    final bool hasLevels = stock != null && stock.total > 0;
    if (!hasLevels && runningOut.isEmpty) return const SizedBox.shrink();

    void openRunningOut() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const StockOutProductScreen()));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('stock_of_the_shop', context)!,
            onViewAll: openRunningOut),
        if (hasLevels)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            child: LavkooLevelsWidget(parts: <LavkooLevelPart>[
              LavkooLevelPart(
                  level: LavkooLevel.plenty,
                  count: stock.plenty,
                  figure: stock.plenty.grouped,
                  name: getTranslated('stock_enough', context)!,
                  onTap: onOpenProducts),
              LavkooLevelPart(
                  level: LavkooLevel.low,
                  count: stock.low,
                  figure: stock.low.grouped,
                  name: getTranslated('stock_nearly_gone', context)!,
                  onTap: openRunningOut),
              LavkooLevelPart(
                  level: LavkooLevel.gone,
                  count: stock.soldOut,
                  figure: stock.soldOut.grouped,
                  name: getTranslated('stock_gone', context)!,
                  onTap: openRunningOut),
            ]),
          ),
        if (runningOut.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: <Widget>[
                for (final Product product in runningOut)
                  _OnTheShelf(product: product),
              ],
            ),
          ),
      ],
    );
  }
}

class _OnTheShelf extends StatelessWidget {
  const _OnTheShelf({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => LavkooStockNicheWidget(
        product: product.id ?? 0,
        left: product.currentStock ?? 0,
        limit: context.select<ShopController?, int>(
            (ShopController? shops) => shops?.shopModel?.reorderLevel ?? 0),
        name: product.name,
        brand: product.brand?.name,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(productModel: product))),
        onMore: () => ProductActionsWidget.open(context, product),
      );
}
