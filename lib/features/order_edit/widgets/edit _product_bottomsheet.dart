import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_directionality_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_loader_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_cart_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import '../../../localization/app_localization.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

class EditProductCartBottomSheetWidget extends StatefulWidget {
  final Product? product;
  final int? orderId;
  const EditProductCartBottomSheetWidget({super.key, required this.product, this.orderId});

  @override
  EditProductCartBottomSheetWidgetState createState() => EditProductCartBottomSheetWidgetState();
}

class EditProductCartBottomSheetWidgetState extends State<EditProductCartBottomSheetWidget> {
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
     Provider.of<OrderEditController>(context, listen: false).initData(widget.product!,widget.product!.minimumOrderQty, context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    ({double? end, double? start})? priceRange = ProductHelper.getProductPriceRange(widget.product);
    double? startingPrice = priceRange.start;
    double? endingPrice = priceRange.end;

    return Consumer<OrderEditController>(
      builder: (ctx, productProvider, child) {
        String? colorWiseSelectedImage = '';

        String? variantName = widget.product!.colors!.isNotEmpty ? widget.product!.colors![productProvider.variantIndex!].name : null;
        List<String> variationList = [];
        for(int index=0; index < widget.product!.choiceOptions!.length; index++) {
          variationList.add(widget.product!.choiceOptions![index].options![productProvider.variationIndex![index]].trim());
        }
        String variationType = '';
        if(variantName != null) {
          variationType = variantName;
          for (var variation in variationList) {
            variationType = '$variationType-$variation';
          }
        }else {
          bool isFirst = true;
          for (var variation in variationList) {
            if(isFirst) {
              variationType = '$variationType$variation';
              isFirst = false;
            }else {
              variationType = '$variationType-$variation';
            }
          }
        }

        double? price = widget.product!.unitPrice;
        int? stock = widget.product!.currentStock;
        variationType = variationType.replaceAll(' ', '');
        for(Variation variation in widget.product!.variation!) {
          if(variation.type == variationType) {
            price = variation.price;
            stock = variation.qty;
            break;
          }
        }

        int isUpdate = getIsExistInCart(productProvider.cartList, widget.product!, variationType);

        if(isUpdate != -1 && productProvider.isUpdateQuantity) {
          productProvider.setQuantity(isUpdate, productProvider.cartList[isUpdate].quantity ?? 1, isUpdate: false);
          productProvider.updateQuantity(false, isUpdate : false);
          isNotSetQty = false;
        }

        double priceWithDiscount = PriceConverter.convertWithDiscount(context, price,
            widget.product?.clearanceSale != null ?
            widget.product!.clearanceSale!.discountAmount :
            widget.product!.discount,

            widget.product?.clearanceSale != null ?
            widget.product!.clearanceSale!.discountType :
            widget.product!.discountType
        )!;

        double priceWithQuantity = priceWithDiscount * productProvider.quantity!;

        String ratting = ProductHelper.getApprovedReviewAverage(widget.product!.reviews).toString();

        if(widget.product != null && widget.product!.colorImagesFullUrl != null && widget.product!.colorImagesFullUrl!.isNotEmpty){
          for(int i=0; i< widget.product!.colorImagesFullUrl!.length; i++){
            if(widget.product!.colorImagesFullUrl![i].color == '${widget.product!.colors?[productProvider.variantIndex??0].code?.substring(1, 7)}'){
              colorWiseSelectedImage = widget.product!.colorImagesFullUrl![i].imageName?.path;
            }
          }
        }

        final LavkooPalette palette = LavkooPalette.of(context);
        final bool isDigital = widget.product!.productType == "digital";
        final bool isOut = stock! < widget.product!.minimumOrderQty! && widget.product!.productType == "physical";
        final bool isOnClearance = (widget.product?.clearanceSale?.discountAmount ?? 0) > 0;
        final bool isDiscounted = (widget.product?.discount ?? 0) > 0 || isOnClearance;

        return LavkooSheetWidget(
          title: widget.product!.name ?? '',
          actions: [
            FilledButton(
              onPressed: isOut ? null : () {
                if(stock! >= widget.product!.minimumOrderQty! || isDigital) {
                  _put(productProvider, price, variationType);
                }
              },
              child: Text(getTranslated(isOut ? 'out_of_stock' : isUpdate != -1 ? 'update_quantity' : 'add_to_order', context)!),
            ),
          ],
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(LavkooShape.inner),
                child: CustomImageWidget(
                  width: 88, height: 88, fit: BoxFit.cover,
                  image: (widget.product!.colors != null && widget.product!.colors!.isNotEmpty &&
                      widget.product!.imagesFullUrl != null && widget.product!.imagesFullUrl!.isNotEmpty) ?
                  '$colorWiseSelectedImage':
                  '${widget.product!.thumbnailFullUrl?.path}',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CustomDirectionalityWidget(
                    child: Text('${startingPrice != null ? PriceConverter.convertPrice(
                      context, startingPrice,
                      discount: isOnClearance
                          ? widget.product?.clearanceSale?.discountAmount
                          : widget.product?.discount,
                      discountType: isOnClearance
                          ? widget.product?.clearanceSale?.discountType
                          : widget.product?.discountType,
                    ):''}' '${endingPrice !=null ? ' - ${PriceConverter.convertPrice(
                      context, endingPrice,
                      discount: isOnClearance
                          ? widget.product?.clearanceSale?.discountAmount
                          : widget.product?.discount,
                      discountType: widget.product?.discountType,
                    )}' : ''}', style: robotoBold.copyWith(fontSize: 18, color: palette.primary)),
                  ),
                  if (isDiscounted) ...[
                    CustomDirectionalityWidget(
                      child: Text('${PriceConverter.convertPrice(context, startingPrice)}'
                          '${endingPrice!= null ? ' - ${PriceConverter.convertPrice(context, endingPrice)}' : ''}',
                          style: robotoRegular.copyWith(
                              fontSize: 14, color: palette.mutedText, decoration: TextDecoration.lineThrough)),
                    ),
                    const SizedBox(height: 4),
                    LavkooPillWidget(
                      color: palette.success,
                      text: widget.product!.clearanceSale != null ?
                      PriceConverter.percentageCalculation(context, widget.product!.unitPrice, widget.product!.clearanceSale?.discountAmount, widget.product!.clearanceSale?.discountType) :
                      PriceConverter.percentageCalculation(context, widget.product!.unitPrice, widget.product!.discount, widget.product!.discountType),
                    ),
                  ],
                  if (double.parse(ratting) > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(children: [
                        Icon(Icons.star_rounded, color: palette.warning, size: 18),
                        const SizedBox(width: 4),
                        Text('${double.parse(ratting).toStringAsFixed(1)} (${widget.product?.reviewsCount ?? '0'})',
                            style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
                      ]),
                    ),
                ]),
              ),
            ]),

            if (widget.product!.colors?.isNotEmpty ?? false)
              ColorSelectionWidget(product: widget.product!, detailsController: productProvider),

            for (int index = 0; index < (widget.product!.choiceOptions?.length ?? 0); index++) ...[
              _PartName('${widget.product!.choiceOptions![index].title?.toCapitalized()}'),
              Wrap(spacing: 8, children: [
                for (int i = 0; i < widget.product!.choiceOptions![index].options!.length; i++)
                  ChoiceChip(
                    label: Text(widget.product!.choiceOptions![index].options![i].trim()),
                    selected: productProvider.variationIndex![index] == i,
                    onSelected: (_) => productProvider.setCartVariationIndex(widget.product!.minimumOrderQty, index, i, context),
                  ),
              ]),
            ],

            const Divider(height: 33),
            Row(children: [
              Expanded(
                child: Text(getTranslated('quantity', context)!, style: robotoMedium.copyWith(fontSize: 15, color: palette.text)),
              ),
              QuantityButton(
                disable: productProvider.quantity == 1, isIncrement: false, quantity: productProvider.quantity,
                stock: stock, minimumOrderQuantity: 1, digitalProduct: isDigital,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 32),
                child: Text((productProvider.quantity).toString(),
                    textAlign: TextAlign.center,
                    style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
              ),
              QuantityButton(
                isIncrement: true, quantity: productProvider.quantity, stock: stock,
                minimumOrderQuantity: 1, digitalProduct: isDigital,
              ),
            ]),
            LavkooFactWidget(
              name: getTranslated('total_price', context)!,
              value: PriceConverter.convertPrice(context, priceWithQuantity),
              isStrong: true,
            ),
          ]),
        );
      },
    );
  }

  Future<void> _put(OrderEditController productProvider, double? price, String variationType) async {
    String colorCode = '';
    Map<String?, dynamic>? choice = {};

    if (widget.product!.colors != null && widget.product!.colors!.isNotEmpty) {
      colorCode = widget.product!.colors![productProvider.variantIndex!].code!;
    }

    for(int index=0; index < widget.product!.choiceOptions!.length; index++) {
      choice.addAll({
        widget.product!.choiceOptions![index].name : widget.product!.choiceOptions![index].options![productProvider.variationIndex![index]]
      });
    }

    Provider.of<OrderEditController>(context, listen: false).addToCart(
      null,
      orderEditCartModel: OrderEditCartModel(
        widget.product!.id,
        price,
        0,
        productProvider.quantity!,
        0,
        variationType,
        widget.product,
        null,
        false,
        colorCode,
        choice,
      ),
    );

    Navigator.pop(context);

    showDialog(context: context, builder: (ctx)  => const CustomLoaderWidget(), barrierDismissible: false);
    await Provider.of<OrderEditController>(context, listen: false).editOrderValidation(widget.orderId ?? 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(Get.context!).pop();
    });
  }

  int getIsExistInCart(List<OrderEditCartModel>? currentCartModel, Product product, String variantKey) {
    int index = -1;

    for (int i = 0; i < (currentCartModel?.length ?? 0); i++) {
      if(currentCartModel![i].product!.id == product.id && (variantKey == '')) {
        index = i;
        return i;
      } else if (currentCartModel[i].product!.id == product.id && (variantKey != ''))  {
        String cartVariantKey = getVariantKey(currentCartModel[i]);

        if (cartVariantKey == variantKey) {
          index = i;
          return index;
        }
      }
    }

    return index;
  }

  String getVariantKey(OrderEditCartModel cartModel) {
    String variantKey = '';

    if (cartModel.variant != null && cartModel.variant != '') {
      return cartModel.variant!;
    }
    return variantKey;
  }

}

