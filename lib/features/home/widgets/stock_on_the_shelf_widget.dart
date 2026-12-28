import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
                  figure: '${stock.plenty}',
                  name: getTranslated('stock_enough', context)!,
                  onTap: onOpenProducts),
              LavkooLevelPart(
                  level: LavkooLevel.low,
                  count: stock.low,
                  figure: '${stock.low}',
                  name: getTranslated('stock_nearly_gone', context)!,
                  onTap: openRunningOut),
              LavkooLevelPart(
                  level: LavkooLevel.gone,
                  count: stock.soldOut,
                  figure: '${stock.soldOut}',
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

  static const double _width = 112;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int left = product.currentStock ?? 0;
    final int limit = context.select<ShopController?, int>(
        (ShopController? shops) => shops?.shopModel?.reorderLevel ?? 0);

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(productModel: product))),
        child: SizedBox(
          width: _width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooNicheWidget(
                width: _width,
                glow: palette.accent,
                child: LavkooBottleWidget(
                  bottle: LavkooBottle.ofProduct(product.id ?? 0),
                  level: _levelOf(left, limit),
                  state: left > 0 ? LavkooLevel.low : LavkooLevel.gone,
                ),
              ),
              const SizedBox(height: 8),
              Row(children: <Widget>[
                LavkooFigureText('$left', size: 20, color: palette.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                      getTranslated(
                          left > 0 ? 'left_in_stock' : 'stock_gone_one',
                          context)!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LavkooType.small.copyWith(color: palette.warning)),
                ),
              ]),
              LavkooProductNameWidget(
                  name: product.name,
                  brand: product.brand?.name,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
            ],
          ),
        ),
      ),
    );
  }

  /// At the limit the shop has set, a bottle is a quarter full.
  static double _levelOf(int left, int limit) =>
      left <= 0 ? 0 : (left / ((limit > 0 ? limit : left) * 4)).clamp(.06, 1);
}
