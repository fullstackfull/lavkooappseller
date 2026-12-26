import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_cart_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/cart_item_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/edit_product_search_suggestion.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';

class EditProductScreen extends StatefulWidget {
  final List<OrderDetailsModel> orderDetails;
  const EditProductScreen({super.key, required this.orderDetails});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {

  @override
  void initState() {
    Provider.of<OrderEditController>(Get.context!, listen: false).setProductToCart(widget.orderDetails);
    Provider.of<OrderEditController>(Get.context!, listen: false).editOrderValidation(widget.orderDetails[0].orderId!);
    super.initState();
  }

  void _save(OrderEditController orderEditController) {
    List<dynamic> cartList = [];

    for(OrderEditCartModel order in orderEditController.cartList) {
      cartList.add(order.toJson());
    }

    orderEditController.editOrderSubmit(
      {'order_id' : widget.orderDetails[0].orderId.toString(), 'products' : jsonEncode(cartList)}
    ).then((result) {
      if(result.isSaved) {
        Navigator.of(Get.context!).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: CustomAppBarWidget(title: "${getTranslated('edit_order', context)!} #${widget.orderDetails[0].orderId}"),
      body: Consumer<OrderEditController>(
        builder: (context, orderEditController, child) {
          return Column(children: [
            EditProductSearchSuggestion(id: widget.orderDetails[0].orderId),
            Expanded(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  LavkooNoticeWidget(
                    icon: Icons.info_outline_rounded,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(getTranslated('after_editing_the_price_will_be_updated_to_the_latest', context)!),
                  ),
                  LavkooSectionTitleWidget(
                    title: getTranslated('products_list', context)!,
                    trailing: LavkooPillWidget(text: '${orderEditController.cartList.length}', color: palette.primary),
                  ),
                  for (int index = 0; index < orderEditController.cartList.length; index++)
                    ItemCartWidget(
                      orderId: widget.orderDetails[0].orderId,
                      cartModel: orderEditController.cartList[index],
                      index: index,
                      onChanged: () {},
                    ),
                  const SizedBox(height: 8),
                ]),
              ),
            ),
            LavkooBottomBarWidget(
              // Kept to the end of the bar: the button of the setup guide floats over its start.
              above: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${getTranslated('total_amount_text', context)!}  '),
                      TextSpan(
                        text: PriceConverter.convertPrice(context, orderEditController.orderAmount),
                        style: robotoBold.copyWith(fontSize: 20, color: palette.text),
                      ),
                    ]),
                    style: robotoMedium.copyWith(fontSize: 14, color: palette.text),
                  ),
                  Text(getTranslated('vat_tax_others', context)!,
                      style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
                ]),
              ),
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('${getTranslated('cancel', context)}'),
                ),
                LavkooBusyButtonWidget(
                  text: getTranslated('save_changes', context)!,
                  isBusy: orderEditController.isUpdateCartLoading,
                  onPressed: orderEditController.isLoading ? null : () => _save(orderEditController),
                ),
              ],
            ),
          ]);
        },
      ),
    );
  }
}
