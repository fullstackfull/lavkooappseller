import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A product on its way into the sale or in it: its photograph, its name, how many of it are left, and
/// what it costs now beside what it cost before.
class SaleProductWidget extends StatelessWidget {
  const SaleProductWidget({
    super.key,
    required this.product,
    required this.price,
    this.oldPrice,
    this.beside,
    this.under = const <Widget>[],
  });

  final Product? product;
  final String price;
  final String? oldPrice;

  /// At the end of the row, across from the name.
  final Widget? beside;

  /// What the page itself says about it, under the prices.
  final List<Widget> under;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      LavkooPhotoWidget.arched(url: product?.thumbnailFullUrl?.path ?? ''),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: LavkooProductNameWidget(
                          name: product?.name, brand: product?.brand?.name),
                    ),
                    if (beside != null) beside!,
                  ]),
              _Facts(product: product),
              const SizedBox(height: 6),
              Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    LavkooFigureText(price,
                        size: 20, weight: 400, color: palette.text),
                    if (oldPrice != null)
                      Text(oldPrice!,
                          style: LavkooType.struck(13.5, palette.mutedText)),
                  ]),
              ...under,
            ]),
      ),
    ]);
  }
}

/// Where it belongs and how many of it lie in the store.
class _Facts extends StatelessWidget {
  const _Facts({required this.product});

  final Product? product;

  @override
  Widget build(BuildContext context) {
    final TextStyle style =
        LavkooType.note.copyWith(color: LavkooPalette.of(context).mutedText);
    final String? category = product?.category?.name;

    return Wrap(spacing: 14, children: <Widget>[
      if (category?.isNotEmpty ?? false) Text(category!, style: style),
      if (product?.productType == 'physical')
        Text(
            '${getTranslated('stock', context)}: ${product?.currentStock ?? 0}',
            style: style),
    ]);
  }
}
