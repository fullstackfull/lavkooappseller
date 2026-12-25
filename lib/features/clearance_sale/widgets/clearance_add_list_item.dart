import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_distount_text_field_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_head_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class ClearanceAddListItem extends StatefulWidget {
  final Product product;
  final Function(String text)? onDiscountTypeChanged;
  final int index;
  final TextEditingController? skuController;
  const ClearanceAddListItem(
      {super.key,
      required this.product,
      this.onDiscountTypeChanged,
      required this.index,
      this.skuController});

  @override
  State<ClearanceAddListItem> createState() => _ClearanceAddListItemState();
}

class _ClearanceAddListItemState extends State<ClearanceAddListItem> {
  bool hasVariation = false;
  late ({double minPrice, double maxPrice}) result;
  String? errorText;
  bool? isWrongAmount;

  @override
  void initState() {
    if (widget.product.variation != null &&
        widget.product.variation!.isNotEmpty) {
      hasVariation = true;
      result = Provider.of<ClearanceSaleController>(Get.context!, listen: false)
          .getMinMaxValues(widget.product.variation ?? []);
    }
    errorText = getTranslated('discount_amount_is', Get.context!);
    isWrongAmount = true;

    super.initState();
  }

  /// The lowest price the product is sold at. A fixed discount above it is refused by the server, in the money of the product.
  double get _cheapestPrice =>
      hasVariation ? result.minPrice : widget.product.unitPrice ?? 0;

  void _validate(ClearanceSaleController clearanceSaleController) {
    final model = clearanceSaleController.clearanceSaleAddModel[widget.index];
    _validateDiscountAmount(model.amountController, context, clearanceSaleController, model.type!);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClearanceSaleController>(
      builder: (context, clearanceSaleController, child) => LavkooCardWidget(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 6, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClearanceProductHeadWidget(
            product: widget.product,
            price: PriceConverter.convertPrice(context, widget.product.unitPrice,
                discountType: widget.product.discountType,
                discount: widget.product.discount,
                money: widget.product.money),
            oldPrice: widget.product.discount! > 0
                ? PriceConverter.convertPrice(context, widget.product.unitPrice, money: widget.product.money)
                : null,
            beside: IconButton(
              tooltip: getTranslated('delete', context),
              onPressed: () => clearanceSaleController.removeSelectedProduct(widget.index),
              icon: Icon(Icons.close_rounded, size: 20, color: LavkooPalette.of(context).mutedText),
            ),
          ),
          if (clearanceSaleController.clearanceConfigModel?.discountType == 'product_wise')
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 14, end: 8),
              child: ClearanceProductDiscountTextFieldWidget(
                controller: clearanceSaleController.clearanceSaleAddModel[widget.index].amountController,
                currencyMark: PriceConverter.currencyMark(context, money: widget.product.money),
                hintText: getTranslated('discount_amount', context)!,
                errorText: isWrongAmount! ? errorText : null,
                onChanged: (_) => _validate(clearanceSaleController),
                onDiscountTypeChanged: (String value) {
                  clearanceSaleController.setSelectedProductDiscountType(widget.index, value);
                  _validate(clearanceSaleController);
                },
              ),
            ),
        ]),
      ),
    );
  }

  void _validateDiscountAmount(
      TextEditingController controller,
      BuildContext context,
      ClearanceSaleController clearanceSaleController,
      String discountType) {
    if (controller.text.isEmpty) {
      setState(() {
        errorText = getTranslated('discount_amount_is', context);
        isWrongAmount = true;
        clearanceSaleController
            .clearanceSaleAddModel[widget.index].isWrongAmount = true;
      });
    } else if (discountType == 'amount' &&
        double.tryParse(controller.text)! >
            PriceConverter.convertAmount(_cheapestPrice, context,
                money: widget.product.money)) {
      setState(() {
        errorText = getTranslated(
            'discount_amount_cannot_grater_then_product_price', context);
        isWrongAmount = true;
        clearanceSaleController
            .clearanceSaleAddModel[widget.index].isWrongAmount = true;
      });
    } else if (discountType == 'percent' &&
        double.tryParse(controller.text)! > 100) {
      setState(() {
        errorText = getTranslated('discount_cannot_grater_then', context);
        isWrongAmount = true;
        clearanceSaleController
            .clearanceSaleAddModel[widget.index].isWrongAmount = true;
      });
    } else {
      setState(() {
        isWrongAmount = false;
        clearanceSaleController
            .clearanceSaleAddModel[widget.index].isWrongAmount = false;
      });
    }
  }
}
