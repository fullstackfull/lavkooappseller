import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_loader_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/models/restock_product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/quantity_update_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/restock_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';

/// A product people asked for again, how many of them there are, and the way to put it back in stock.
class RestockListItemWidget extends StatefulWidget {
  final Product? product;
  final Data? data;
  final int index;
  const RestockListItemWidget({super.key, this.product, this.data, required this.index});

  @override
  State<RestockListItemWidget> createState() => _RestockListItemWidgetState();
}

class _RestockListItemWidgetState extends State<RestockListItemWidget> {
  late final TextEditingController _stockQuantityController;

  @override
  void initState() {
    _stockQuantityController = TextEditingController(text: widget.product?.currentStock.toString() ?? '0');
    super.initState();
  }

  @override
  void dispose() {
    _stockQuantityController.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    showDialog(context: context, builder: (ctx) => const CustomLoaderWidget());
    await Provider.of<RestockController>(context, listen: false).deleteRestockListItem(widget.data!.id!, widget.index);
    Navigator.of(Get.context!).pop();
  }

  void _putBackInStock() {
    final RestockController restockProvider = Provider.of<RestockController>(context, listen: false);
    final AddProductController productProvider = Provider.of<AddProductController>(context, listen: false);
    final VariationController variationController = Provider.of<VariationController>(context, listen: false);
    final String? title = getTranslated('product_variations', context);

    if (widget.product!.variation != null && widget.product!.variation!.isNotEmpty) {
      _stockQuantityController.text = widget.product?.currentStock.toString() ?? '0';

      showLavkooSheet(context, (_) => RestockSheetWidget(
        stockQuantityController: _stockQuantityController,
        product: widget.product,
        title: title,
        variantKeys: widget.data?.variantKeys ?? [],
        onYesPressed: () {
          bool isEmpty = false;
          if(variationController.variantTypeList.isNotEmpty){
            for (int i=0; i< variationController.variantTypeList.length; i++) {
              if(variationController.variantTypeList[i].qtyController.text == '' && !isEmpty) {
                isEmpty = true;
              }
            }
          }
          if(isEmpty) {
            showCustomSnackBarWidget(getTranslated('variation_quantity_is_required', context), sanckBarType: SnackBarType.error, context);
          } else if(_stockQuantityController.text.toString().isEmpty){
            showCustomSnackBarWidget(getTranslated('product_quantity_is_required', context), context);
          } else {
            restockProvider.updateRestockProductQuantity(context, widget.product?.id, int.parse(_stockQuantityController.text.toString()), widget.product!.variation!, index: widget.index);
          }
        },
      ));
    } else {
      showLavkooSheet(context, (_) => QuantityUpdateDialogWidget(
        stockQuantityController: _stockQuantityController,
        product: widget.product,
        title: title,
        onYesPressed: () {
          if(_stockQuantityController.text.toString().isEmpty){
            showCustomSnackBarWidget(getTranslated('product_quantity_is_required', context), context);
          } else {
            productProvider.updateRestockProductQuantity(context, widget.product?.id, int.parse(_stockQuantityController.text.toString()), widget.product!.variation!, index: widget.index);
          }
        },
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText);
    final String variant = widget.data?.variant ?? '';

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 6, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomImageWidget(image: widget.product?.thumbnailFullUrl?.path ?? '', width: 60, height: 60, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.product?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 14.5, height: 1.4, color: palette.text)),
              if (variant.isNotEmpty) Text(variant, style: quiet),
              Text(
                PriceConverter.convertPrice(context, widget.product?.unitPrice, discountType: widget.product?.discountType, discount: widget.product?.discount),
                style: robotoBold.copyWith(fontSize: 14.5, color: palette.primary),
              ),
            ]),
          ),
          IconButton(
            tooltip: getTranslated('remove_request', context),
            onPressed: _remove,
            icon: Icon(Icons.close_rounded, size: 20, color: palette.mutedText),
          ),
        ]),
        const Divider(height: 17, endIndent: 8),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text.rich(TextSpan(children: [
                TextSpan(text: '${getTranslated('total_request', context)}: ', style: quiet),
                TextSpan(text: '${widget.data?.restockProductCustomersCount ?? 0}', style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
              ])),
              Text('${getTranslated('last_request', context)}: ${DateConverter.isoStringToLocalDateAndTime(widget.data!.updatedAt!)}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet.copyWith(fontSize: 12.5)),
            ]),
          ),
          TextButton.icon(
            onPressed: _putBackInStock,
            icon: const Icon(Icons.add_box_outlined, size: 20),
            label: Text(getTranslated('restock_now', context)!),
          ),
        ]),
      ]),
    );
  }
}
