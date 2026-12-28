import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';

import '../../../localization/app_localization.dart';

class CartBottomSheetWidget extends StatefulWidget {
  final Product? product;
  final Function? callback;
  const CartBottomSheetWidget(
      {super.key, required this.product, this.callback});

  @override
  CartBottomSheetWidgetState createState() => CartBottomSheetWidgetState();
}

class CartBottomSheetWidgetState extends State<CartBottomSheetWidget> {
  Future<void> route(bool isRoute, String message) async {
    if (isRoute) {
      showCustomSnackBarWidget(message, context, isError: false);
      Navigator.pop(context);
    } else {
      Navigator.pop(context);
      showCustomSnackBarWidget(message, context);
    }
  }

  int qty = 0;
  bool isNotSetQty = true;

  @override
  void initState() {
    Provider.of<ProductController>(context, listen: false)
        .initData(widget.product!, widget.product!.minimumOrderQty, context);
    Provider.of<ProductController>(context, listen: false)
        .initDigitalVariationIndex();
    Provider.of<ProductController>(context, listen: false)
        .updateQuantity(true, isUpdate: false);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<CartController>(builder: (ctx, cartController, child) {
          return Consumer<ProductController>(
            builder: (ctx, productProvider, child) {
              List<String> variationFileType = [];
              List<List<String>> extentions = [];
              String? variantKey;

              Variation? variationModel;
              String? variantName = widget.product!.colors!.isNotEmpty ? widget.product!.colors![productProvider.variantIndex!].name : null;
              List<String> variationList = [];
              for (int index = 0; index < widget.product!.choiceOptions!.length; index++) {
                variationList.add(widget.product!.choiceOptions![index].options![productProvider.variationIndex![index]].trim());
              }
              String variationType = '';
              if (variantName != null) {
                variationType = variantName;
                for (var variation in variationList) {
                  variationType = '$variationType-$variation';
                }
              } else {
                bool isFirst = true;
                for (var variation in variationList) {
                  if (isFirst) {
                    variationType = '$variationType$variation';
                    isFirst = false;
                  } else {
                    variationType = '$variationType-$variation';
                  }
                }
              }

              if (widget.product?.digitalProductExtensions != null) {
                widget.product?.digitalProductExtensions?.keys.forEach((key) {
                  variationFileType.add(key);
                  extentions.add(widget.product?.digitalProductExtensions?[key]);
                });
              }

              double? price = widget.product!.unitPrice;
              int? stock = widget.product!.currentStock;
              variationType = variationType.replaceAll(' ', '');
              for (Variation variation in widget.product!.variation!) {
                if (variation.type == variationType) {
                  price = variation.price;
                  variationModel = variation;
                  stock = variation.qty;
                  break;
                }
              }

              if (variationFileType.isNotEmpty && extentions.isNotEmpty) {
                variantKey = '${variationFileType[productProvider.digitalVariationIndex!]}-${extentions[productProvider.digitalVariationIndex!][productProvider.digitalVariationSubindex!]}';
                for (int i = 0; i < widget.product!.digitalVariation!.length; i++) {
                  if (widget.product!.digitalVariation?[i].variantKey == variantKey) {
                    price = double.tryParse(widget.product!.digitalVariation![i].price.toString());
                  }
                }
              }

              int isUpdate = getIsExistInCart(cartController.currentCartModel,
                  widget.product!, variationType, variantKey);

              if (isUpdate != -1 && productProvider.isUpdateQuantity) {
                productProvider.setQuantity(cartController.currentCartModel?.cart?[isUpdate].quantity ?? 1, isUpdate: false);
                productProvider.updateQuantity(false, isUpdate: false);
                isNotSetQty = false;
              } else if (productProvider.isUpdateQuantity) {
                // print('---Inside-Else----');
                // productProvider.setQuantity(1, isUpdate: false);
                // productProvider.updateQuantity(true, isUpdate : false);
                // isNotSetQty = false;
              }

              double priceWithDiscount = PriceConverter.convertWithDiscount(context, price,
                  widget.product?.clearanceSale != null ? widget.product!.clearanceSale!.discountAmount : widget.product!.discount,
                  widget.product?.clearanceSale != null ? widget.product!.clearanceSale!.discountType : widget.product!.discountType)!;
              double priceWithQuantity = priceWithDiscount * productProvider.quantity!;

              String ratting = ProductHelper.getApprovedReviewAverage(widget.product!.reviews).toString();

              final ({double? amount, String? type, bool isClearance}) discount = ProductRowWidget.discountOf(widget.product!);
              final double rating = double.parse(ratting);

              return Material(
                color: palette.background,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(LavkooShape.glass))),
                clipBehavior: Clip.antiAlias,
                child: LavkooSheetWidget(
                  title: getTranslated(isUpdate != -1 ? 'update_cart' : 'add_to_cart', context)!,
                  actions: [
                    CustomButtonWidget(
                      btnTxt: getTranslated(
                          stock! < widget.product!.minimumOrderQty! && widget.product!.productType == "physical"
                              ? 'out_of_stock'
                              : isUpdate != -1 ? 'update_cart' : 'add_to_cart',
                          context),
                          onTap: stock < widget.product!.minimumOrderQty! &&
                                  widget.product!.productType == "physical"
                              ? null
                              : () {
                                  double? digitalVariantPrice =
                                      variantKey != null ? price : null;
                                  if (stock! >=
                                          widget.product!.minimumOrderQty! ||
                                      widget.product!.productType ==
                                          "digital") {
                                    CartModel cart = CartModel(
                                        widget.product!.unitPrice,
                                        widget.product!.discount,
                                        productProvider.quantity ?? 1,
                                        widget.product!.tax,
                                        variationModel?.type,
                                        variationModel,
                                        variantKey,
                                        digitalVariantPrice,
                                        widget.product,
                                        widget.product!.taxModel);
                                    Provider.of<CartController>(context,
                                            listen: false)
                                        .addToCart(context, cart,
                                            updateToCart: isUpdate != -1);
                                    Navigator.pop(context);
                                  }
                                }                    ),
                  ],
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    LavkooCardWidget(child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(LavkooShape.inner),
                        child: CustomImageWidget(image: '${widget.product!.thumbnailFullUrl?.path}', width: 84, height: 84, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(widget.product!.name ?? '',
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: robotoMedium.copyWith(fontSize: 15, height: 1.4, color: palette.text),
                        ),
                        if (rating > 0) Row(children: [
                          Icon(Icons.star_rounded, color: palette.accent, size: 16),
                          const SizedBox(width: 4),
                          Text('${rating.toStringAsFixed(1)} (${widget.product?.reviewsCount ?? '0'})',
                            style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          Text(PriceConverter.convertPrice(context, price, discountType: discount.type, discount: discount.amount),
                            style: robotoBold.copyWith(fontSize: 18, color: palette.primary),
                          ),
                          if ((discount.amount ?? 0) > 0) ...[
                            Text(PriceConverter.convertPrice(context, price),
                              style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText, decoration: TextDecoration.lineThrough),
                            ),
                            LavkooPillWidget(
                              text: PriceConverter.percentageCalculation(context, price, discount.amount, discount.type),
                              color: palette.warning,
                              about: getTranslated('discount', context),
                            ),
                          ],
                        ]),
                      ])),
                    ])),

                    if (widget.product!.productType == 'physical') ...[
                      if (widget.product!.colors!.isNotEmpty) LavkooFilterPartWidget(
                        title: getTranslated('color', context)!,
                        children: [
                          for (int index = 0; index < widget.product!.colors!.length; index++) _ColourDot(
                            colour: Color(int.parse('0xff${widget.product!.colors![index].code!.substring(1, 7)}')),
                            name: widget.product!.colors![index].name ?? '',
                            isChosen: productProvider.variantIndex == index,
                            onTap: () => Provider.of<ProductController>(context, listen: false).setCartVariantIndex(widget.product!.minimumOrderQty, index, context),
                          ),
                        ],
                      ),
                      for (int index = 0; index < widget.product!.choiceOptions!.length; index++) LavkooFilterPartWidget(
                        title: '${widget.product!.choiceOptions![index].title?.toCapitalized()}',
                        children: [
                          for (int i = 0; i < widget.product!.choiceOptions![index].options!.length; i++) ChoiceChip(
                            label: Text(widget.product!.choiceOptions![index].options![i].trim()),
                            selected: productProvider.variationIndex![index] == i,
                            onSelected: (_) => Provider.of<ProductController>(context, listen: false).setCartVariationIndex(widget.product!.minimumOrderQty, index, i, context),
                          ),
                        ],
                      ),
                    ],

                    // Digital Product Variation
                    for (int index = 0; index < variationFileType.length; index++) LavkooFilterPartWidget(
                      title: variationFileType[index][0].toUpperCase() + variationFileType[index].substring(1),
                      children: [
                        for (int i = 0; i < extentions[index].length; i++) ChoiceChip(
                          label: Text(extentions[index][i].trim()),
                          selected: productProvider.digitalVariationIndex == index && productProvider.digitalVariationSubindex == i,
                          onSelected: (_) => Provider.of<ProductController>(context, listen: false).setDigitalVariationIndex(widget.product!.minimumOrderQty, index, i, context),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: Text(getTranslated('quantity', context)!,
                        style: robotoBold.copyWith(fontSize: 15, color: palette.text),
                      )),
                      QuantityButton(
                        disable: productProvider.quantity == 1,
                        isIncrement: false,
                        quantity: productProvider.quantity,
                        stock: stock,
                        minimumOrderQuantity: 1,
                        digitalProduct: widget.product!.productType == "digital",
                      ),
                      SizedBox(width: 48, child: Text((productProvider.quantity).toString(),
                        textAlign: TextAlign.center,
                        style: robotoBold.copyWith(fontSize: 17, color: palette.text),
                      )),
                      QuantityButton(
                        isIncrement: true,
                        quantity: productProvider.quantity,
                        stock: stock,
                        minimumOrderQuantity: 1,
                        digitalProduct: widget.product!.productType == "digital",
                      ),
                    ]),
                    const SizedBox(height: 8),
                    LavkooFactWidget(name: getTranslated('total_price', context)!, value: PriceConverter.convertPrice(context, priceWithQuantity), isStrong: true),
                  ]),
                ),
              );
            },
          );
        });
  }

  int getIsExistInCart(TemporaryCartListModel? currentCartModel,
      Product product, String variantKey, String? digitalVariantKey) {
    int index = -1;

    for (int i = 0; i < (currentCartModel?.cart?.length ?? 0); i++) {
      if (currentCartModel?.cart![i].product!.id == product.id &&
          (variantKey == '' && digitalVariantKey == null)) {
        index = i;
        return i;
      } else if (currentCartModel?.cart![i].product!.id == product.id &&
          (variantKey != '' || digitalVariantKey != null)) {
        String cartVariantKey = getVariantKey(currentCartModel!.cart![i]);

        if (cartVariantKey == variantKey ||
            cartVariantKey == digitalVariantKey) {
          index = i;
          return index;
        }
      }
    }

    return index;
  }

  String getVariantKey(CartModel cartModel) {
    String variantKey = '';

    if (cartModel.variant != null && cartModel.variant != '') {
      return cartModel.variant!;
    } else if (cartModel.varientKey != null && cartModel.varientKey != '') {
      return cartModel.varientKey!;
    }
    return variantKey;
  }
}

