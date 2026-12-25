import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearnace_sale_product_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_distount_text_field_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_head_widget.dart';

class ClearanceProductUpdateWidget extends StatefulWidget {
  final Products products;
  const ClearanceProductUpdateWidget(this.products, {super.key});

  @override
  State<ClearanceProductUpdateWidget> createState() =>
      _ClearanceProductUpdateWidgetState();
}

class _ClearanceProductUpdateWidgetState
    extends State<ClearanceProductUpdateWidget> {
  TextEditingController skuController = TextEditingController();
  String _discountType = '';
  bool hasVariation = false;

  late ({double minPrice, double maxPrice}) result;

  @override
  void initState() {
    _discountType =
        widget.products.discountType == 'percentage' ? 'percent' : 'amount';
    skuController.text = _discountType == 'percent'
        ? widget.products.discountAmount.toString()
        : PriceConverter.convertPriceWithoutSymbol(
            context, widget.products.discountAmount,
            money: widget.products.money);

    if (widget.products.product?.variation != null &&
        widget.products.product!.variation!.isNotEmpty) {
      hasVariation = true;
      result = Provider.of<ClearanceSaleController>(Get.context!, listen: false)
          .getMinMaxValues(widget.products.product?.variation ?? []);
    }

    super.initState();
  }

  /// The lowest price the product is sold at. A fixed discount above it is refused by the server, in the money of the product.
  double get _cheapestPrice =>
      hasVariation ? result.minPrice : widget.products.product?.unitPrice ?? 0;

  void _update(ClearanceSaleController clearanceSaleController) {
    if (skuController.text.isEmpty) {
      showCustomToast(
          message: getTranslated(
              'discount_amount_is', context)!,
          context: context,
          isSuccess: false);
    } else if (_discountType == 'amount' &&
        double.tryParse(skuController.text)! >
            PriceConverter.convertAmount(
                _cheapestPrice, context,
                money: widget.products.money)) {
      showCustomToast(
          message: getTranslated(
              'discount_amount_cannot_grater_then_product_price',
              context)!,
          context: context,
          isSuccess: false);
    } else if (_discountType == 'percent' &&
        double.tryParse(skuController.text)! >
            100) {
      showCustomToast(
          message: getTranslated(
              'discount_cannot_grater_then',
              context)!,
          context: context,
          isSuccess: false);
    } else {
      clearanceSaleController
          .clearanceSaleProductUpdate(
        widget.products.product!.id!,
        skuController.text,
        _discountType == 'percent'
            ? 'percent'
            : 'amount',
        money: widget.products.money,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.products.product;
    final bool isOnSale = (product?.clearanceSale?.discountAmount ?? 0) > 0;

    return LavkooSheetWidget(
      title: getTranslated('edit_discount', context)!,
      actions: [
        OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text('${getTranslated('cancel', context)}')),
        Consumer<ClearanceSaleController>(
          builder: (context, clearanceSaleController, child) => LavkooBusyButtonWidget(
            text: getTranslated('update', context)!,
            isBusy: clearanceSaleController.isLoading,
            onPressed: () => _update(clearanceSaleController),
          ),
        ),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClearanceProductHeadWidget(
          product: product,
          price: PriceConverter.convertPrice(
              context, product?.unitPrice,
              discountType: product?.clearanceSale?.discountType,
              discount: product?.clearanceSale?.discountAmount,
              money: widget.products.money),
          oldPrice: isOnSale
              ? PriceConverter.convertPrice(context, product?.unitPrice, money: widget.products.money)
              : null,
        ),
        const SizedBox(height: 20),
        ClearanceProductDiscountTextFieldWidget(
          controller: skuController,
          currencyMark: PriceConverter.currencyMark(context, money: widget.products.money),
          hintText: getTranslated('discount_amount', context)!,
          isClearanceDiscountAmount: _discountType != 'percent',
          onDiscountTypeChanged: (String value) {
            setState(() => _discountType = value);
          },
        ),
      ]),
    );
  }
}
