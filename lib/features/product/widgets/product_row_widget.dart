import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One product of a list: its picture and name, what it sells for, how much of it is left and whether
/// it was let into the shop.
class ProductRowWidget extends StatelessWidget {
  const ProductRowWidget({super.key, required this.product, this.onStock});

  final Product product;

  /// Puts more of it in the shop. Where it is given, the button for it stands on the row.
  final VoidCallback? onStock;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        robotoRegular.copyWith(fontSize: 13, color: palette.mutedText);
    final ({double? amount, String? type, bool isClearance}) discount =
        discountOf(product);
    final int variations = product.variation?.length ?? 0;

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 4, 12),
      corner: 20,
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => ProductDetailsScreen(productModel: product))),
      child: Row(children: <Widget>[
        Stack(children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.square(
              dimension: 68,
              child: CustomImageWidget(
                  image: '${product.thumbnailFullUrl?.path}',
                  fit: BoxFit.cover),
            ),
          ),
          if (discount.isClearance)
            PositionedDirectional(
              top: 0,
              start: 0,
              child: Image.asset(Images.clearanceDiscountIcon,
                  height: 24, width: 24),
            ),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(product.name ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(
                        fontSize: 14.5, height: 1.35, color: palette.text)),
                const SizedBox(height: 4),
                Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                          PriceConverter.convertPrice(
                              context, product.unitPrice,
                              discountType: discount.type,
                              discount: discount.amount),
                          style: robotoBold.copyWith(
                              fontSize: 15.5, color: palette.primary)),
                      if ((discount.amount ?? 0) > 0)
                        Text(
                            PriceConverter.convertPrice(
                                context, product.unitPrice),
                            style: quiet.copyWith(
                                fontSize: 12.5,
                                decoration: TextDecoration.lineThrough)),
                    ]),
                const SizedBox(height: 6),
                Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _stock(context, palette, quiet),
                      if (product.requestStatus != 1)
                        LavkooPillWidget(
                            text: getTranslated(
                                product.requestStatus == 0
                                    ? 'new_request'
                                    : 'denied',
                                context)!,
                            color: product.requestStatus == 0
                                ? palette.warning
                                : palette.error)
                      else if (onStock == null)
                        LavkooPillWidget(
                            text: getTranslated('approved', context)!,
                            color: palette.success),
                      if (variations > 0)
                        Text(
                            '$variations ${getTranslated('variation', context)}',
                            style: quiet),
                    ]),
              ]),
        ),
        if (onStock != null)
          IconButton(
            tooltip: getTranslated('update_stock', context),
            onPressed: onStock,
            icon: Icon(Icons.add_box_outlined, color: palette.primary),
          ),
        IconButton(
          tooltip: getTranslated('more', context),
          onPressed: () =>
              ProductActionsWidget.open(context, product, onStock: onStock),
          icon: Icon(Icons.more_vert_rounded, color: palette.mutedText),
        ),
      ]),
    );
  }

  /// What is taken off its price: a clearance sale comes before its own discount.
  static ({double? amount, String? type, bool isClearance}) discountOf(
      Product product) {
    final ClearanceSale? sale = product.clearanceSale;
    return (sale?.discountAmount ?? 0) > 0
        ? (
            amount: sale!.discountAmount?.toDouble(),
            type: sale.discountType,
            isClearance: true
          )
        : (
            amount: product.discount,
            type: product.discountType,
            isClearance: false
          );
  }

  Widget _stock(BuildContext context, LavkooPalette palette, TextStyle quiet) {
    if (product.productType == 'digital') {
      return Text(getTranslated('digital', context)!, style: quiet);
    }
    final int left = product.currentStock ?? 0;
    if (left <= 0) {
      return LavkooPillWidget(
          text: getTranslated('stock_out', context)!, color: palette.warning);
    }
    return onStock == null
        ? Text('$left ${getTranslated('in_stock', context)}', style: quiet)
        : LavkooPillWidget(
            text: '$left ${getTranslated('in_stock', context)}',
            color: palette.warning);
  }
}
