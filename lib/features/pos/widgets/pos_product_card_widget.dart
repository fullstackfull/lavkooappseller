import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_row_widget.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/product_variation_selection_dialog_widget.dart';

/// A product at the till: what it is, what it costs and how many of it are in the cart. A tap anywhere
/// on it puts one more in, or asks which kind of it.
class POSProductWidget extends StatelessWidget {
  final int? index;
  final Product productModel;
  const POSProductWidget({super.key, required this.productModel, this.index});

  bool get _hasKinds => productModel.variation!.isNotEmpty || productModel.digitalProductFileTypes!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer2<ProductController, CartController>(
      builder: (context, productController, cartController, _) {
        int quantity = 0;
        for (final CartModel line in cartController.currentCartModel?.cart ?? <CartModel>[]) {
          if (line.product!.id == productModel.id) {
            quantity = line.quantity ?? 0;
            productController.setCartQuantity(quantity, index!);
          }
        }

        final discount = ProductRowWidget.discountOf(productModel);
        final bool isOut = (productModel.currentStock ?? 0) <= 0;

        return LavkooCardWidget(
          corner: 20,
          padding: EdgeInsets.zero,
          borderColor: quantity > 0 ? palette.primary : null,
          onTap: () => _add(context, cartController),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: Stack(fit: StackFit.expand, children: [
              Opacity(
                opacity: isOut ? .45 : 1,
                child: CustomImageWidget(image: '${productModel.thumbnailFullUrl?.path}', fit: BoxFit.cover),
              ),
              if (discount.isClearance) PositionedDirectional(
                top: 8, start: 8,
                child: Image.asset(Images.clearanceDiscountIcon, height: 24, width: 24),
              ),
              if (isOut || productModel.productType != 'physical') PositionedDirectional(
                top: 8, end: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(LavkooShape.button)),
                  child: LavkooPillWidget(
                    text: getTranslated(isOut ? 'stock_out' : productModel.productType, context) ?? '',
                    color: isOut ? palette.error : palette.primary,
                    about: isOut ? null : getTranslated('product_type', context),
                  ),
                ),
              ),
            ])),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 6, 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Text(productModel.name ?? '',
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(fontSize: 13.5, color: palette.text),
                  ),
                ),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(
                      PriceConverter.convertPrice(context, productModel.unitPrice, discountType: discount.type, discount: discount.amount),
                      style: robotoBold.copyWith(fontSize: 15, color: palette.primary),
                    )),
                    if ((discount.amount ?? 0) > 0) Text(
                      PriceConverter.convertPrice(context, productModel.unitPrice),
                      maxLines: 1,
                      style: robotoRegular.copyWith(fontSize: 12, height: 1.1, color: palette.mutedText, decoration: TextDecoration.lineThrough),
                    ),
                  ])),
                  if (quantity > 0 && !_hasKinds) IconButton(
                    tooltip: getTranslated('decrease', context),
                    visualDensity: VisualDensity.compact,
                    onPressed: quantity > 1 ? () => cartController.addToCart(context, _line(), decreaseQuantity: true) : null,
                    icon: Icon(Icons.remove_circle_outline, size: 26, color: quantity > 1 ? palette.primary : palette.border),
                  ),
                  if (quantity > 0) Text('$quantity', style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
                  IconButton(
                    tooltip: getTranslated('add', context),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _add(context, cartController),
                    icon: Icon(Icons.add_circle, size: 30, color: isOut ? palette.border : palette.primary),
                  ),
                ]),
              ]),
            ),
          ]),
        );
      },
    );
  }

  CartModel _line() => CartModel(productModel.unitPrice, productModel.discount, 1, productModel.tax, null, null, null, null, productModel, productModel.taxModel);

  void _add(BuildContext context, CartController cartController) {
    if (_hasKinds || (productModel.productType == 'digital' && productModel.digitalProductExtensions != null)) {
      showModalBottomSheet(
        context: context, isScrollControlled: true,
        backgroundColor: Theme.of(context).primaryColor.withValues(alpha:0),
        builder: (con) => CartBottomSheetWidget(product: productModel)
      );
    } else if ((productModel.currentStock ?? 0) >= 1) {
      cartController.addToCart(context, _line());
    } else {
      showCustomSnackBarWidget(getTranslated('out_of_stock', context), context, isToaster: true, sanckBarType : SnackBarType.warning);
    }
  }
}
