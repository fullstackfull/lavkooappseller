import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_rating_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A product behind the podium: its place, what it costs, how many were sold, and a bar as long as its part of what the
/// first one sold.
class SoldProductRowWidget extends StatelessWidget {
  const SoldProductRowWidget({
    super.key,
    required this.product,
    required this.place,
    required this.most,
  });

  final Product product;
  final int place;

  /// How many were sold of the first.
  final int most;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ProductPrice price = ProductPrice.of(context, product);
    final int sold = product.totalQtySold ?? 0;

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(productModel: product))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 34,
                  child: LavkooFigureText('$place',
                      size: 20, color: palette.mutedText),
                ),
                LavkooPhotoWidget.arched(
                    url: product.thumbnailFullUrl?.path ?? ''),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: <Widget>[
                      LavkooProductNameWidget(
                          name: product.name,
                          brand: product.brand?.name,
                          maxLines: 4),
                      LavkooPriceWidget(
                          now: price.now,
                          before: price.before,
                          off: price.off,
                          size: 15,
                          isInLine: true),
                      ProductRatingWidget(product: product),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    LavkooFigureText(sold.grouped,
                        size: 24, color: palette.text),
                    Text(getTranslated('sold', context)!,
                        style: LavkooType.small
                            .copyWith(color: palette.mutedText)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            _Part(part: most <= 0 ? 0 : (sold / most).clamp(0, 1).toDouble()),
          ]),
        ),
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({required this.part});

  final double part;

  static const double _height = 6;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      height: _height,
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
          color: palette.fill, borderRadius: BorderRadius.circular(_height)),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: part),
        duration: LavkooMotion.isReducedByDevice(context)
            ? Duration.zero
            : LavkooMotion.grow,
        curve: LavkooMotion.curve,
        builder: (BuildContext context, double drawn, _) =>
            FractionallySizedBox(
          widthFactor: drawn,
          child: DecoratedBox(
            decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(_height)),
            child: const SizedBox(height: _height),
          ),
        ),
      ),
    );
  }
}
