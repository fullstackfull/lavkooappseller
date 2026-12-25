import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_question_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/coupon_discount_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';

class CouponDialogWidget extends StatelessWidget {
  final double extraDiscountAmount;
  final double productDiscountAmount;
  const CouponDialogWidget({super.key, required this.extraDiscountAmount, required this.productDiscountAmount});

  @override
  Widget build(BuildContext context) {
    return Consumer<CouponDiscountController>(
      builder: (context, couponDiscountController, _) {
        CartController cartController = Provider.of<CartController>(context, listen: false);

        return LavkooQuestionWidget(
          title: getTranslated('coupon_code', context),
          no: getTranslated('cancel', context),
          yes: getTranslated('apply', context),
          onYes: () {
                      CustomerController customerController = Provider.of<CustomerController>(context, listen: false);

                      if(couponDiscountController.couponController.text.trim().isNotEmpty){
                        couponDiscountController.getCouponDiscount(
                          context,
                          couponDiscountController.couponController.text.trim(),
                          customerController.customerId,
                          cartController.amount - productDiscountAmount,
                          extraDiscountAmount
                        );
                      }
                      Navigator.pop(context);
          },
          child: CustomTextFieldWidget(
            hintText: getTranslated('coupon_code_hint', context),
            controller: couponDiscountController.couponController,
            border: true,
          ),
        );
      }
    );
  }
}
