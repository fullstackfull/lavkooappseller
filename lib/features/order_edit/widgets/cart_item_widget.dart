import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_loader_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_cart_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';

class ItemCartWidget extends StatefulWidget {
  final OrderEditCartModel? cartModel;
  final int? index;
  final int? orderId;
  final void Function() onChanged;
  const ItemCartWidget({super.key, this.cartModel, this.index, required this.onChanged, this.orderId});

  @override
  State<ItemCartWidget> createState() => _ItemCartWidgetState();
}

class _ItemCartWidgetState extends State<ItemCartWidget> {

  Future<void> _setQuantity(OrderEditController orderEditController, int quantity) async {
    orderEditController.setQuantity(widget.index!, quantity);

    showDialog(context: context, builder: (ctx) => const CustomLoaderWidget(), barrierDismissible: false);
    await orderEditController.editOrderValidation(widget.orderId ?? 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(Get.context!).pop();
    });
  }

  void _takeLess(OrderEditController orderEditController) {
    if(widget.cartModel?.product?.minimumOrderQty != null && widget.cartModel!.quantity! <= widget.cartModel!.product!.minimumOrderQty!) {
      showCustomSnackBarWidget('${getTranslated('minimum_order_quantity_is', context)!} ${widget.cartModel!.product!.minimumOrderQty}', context, sanckBarType: SnackBarType.error);
    } else if (widget.cartModel!.quantity! > 1) {
      _setQuantity(orderEditController, widget.cartModel!.quantity! - 1);
    }
  }

  void _takeMore(OrderEditController orderEditController) {
    if(widget.cartModel!.product!.currentStock == widget.cartModel!.quantity) {
      showCustomSnackBarWidget(getTranslated('out_of_stock', context)!, context, sanckBarType: SnackBarType.error);
    } else {
      _setQuantity(orderEditController, widget.cartModel!.quantity!+1);
    }
  }

  void _remove(OrderEditController orderEditController) {
    if(orderEditController.cartList.length == 1) {
      showCustomSnackBarWidget(getTranslated('cannot_delete_all_product', context)!, context, sanckBarType: SnackBarType.error);
    } else {
      orderEditController.removeFormCart(widget.index!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final product = widget.cartModel?.product;
    final bool isDigital = product?.productType == 'digital';
    final bool isOnClearance = (product?.clearanceSale?.discountAmount ?? 0) > 0;

    return IgnorePointer(
      ignoring: isDigital,
      child: Opacity(
        opacity: isDigital ? 0.6 : 1,
        child: Consumer<OrderEditController>(
          builder: (context, orderEditController, _) => LavkooCardWidget(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 6, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ProductHeadWidget(
                product: product,
                note: isDigital ? getTranslated('digital_product_not_allowed', context) : widget.cartModel?.variant ?? '',
                price: PriceConverter.convertPrice(context, widget.cartModel?.price,
                    discountType: isOnClearance ? product?.clearanceSale?.discountType : product?.discountType,
                    discount: isOnClearance ? product?.clearanceSale?.discountAmount : product?.discount),
                oldPrice: (product?.discount ?? 0) > 0 || isOnClearance
                    ? PriceConverter.convertPrice(context, widget.cartModel?.price)
                    : null,
                beside: IconButton(
                  tooltip: getTranslated('delete', context),
                  onPressed: () => _remove(orderEditController),
                  icon: Icon(Icons.delete_outline_rounded, size: 22, color: palette.error),
                ),
              ),
              Row(children: [
                if (!(widget.cartModel?.isOrderProduct ?? false))
                  LavkooPillWidget(text: getTranslated('added_now', context)!, color: palette.success),
                const Spacer(),
                IconButton(
                  tooltip: getTranslated('quantity_less', context),
                  onPressed: () => _takeLess(orderEditController),
                  icon: Icon(Icons.remove_circle_outline_rounded,
                      color: widget.cartModel!.quantity! > 1 ? palette.primary : palette.mutedText),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 28),
                  child: Text('${widget.cartModel!.quantity}',
                      textAlign: TextAlign.center,
                      style: robotoBold.copyWith(fontSize: 17, color: palette.text)),
                ),
                IconButton(
                  tooltip: getTranslated('quantity_more', context),
                  onPressed: () => _takeMore(orderEditController),
                  icon: Icon(Icons.add_circle_outline_rounded, color: palette.primary),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
