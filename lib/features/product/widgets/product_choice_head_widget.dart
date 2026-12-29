import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The product of which one kind is to be taken: its picture, its name, its stars and from where to where it costs.
class ProductChoiceHeadWidget extends StatelessWidget {
  const ProductChoiceHeadWidget(
      {super.key, required this.product, required this.rating});

  final Product product;
  final double rating;

  @override
  Widget build(BuildContext context) {
    final ({double? end, double? start}) range =
        ProductHelper.getProductPriceRange(product);
    final ProductPrice from =
        ProductPrice.of(context, product, unitPrice: range.start);
    final double? dearest = range.end;

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      LavkooPhotoWidget(
        url: product.thumbnailFullUrl?.path ?? '',
        width: 92,
        height: 108,
        corners: const BorderRadius.vertical(
            top: Radius.circular(46), bottom: Radius.circular(18)),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 4),
            LavkooProductNameWidget(
                name: product.name,
                brand: product.brand?.name,
                maxLines: 3,
                style: LavkooType.words(16, FontWeight.w700)),
            if (rating > 0) ...<Widget>[
              const SizedBox(height: 6),
              LavkooStarsWidget(rating: rating),
            ],
            const SizedBox(height: 8),
            LavkooPriceWidget(
                now: dearest == null || dearest == range.start
                    ? from.now
                    : '${from.now} – ${ProductPrice.of(context, product, unitPrice: dearest).now}',
                before: dearest == null || dearest == range.start
                    ? from.before
                    : null,
                off: from.off,
                size: 20),
          ],
        ),
      ),
    ]);
  }
}
