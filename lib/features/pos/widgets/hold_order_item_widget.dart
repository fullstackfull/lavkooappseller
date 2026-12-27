import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/hold_order_product_list_popup.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class HoldOrderItemWidget extends StatelessWidget {
  final TemporaryCartListModel customerCard;
  final int index;
  const HoldOrderItemWidget({super.key, required this.customerCard, required this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final CartController cartController = Provider.of<CartController>(context, listen: false);
    final String phone = customerCard.phoneNumber ?? '';
    final bool hasPhone = phone != 'NULL' && phone != '' && cartController.containsNumberExceptZero(phone);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(PosCustomerId.isWalkIn(customerCard.userId) ? getTranslated('walk_in_customer', context)! : customerCard.customerName ?? '',
              style: robotoBold.copyWith(fontSize: 16, color: palette.text),
            ),
            Text('${getTranslated('hold_Id', context)}${customerCard.userIndex}${hasPhone ? '  ·  \u2066$phone\u2069' : ''}',
              style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText),
            ),
          ])),
          LavkooIconButtonWidget(
            icon: Icons.delete_outline_rounded,
            label: getTranslated('delete', context)!,
            color: palette.error,
            onTap: () => cartController.removeCartItem(index),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.receipt_long_outlined, size: 20),
              label: Text('${getTranslated('items', context)}: ${customerCard.cart?.length ?? 0}'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => HoldOrderProductListPopup(cart: customerCard.cart),
              ),
            ),
          )),
          Expanded(child: CustomButtonWidget(
            btnTxt: getTranslated('resume', context)!,
            onTap: () {
              cartController.resumeHoldOrder(customerCard, index);
              cartController.getTaxAmount();
              Navigator.of(context).pop();
            },
          )),
        ]),
      ]),
    );
  }
}
