import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the buyers of a product give it on the average, and how many of them did. Nothing where nobody has.
class ProductRatingWidget extends StatelessWidget {
  const ProductRatingWidget({super.key, required this.product, this.size = 14});

  final Product product;

  /// Of the figure; the star and the number of reviews go by it.
  final double size;

  static double of(Product product) =>
      double.tryParse('${product.rating?.firstOrNull?.average}') ?? 0;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double rating = of(product);
    if (rating <= 0) return const SizedBox.shrink();
    final String average = rating.toStringAsFixed(1);

    return Semantics(
      label: '$average / 5, ${product.reviewsCount ?? 0} '
          '${getTranslated('reviews', context)}',
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Icon(Icons.star_rounded, size: size + 2, color: palette.accentBright),
        SizedBox(width: size * .3),
        Text(average,
            style: LavkooType.figure(size, weight: 600, color: palette.text)),
        SizedBox(width: size * .3),
        Text('(${product.reviewsCount ?? 0})',
            style: LavkooType.figure(size * .92,
                weight: 450, color: palette.mutedText)),
      ]),
    );
  }
}