class _ColourDot extends StatelessWidget {
  const _ColourDot({required this.colour, required this.name, required this.isChosen, required this.onTap});

  final Color colour;
  final String name;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      selected: isChosen,
      label: name,
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 48, height: 48,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(width: isChosen ? 2.5 : 1, color: isChosen ? palette.primary : palette.border),
            ),
            child: DecoratedBox(decoration: BoxDecoration(
              color: colour,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            )),
          ),
        ),
      ),
    );
  }
}

class QuantityButton extends StatelessWidget {
  final bool isIncrement;
  final int? quantity;
  final int? stock;
  final int? minimumOrderQuantity;
  final bool digitalProduct;
  final bool disable;

  const QuantityButton({
    super.key,
    required this.isIncrement,
    required this.quantity,
    required this.stock,
    required this.minimumOrderQuantity,
    required this.digitalProduct,
    this.disable = false,
  });

  @override
  Widget build(BuildContext context) {
    return LavkooIconButtonWidget(
      icon: isIncrement ? Icons.add_rounded : Icons.remove_rounded,
      label: getTranslated(isIncrement ? 'increase' : 'decrease', context)!,
      onTap: disable
          ? null
          : () {
              if (!isIncrement && quantity! > 1) {
                if (quantity! > minimumOrderQuantity!) {
                  Provider.of<ProductController>(context, listen: false).setQuantity(quantity! - 1);
                }
              } else if (isIncrement && quantity! < stock! || digitalProduct) {
                Provider.of<ProductController>(context, listen: false).setQuantity(quantity! + 1);
              }
            },
    );
  }
}
