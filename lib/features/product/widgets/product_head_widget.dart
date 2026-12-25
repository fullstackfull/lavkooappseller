import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A product in a list that works on it: its picture and name, where it belongs, and what it is sold
/// for.
class ProductHeadWidget extends StatelessWidget {
  const ProductHeadWidget({
    super.key,
    required this.product,
    required this.price,
    this.oldPrice,
    this.note,
    this.beside,
    this.underPrice,
  });

  final Product? product;
  final String price;

  /// What it cost before, when it is sold for less.
  final String? oldPrice;

  /// In place of where it belongs, such as the size that was ordered.
  final String? note;

  /// At the end of the row, across from the name.
  final Widget? beside;

  /// At the end of the line of the price.
  final Widget? underPrice;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isPhysical = product?.productType == 'physical';
    final List<(String, String?)> facts = <(String, String?)>[
      (getTranslated('category', context)!, product?.category?.name),
      if (isPhysical) ...<(String, String?)>[
        (getTranslated('brand', context)!, product?.brand?.name),
        (getTranslated('stock', context)!, '${product?.currentStock ?? 0}'),
      ],
    ];
    final String about = note ??
        <String>[
          for (final (String name, String? value) in facts)
            if (value?.isNotEmpty ?? false) '$name: $value',
        ].join('  ·  ');

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CustomImageWidget(
            image: product?.thumbnailFullUrl?.path ?? '',
            width: 56,
            height: 56,
            fit: BoxFit.cover),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(product?.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(
                      fontSize: 14.5, height: 1.4, color: palette.text)),
              if (about.isNotEmpty)
                Text(
                  about,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(
                      fontSize: 12.5, height: 1.5, color: palette.mutedText),
                ),
              const SizedBox(height: 4),
              Row(children: <Widget>[
                Flexible(
                  child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(price,
                            style: robotoBold.copyWith(
                                fontSize: 15, color: palette.primary)),
                        if (oldPrice != null)
                          Text(oldPrice!,
                              style: robotoRegular.copyWith(
                                  fontSize: 13,
                                  color: palette.mutedText,
                                  decoration: TextDecoration.lineThrough)),
                      ]),
                ),
                if (underPrice != null) ...<Widget>[
                  const SizedBox(width: 8),
                  underPrice!,
                ],
              ]),
            ]),
      ),
      if (beside != null) beside!,
    ]);
  }
}
