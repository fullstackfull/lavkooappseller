import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearnace_sale_product_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_update_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/delete_confiramation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_product_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_tag_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A product in the sale: what it costs now, a paper tag with what comes off, and whether buyers see it
/// there.
class ClearanceProductWidget extends StatelessWidget {
  const ClearanceProductWidget(
      {super.key, required this.products, required this.index});

  final Products products;
  final int index;

  /// Whether more comes off than its cheapest kind costs. Such a product is not shown in the sale.
  bool _isTooMuch(BuildContext context) {
    final Product product = products.product!;
    final String? type = product.clearanceSale?.discountType;
    if (type != 'flat' && type != 'amount') return false;

    final ClearanceSaleController sale =
        Provider.of<ClearanceSaleController>(context, listen: false);
    double cheapest = 0;
    if (product.variation?.isNotEmpty ?? false) {
      cheapest =
          sale.getVariationMinimumPrice(physicalVariation: product.variation);
    } else if (product.digitalVariation?.isNotEmpty ?? false) {
      cheapest = sale.getVariationMinimumPrice(
          digitalVariation: product.digitalVariation);
    }
    if (cheapest == 0) cheapest = product.unitPrice!;

    final bool isOnSale = (product.clearanceSale?.discountAmount ?? 0) > 0;
    final double left = double.parse(PriceConverter.convertPriceWithoutSymbol(
        context, product.unitPrice,
        discountType: isOnSale ? type : 'flat',
        discount: isOnSale ? product.clearanceSale?.discountAmount : 0,
        money: products.money));

    return left < cheapest && left < 0;
  }

  void _askToRemove(BuildContext context) => showLavkooSheet<void>(context,
      (_) => DeleteConfirmationDialogWidget(products.productId, index));

  void _editDiscount(BuildContext context) => showLavkooSheet<void>(
      context, (_) => ClearanceProductUpdateWidget(products));

  @override
  Widget build(BuildContext context) {
    final Product? product = products.product;
    final ClearanceSale? sale = product?.clearanceSale;
    final bool isTooMuch = product != null && _isTooMuch(context);
    final bool isOnSale = (sale?.discountAmount ?? 0) > 0;
    final bool isCheaper = (product?.discount ?? 0) > 0 || isOnSale;

    return LavkooSwipeRowWidget(
      key: ValueKey<int?>(products.id),
      corner: 0,
      towardsStart: LavkooSwipeAct(
        icon: Icons.delete_outline_rounded,
        label: getTranslated('delete', context)!,
        isForward: false,
        onDone: () => _askToRemove(context),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 10),
        child: SaleProductWidget(
          product: product,
          price: PriceConverter.convertPrice(context, product?.unitPrice,
              discountType:
                  isOnSale ? sale?.discountType : product?.discountType,
              discount: isOnSale
                  ? (isTooMuch ? 0 : sale?.discountAmount)
                  : product?.discount,
              money: products.money),
          oldPrice: isCheaper && !isTooMuch
              ? PriceConverter.convertPrice(context, product?.unitPrice,
                  money: products.money)
              : null,
          beside: _Menu(
              onDiscount: () => _editDiscount(context),
              onRemove: () => _askToRemove(context)),
          under: <Widget>[
            Row(children: <Widget>[
              Semantics(
                label: getTranslated('discount', context),
                child: SaleTagWidget(
                  isQuiet: isTooMuch || products.isActive != 1,
                  words: products.discountType == 'percentage'
                      ? '${plainNumber(products.discountAmount)}%'
                      : PriceConverter.convertPrice(
                          context, products.discountAmount,
                          money: products.money),
                ),
              ),
              const Spacer(),
              _Shown(products: products, index: index, isTooMuch: isTooMuch),
            ]),
            if (isTooMuch)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 2, end: 8),
                child: Text(getTranslated('your_products_unit', context)!,
                    style: LavkooType.note.copyWith(
                        height: 1.5,
                        color: LavkooPalette.of(context).warning)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Whether buyers see it in the sale, with the switch for it.
class _Shown extends StatelessWidget {
  const _Shown(
      {required this.products, required this.index, required this.isTooMuch});

  final Products products;
  final int index;
  final bool isTooMuch;

  void _turn(BuildContext context, bool isActive) {
    if (isTooMuch) {
      showCustomSnackBarWidget(
          getTranslated('your_products_unit', context), context,
          isError: false, sanckBarType: SnackBarType.warning);
      return;
    }
    Provider.of<ClearanceSaleController>(context, listen: false)
        .updateClearanceSaleProductStatus(
            products.productId!, isActive ? 1 : 0, index);
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Text(getTranslated('shown_in_the_sale', context)!,
              style: LavkooType.note.copyWith(
                  fontSize: 13, color: LavkooPalette.of(context).secondText)),
          const SizedBox(width: 6),
          Switch(
              value: products.isActive == 1,
              onChanged: (bool isActive) => _turn(context, isActive)),
        ]),
      );
}

class _Menu extends StatelessWidget {
  const _Menu({required this.onDiscount, required this.onRemove});

  final VoidCallback onDiscount;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOneForAll = context.select((ClearanceSaleController sale) =>
        sale.clearanceConfigModel?.discountType == 'flat');

    return PopupMenuButton<VoidCallback>(
      tooltip: getTranslated('more_actions', context),
      icon: Icon(Icons.more_vert, color: palette.mutedText),
      onSelected: (VoidCallback act) => act(),
      itemBuilder: (_) => <PopupMenuEntry<VoidCallback>>[
        for (final (String name, IconData icon, Color color, VoidCallback act)
            in <(String, IconData, Color, VoidCallback)>[
          if (!isOneForAll)
            ('edit_discount', Icons.edit_outlined, palette.text, onDiscount),
          (
            'delete_product',
            Icons.delete_outline_rounded,
            palette.error,
            onRemove
          ),
        ])
          PopupMenuItem<VoidCallback>(
            value: act,
            child: Row(children: <Widget>[
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 12),
              Flexible(
                child: Text(getTranslated(name, context)!,
                    style: LavkooType.label.copyWith(color: color)),
              ),
            ]),
          ),
      ],
    );
  }
}
