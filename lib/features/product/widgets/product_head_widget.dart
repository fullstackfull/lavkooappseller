import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
  });

  final Product? product;
  final String price;

  /// What it cost before, when it is sold for less.
  final String? oldPrice;

  /// In place of where it belongs, such as the size that was ordered.
  final String? note;

  /// At the end of the row, across from the name.
  final Widget? beside;

  @override
  Widget build(BuildContext context) {
    final String about = note ?? _about(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      LavkooPhotoWidget.arched(url: product?.thumbnailFullUrl?.path ?? ''),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooProductNameWidget(
                  name: product?.name, brand: product?.brand?.name),
              if (about.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(about,
                      style: LavkooType.note.copyWith(
                          color: LavkooPalette.of(context).mutedText)),
                ),
              const SizedBox(height: 8),
              LavkooPriceWidget(now: price, before: oldPrice, isInLine: true),
            ]),
      ),
      if (beside != null) beside!,
    ]);
  }

  String _about(BuildContext context) => listed(context, <String?>[
        product?.category?.name,
        if (product?.productType == 'physical')
          '${getTranslated('stock', context)}: ${product?.currentStock ?? 0}',
      ]);
}
