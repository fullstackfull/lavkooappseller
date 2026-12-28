import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spark_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/top_selling_product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_view_screen.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What sold most this month, each with its photograph, its days as a small line and what it brought.
/// Where the server does not know the month, what sold most of all time stands here and how often.
class BestSellersWidget extends StatelessWidget {
  const BestSellersWidget({super.key});

  static const int _shown = 5;

  @override
  Widget build(BuildContext context) {
    final ShopFiguresController figures =
        context.watch<ShopFiguresController>();
    final bool isMonthKnown = !figures.wasRead || figures.lately != null;
    final List<Widget> sellers = isMonthKnown
        ? <Widget>[
            for (final BestSeller seller
                in figures.over(FiguresOver.month)?.bestSellers ??
                    const <BestSeller>[])
              _Seller(seller: seller),
          ]
        : <Widget>[
            for (final Product product in _ofAllTime(context))
              _SellerOfAllTime(product: product),
          ];
    if (sellers.isEmpty) return const SizedBox.shrink();

    return Column(children: <Widget>[
      LavkooSectionTitleWidget(
        title: isMonthKnown
            ? getTranslated('best_sellers_of_the_month', context)!
            : getTranslated('top_selling_products', context)!,
        onViewAll: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) =>
                const ProductListScreen(title: 'top_selling_products'))),
      ),
      LavkooCardWidget(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(children: <Widget>[
          for (final (int index, Widget seller)
              in sellers.take(_shown).indexed) ...<Widget>[
            if (index > 0) const Divider(height: 1, indent: 86, endIndent: 16),
            seller,
          ],
        ]),
      ),
    ]);
  }

  static Iterable<Product> _ofAllTime(BuildContext context) =>
      (context.watch<ProductController>().topSellingProductModel?.products ??
              const <Products>[])
          .map((Products sold) => sold.product)
          .nonNulls;
}

class _SellerOfAllTime extends StatelessWidget {
  const _SellerOfAllTime({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => LavkooProductRowWidget(
        url: product.thumbnailFullUrl?.path ?? '',
        name: product.name,
        brand: product.brand?.name,
        figure: '${product.totalQtySold ?? 0}',
        underFigure: Text(getTranslated('sold', context)!,
            style: LavkooType.note
                .copyWith(color: LavkooPalette.of(context).mutedText)),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(productModel: product))),
      );
}

class _Seller extends StatefulWidget {
  const _Seller({required this.seller});

  final BestSeller seller;

  @override
  State<_Seller> createState() => _SellerState();
}

class _SellerState extends State<_Seller> {
  static const int _soon = 30;

  bool _isOpening = false;

  /// The page of a product is drawn from the whole product, which is read first.
  Future<void> _open() async {
    if (_isOpening) return;
    setState(() => _isOpening = true);
    final ProductDetailsController details =
        context.read<ProductDetailsController>();
    await details.getProductDetails(widget.seller.id);
    if (!mounted) return;

    setState(() => _isOpening = false);
    if (details.productDetails?.id != widget.seller.id) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            ProductDetailsScreen(productModel: details.productDetails)));
  }

  /// Said only where the stock will not last long: that is what needs a hand.
  String? get _stock {
    final int? days = widget.seller.daysTheStockLasts;
    if (days == null || days > _soon) return null;

    return days == 0
        ? getTranslated('stock_gone_one', context)
        : getTranslated('stock_lasts', context)!
            .replaceFirst('{days}', Counted.days.inWords(context, days));
  }

  @override
  Widget build(BuildContext context) {
    final BestSeller seller = widget.seller;

    return LavkooProductRowWidget(
      url: seller.image,
      name: seller.name,
      note: getTranslated('units_sold', context)!
          .replaceFirst('{count}', '${seller.units}'),
      warning: _stock,
      figure: seller.amount,
      underFigure: ExcludeSemantics(
        child: LavkooSparkWidget(
            values: seller.series,
            isBars: true,
            width: 72,
            height: 20,
            color: LavkooPalette.of(context).successMark),
      ),
      isOpening: _isOpening,
      onTap: _open,
    );
  }
}
