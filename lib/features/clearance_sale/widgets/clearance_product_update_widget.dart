import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearance_discount.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearnace_sale_product_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_distount_text_field_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_product_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The sheet that changes what comes off one product of the sale.
class ClearanceProductUpdateWidget extends StatefulWidget {
  const ClearanceProductUpdateWidget(this.products, {super.key});

  final Products products;

  @override
  State<ClearanceProductUpdateWidget> createState() =>
      _ClearanceProductUpdateWidgetState();
}

class _ClearanceProductUpdateWidgetState
    extends State<ClearanceProductUpdateWidget> {
  final TextEditingController skuController = TextEditingController();
  late String _discountType =
      widget.products.discountType == 'percentage' ? 'percent' : 'amount';
  String? _fault;

  @override
  void initState() {
    super.initState();
    skuController.text = _discountType == 'percent'
        ? plainNumber(widget.products.discountAmount)
        : PriceConverter.convertPriceWithoutSymbol(
            context, widget.products.discountAmount,
            money: widget.products.money);
  }

  @override
  void dispose() {
    skuController.dispose();
    super.dispose();
  }

  void _update(ClearanceSaleController sale) {
    final String? fault = ClearanceDiscount.faultOf(context,
        typed: skuController.text,
        type: _discountType,
        product: widget.products.product,
        money: widget.products.money);
    setState(() => _fault = fault);
    if (fault != null) return;
    sale.clearanceSaleProductUpdate(
        widget.products.product!.id!, skuController.text, _discountType,
        money: widget.products.money);
  }

  @override
  Widget build(BuildContext context) {
    final Product? product = widget.products.product;
    final ClearanceSale? clearance = product?.clearanceSale;
    final ProductMoney? money = widget.products.money;

    return LavkooSheetWidget(
      title: getTranslated('edit_discount', context)!,
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(getTranslated('cancel', context)!)),
        Consumer<ClearanceSaleController>(
          builder: (BuildContext context, ClearanceSaleController sale, _) =>
              LavkooBusyButtonWidget(
            text: getTranslated('update', context)!,
            isBusy: sale.isLoading,
            onPressed: () => _update(sale),
          ),
        ),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SaleProductWidget(
              product: product,
              price: PriceConverter.convertPrice(context, product?.unitPrice,
                  discountType: clearance?.discountType,
                  discount: clearance?.discountAmount,
                  money: money),
              oldPrice: (clearance?.discountAmount ?? 0) > 0
                  ? PriceConverter.convertPrice(context, product?.unitPrice,
                      money: money)
                  : null,
            ),
            const SizedBox(height: 22),
            LavkooFieldWidget(
              name: getTranslated('discount_amount', context)!,
              margin: EdgeInsets.zero,
              child: ClearanceProductDiscountTextFieldWidget(
                controller: skuController,
                currencyMark:
                    PriceConverter.currencyMark(context, money: money),
                isClearanceDiscountAmount: _discountType != 'percent',
                errorText: _fault,
                onChanged: (_) => setState(() => _fault = null),
                onDiscountTypeChanged: (String value) => setState(() {
                  _discountType = value;
                  _fault = null;
                }),
              ),
            ),
          ]),
    );
  }
}
