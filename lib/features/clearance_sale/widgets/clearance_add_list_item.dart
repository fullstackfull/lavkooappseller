import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/chearance_slale_add_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearance_discount.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_distount_text_field_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_product_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A product that is about to go into the sale. Where each product has a discount of its own, it is
/// typed here, and what is wrong with it stands beneath it.
class ClearanceAddListItem extends StatefulWidget {
  const ClearanceAddListItem(
      {super.key,
      required this.product,
      required this.index,
      this.isAsked = false});

  final Product product;
  final int index;

  /// Whether the products were already to be added, so that a missing discount is called missing.
  final bool isAsked;

  @override
  State<ClearanceAddListItem> createState() => _ClearanceAddListItemState();
}

class _ClearanceAddListItemState extends State<ClearanceAddListItem> {
  String? _fault;

  String? _faultOf(ClearanceSaleAddModel chosen) =>
      ClearanceDiscount.faultOf(context,
          typed: chosen.amountController.text,
          type: chosen.type,
          product: widget.product,
          money: widget.product.money);

  void _look(ClearanceSaleController sale) {
    final ClearanceSaleAddModel chosen =
        sale.clearanceSaleAddModel[widget.index];
    final String? fault = _faultOf(chosen);
    chosen.isWrongAmount = fault != null;
    setState(() => _fault = fault);
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    final ProductMoney? money = product.money;

    return Consumer<ClearanceSaleController>(
      builder: (BuildContext context, ClearanceSaleController sale, _) =>
          Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 12, 18),
        child: SaleProductWidget(
          product: product,
          price: PriceConverter.convertPrice(context, product.unitPrice,
              discountType: product.discountType,
              discount: product.discount,
              money: money),
          oldPrice: product.discount! > 0
              ? PriceConverter.convertPrice(context, product.unitPrice,
                  money: money)
              : null,
          beside: IconButton(
            tooltip: getTranslated('delete', context),
            onPressed: () => sale.removeSelectedProduct(widget.index),
            icon: Icon(Icons.close_rounded,
                size: 20, color: LavkooPalette.of(context).mutedText),
          ),
          under: <Widget>[
            if (sale.clearanceConfigModel?.discountType == 'product_wise')
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 12, end: 8),
                child: ClearanceProductDiscountTextFieldWidget(
                  controller:
                      sale.clearanceSaleAddModel[widget.index].amountController,
                  currencyMark:
                      PriceConverter.currencyMark(context, money: money),
                  errorText: widget.isAsked
                      ? _faultOf(sale.clearanceSaleAddModel[widget.index])
                      : _fault,
                  onChanged: (_) => _look(sale),
                  onDiscountTypeChanged: (String value) {
                    sale.setSelectedProductDiscountType(widget.index, value);
                    _look(sale);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
