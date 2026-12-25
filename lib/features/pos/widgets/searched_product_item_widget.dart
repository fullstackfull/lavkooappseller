import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/product_variation_selection_dialog_widget.dart';



class SearchedProductItemWidget extends StatelessWidget {
  final Product? product;
  const SearchedProductItemWidget({super.key, this.product});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final discount = ProductRowWidget.discountOf(product!);

    return Consumer<CartController>(
        builder: (context, cartController, _) {
          return InkWell(
            onTap: (){
              if(product!.currentStock! < 1 && product?.productType == "physical"){
                showCustomSnackBarWidget(getTranslated('stock_out', context), context, isToaster: true);
              }else{
                if(product!.variation!.isNotEmpty || product!.digitalProductFileTypes!.isNotEmpty){
                  showModalBottomSheet(context: context, isScrollControlled: true,
                    backgroundColor: Theme.of(context).primaryColor.withValues(alpha:0),
                    builder: (con) => CartBottomSheetWidget(product: product, callback: () {
                      showCustomSnackBarWidget(getTranslated('added_to_cart', context), context, isError: false);}));
                }else{
                  CartModel cartModel = CartModel(product!.unitPrice, product!.discount, 1, product!.tax,null,null,null,null, product, product!.taxModel);
                  cartController.addToCart(context, cartModel);
                }
              }
            },
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
              child: Row(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CustomImageWidget(image: '${product!.thumbnailFullUrl?.path}', width: 48, height: 48, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(product!.name!,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(fontSize: 14, color: palette.text),
                  ),
                  Text(PriceConverter.convertPrice(context, product!.unitPrice, discountType: discount.type, discount: discount.amount),
                    style: robotoBold.copyWith(fontSize: 14, color: palette.primary),
                  ),
                ])),
                Icon(Icons.add_circle, size: 28, color: palette.primary),
              ]),
            ),
          );
        }
    );
  }
}
