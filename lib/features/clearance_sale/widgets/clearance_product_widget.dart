import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearnace_sale_product_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_update_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/delete_confiramation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';

/// A product in the sale: what it costs now, how much comes off it, and whether buyers see it there.
class ClearanceProductWidget extends StatefulWidget {
  final Products products;
  final int? index;
  const ClearanceProductWidget({required this.products, this.index, super.key});

  @override
  State<ClearanceProductWidget> createState() => _ClearanceProductWidgetState();
}

class _ClearanceProductWidgetState extends State<ClearanceProductWidget> {
  final tooltipController = JustTheController();

  void _delete() => showLavkooSheet(context, (_) => DeleteConfirmationDialogWidget(widget.products.productId, widget.index));

  void _editDiscount() => showLavkooSheet(context, (_) => ClearanceProductUpdateWidget(widget.products));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    bool showAmountAlert = false;

    if (widget.products.product?.clearanceSale?.discountType == 'flat' ||
        widget.products.product?.clearanceSale?.discountType == 'amount') {
      double minVariationPrice = (widget.products.product?.variation != null &&
              widget.products.product!.variation!.isNotEmpty)
          ? Provider.of<ClearanceSaleController>(Get.context!, listen: false)
              .getVariationMinimumPrice(
                  digitalVariation: null,
                  physicalVariation: widget.products.product!.variation)
          : (widget.products.product?.digitalVariation != null &&
                  widget.products.product!.digitalVariation!.isNotEmpty)
              ? Provider.of<ClearanceSaleController>(Get.context!,
                      listen: false)
                  .getVariationMinimumPrice(
                      digitalVariation:
                          widget.products.product!.digitalVariation,
                      physicalVariation: null)
              : 0;

      if (minVariationPrice == 0) {
        minVariationPrice = widget.products.product!.unitPrice!;
      }

      String discountedPrice = PriceConverter.convertPriceWithoutSymbol(
          context, widget.products.product!.unitPrice,
          discountType:
              (widget.products.product?.clearanceSale?.discountAmount ?? 0) > 0
                  ? widget.products.product!.clearanceSale?.discountType
                  : 'flat',
          discount:
              (widget.products.product?.clearanceSale?.discountAmount ?? 0) > 0
                  ? widget.products.product!.clearanceSale?.discountAmount
                  : 0,
          money: widget.products.money);

      if (double.parse(discountedPrice) < minVariationPrice &&
          (0 > double.parse(discountedPrice))) {
        showAmountAlert = true;
      }
    }

    final product = widget.products.product;
    final bool isOnSale = (product?.clearanceSale?.discountAmount ?? 0) > 0;

    return Slidable(
      key: ValueKey(widget.products.id),
      endActionPane: ActionPane(
        extentRatio: .25,
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => _delete(),
            backgroundColor: Colors.transparent,
            foregroundColor: palette.error,
            icon: Icons.delete_outline_rounded,
            label: getTranslated('delete', context),
          ),
        ],
      ),
      child: LavkooCardWidget(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 6, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClearanceProductHeadWidget(
            product: product,
            price: PriceConverter.convertPrice(
                context, product?.unitPrice,
                discountType: isOnSale ? product?.clearanceSale?.discountType : product?.discountType,
                discount: isOnSale ? (showAmountAlert ? 0 : product?.clearanceSale?.discountAmount) : product?.discount,
                money: widget.products.money),
            oldPrice: (product!.discount! > 0 || isOnSale) && !showAmountAlert
                ? PriceConverter.convertPrice(context, product.unitPrice, money: widget.products.money)
                : null,
            beside: _menu(palette),
          ),
          if (showAmountAlert)
            JustTheTooltip(
              controller: tooltipController,
              preferredDirection: AxisDirection.up,
              backgroundColor: palette.text,
              content: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(getTranslated('your_products_unit', context)!,
                    style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.surface)),
              ),
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: palette.warning),
                onPressed: () => tooltipController.showTooltip(),
                icon: const Icon(Icons.warning_amber_rounded, size: 20),
                label: Text(getTranslated('not_shown_in_the_sale', context)!),
              ),
            ),
          const Divider(height: 21, endIndent: 8),
          Row(children: [
            Expanded(
              child: Row(children: [
                Text('${getTranslated('discount', context)!}  ', style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
                Flexible(
                  child: LavkooPillWidget(
                    text: widget.products.discountType == 'percentage'
                        ? '${plainNumber(widget.products.discountAmount)}%'
                        : PriceConverter.convertPrice(context, widget.products.discountAmount, money: widget.products.money),
                    color: palette.success,
                  ),
                ),
              ]),
            ),
            Text(getTranslated('shown_in_the_sale', context)!, style: robotoMedium.copyWith(fontSize: 13, color: palette.text)),
            Semantics(
              label: getTranslated('statuss', context),
              child: Consumer<ClearanceSaleController>(
                builder: (context, clearanceController, child) => Switch(
                  value: widget.products.isActive == 1,
                  onChanged: (bool isActive) {
                    if (showAmountAlert) {
                      showCustomSnackBarWidget(getTranslated('your_products_unit', context), context, isError: false, sanckBarType: SnackBarType.warning);
                    } else {
                      clearanceController.updateClearanceSaleProductStatus(widget.products.productId!, isActive ? 1 : 0, widget.index!);
                    }
                  },
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _menu(LavkooPalette palette) {
    return Consumer<ClearanceSaleController>(
      builder: (context, clearanceController, child) => PopupMenuButton<int>(
        icon: Icon(Icons.more_vert, color: palette.mutedText),
        onSelected: (value) => value == 2 ? _editDiscount() : _delete(),
        itemBuilder: (context) => [
          if (clearanceController.clearanceConfigModel?.discountType != 'flat')
            _choice(2, Icons.edit_outlined, getTranslated('edit_discount', context)!, palette.primary),
          _choice(3, Icons.delete_outline_rounded, getTranslated('delete_product', context)!, palette.error),
        ],
      ),
    );
  }

  PopupMenuItem<int> _choice(int value, IconData icon, String name, Color color) => PopupMenuItem<int>(
    value: value,
    child: Row(children: [
      Icon(icon, size: 20, color: color),
      const SizedBox(width: 12),
      Flexible(child: Text(name, style: robotoMedium.copyWith(fontSize: 14, color: color))),
    ]),
  );
}
