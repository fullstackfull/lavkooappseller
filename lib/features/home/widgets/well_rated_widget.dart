import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_view_screen.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the customers of the shop rate highest, as photographs that are drawn past.
class WellRatedWidget extends StatelessWidget {
  const WellRatedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Product>? products =
        context.watch<ProductController>().mostPopularProductList;
    if (products == null || products.isEmpty) return const SizedBox.shrink();

    return Column(children: <Widget>[
      LavkooSectionTitleWidget(
        title: getTranslated('most_popular_products', context)!,
        onViewAll: products.length > 4
            ? () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const ProductListScreen(
                    isPopular: true, title: 'most_popular_products')))
            : null,
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: <Widget>[
            for (final Product product in products) _Rated(product: product),
          ],
        ),
      ),
    ]);
  }
}

class _Rated extends StatelessWidget {
  const _Rated({required this.product});

  final Product product;

  static const double _width = 148;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double rating =
        double.tryParse('${product.rating?.firstOrNull?.average}') ?? 0;

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(productModel: product))),
        child: SizedBox(
          width: _width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooPhotoWidget(
                  url: product.thumbnailFullUrl?.path ?? '',
                  width: _width,
                  height: _width),
              const SizedBox(height: 9),
              if (rating > 0)
                Row(children: <Widget>[
                  Icon(Icons.star_rounded,
                      size: 15, color: palette.accentBright),
                  const SizedBox(width: 5),
                  Text(rating.toStringAsFixed(1),
                      style: LavkooType.figure(14,
                          weight: 600, color: palette.text)),
                  const SizedBox(width: 5),
                  Text('(${product.reviewsCount ?? 0})',
                      style: LavkooType.figure(13,
                          weight: 450, color: palette.mutedText)),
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
}
