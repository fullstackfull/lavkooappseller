import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_cut.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_rating_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One picture of the wall, with the average of its reviews in the corner that is cut out for it.
class RatedProductWidget extends StatelessWidget {
  const RatedProductWidget(
      {super.key, required this.product, this.isFirst = false});

  final Product product;

  /// The one that is rated highest has the whole width.
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ProductPrice price = ProductPrice.of(context, product);
    final double rating = ProductRatingWidget.of(product);
    final int reviews = product.reviewsCount ?? 0;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(children: <Widget>[
            LavkooPaneWidget(
              cut: LavkooCut(
                  corner: AlignmentDirectional.bottomEnd,
                  button: isFirst ? 84 : 58),
              isClipped: true,
              padding: EdgeInsets.zero,
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => ProductDetailsScreen(productModel: product))),
              child: AspectRatio(
                aspectRatio: isFirst ? 1.5 : .92,
                child: LavkooPhotoWidget(
                    url: product.thumbnailFullUrl?.path ?? '',
                    width: double.infinity,
                    height: double.infinity,
                    corners: BorderRadius.zero,
                    label: product.name),
              ),
            ),
            if (rating > 0)
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: SizedBox.square(
                  dimension: isFirst ? 84 : 58,
                  child: Center(
                    child: LavkooFigureText(rating.toStringAsFixed(1),
                        size: isFirst ? 44 : 27, color: palette.warning),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 12),
          if (rating > 0)
            Wrap(
              spacing: 8,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                LavkooStarsWidget(rating: rating, size: isFirst ? 18 : 13),
                Text(Counted.reviews.inWords(context, reviews),
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
              ],
            ),
          const SizedBox(height: 4),
          LavkooProductNameWidget(
              name: product.name,
              brand: product.brand?.name,
              maxLines: 4,
              style: (isFirst ? LavkooType.title : LavkooType.label)
                  .copyWith(height: 1.42, color: palette.text)),
          const SizedBox(height: 5),
          LavkooPriceWidget(
              now: price.now,
              before: price.before,
              off: price.off,
              size: isFirst ? 17 : 15,
              isInLine: isFirst),
        ],
      ),
    );
  }
}