/// The name of a set of choices.
class _PartName extends StatelessWidget {
  const _PartName(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 6),
    child: Text(name, style: robotoBold.copyWith(fontSize: 14, color: LavkooPalette.of(context).text)),
  );
}

class QuantityButton extends StatelessWidget {
  final bool isIncrement;
  final int? quantity;
  final int? stock;
  final int? minimumOrderQuantity;
  final bool digitalProduct;
  final bool disable;

  const QuantityButton({super.key,
    required this.isIncrement,
    required this.quantity,
    required this.stock,
    required this.minimumOrderQuantity,
    required this.digitalProduct,
    this.disable = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: disable ? null :  () {
        if (!isIncrement && quantity! > 1 ) {
          if(quantity! > minimumOrderQuantity! ) {
            Provider.of<OrderEditController>(context, listen: false).setQuantityBottomSheet(quantity! - 1, isUpdate: true);
          }else{

          }
        } else if (isIncrement && quantity! < stock! || digitalProduct) {
          Provider.of<OrderEditController>(context, listen: false).setQuantityBottomSheet(quantity! + 1, isUpdate: true);
        }
      },
      tooltip: getTranslated(isIncrement ? 'quantity_more' : 'quantity_less', context),
      icon: Icon(
        isIncrement ? Icons.add_circle_outline_rounded : Icons.remove_circle_outline_rounded,
        size: 28,
        color: (isIncrement && quantity! >= stock! && !digitalProduct) || (!isIncrement && quantity == 1)
            ? LavkooPalette.of(context).mutedText
            : LavkooPalette.of(context).primary,
      ),
    );
  }
}

class ColorSelectionWidget extends StatelessWidget {
  final Product product;
  final OrderEditController detailsController;
  const ColorSelectionWidget({super.key, required this.product, required this.detailsController});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int chosen = detailsController.variantIndex ?? 0;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _PartName('${getTranslated('color', context)}: ${product.colors![chosen].name ?? ''}'),
      Wrap(spacing: 4, runSpacing: 4, children: [
        for (final (int index, colour) in product.colors!.indexed)
          IconButton(
            tooltip: colour.name,
            isSelected: chosen == index,
            onPressed: () => Provider.of<OrderEditController>(context, listen: false)
                .setCartVariantIndex(product.minimumOrderQty, index, context),
            icon: Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(width: 2, color: chosen == index ? palette.primary : palette.border),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(int.parse('0xff${colour.code!.substring(1, 7)}')),
                ),
              ),
            ),
          ),
      ]),
    ]);
  }
}
