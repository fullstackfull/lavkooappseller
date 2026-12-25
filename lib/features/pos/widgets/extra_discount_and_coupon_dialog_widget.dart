import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_question_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart' show SnackBarType, showCustomSnackBarWidget;
import 'package:syriacosmeticsmanger/features/pos/controllers/coupon_discount_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';

class ExtraDiscountAndCouponDialogWidget extends StatelessWidget {
  final double payable;
  const ExtraDiscountAndCouponDialogWidget({super.key, required this.payable});

  @override
  Widget build(BuildContext context) {
    return Consumer<CouponDiscountController>(
      builder: (context, couponDiscountController, _) {
        final bool isAmountDiscount = couponDiscountController.discountTypeIndex == 0;

        return LavkooQuestionWidget(
          title: getTranslated('extra_discount', context),
          no: getTranslated('cancel', context),
          yes: getTranslated('apply', context),
          onYes: () async {
                    if((double.tryParse(couponDiscountController.extraDiscountController.text) ?? 0) <= 0) {
                      Navigator.pop(Get.context!);
                      showCustomSnackBarWidget(getTranslated('discount_amount_must_be_grater_then', Get.context!), Get.context!, sanckBarType: SnackBarType.warning, isToaster: true);
                    } else {

                      couponDiscountController.applyCouponCodeAndExtraDiscount(context, payable);
                      await Future.delayed(const Duration(milliseconds: 500));
                      Provider.of<CartController>(Get.context!, listen: false).setUpdatePaidAmount(true, isUpdate: true);
                      Navigator.pop(Get.context!);
                    }
          },
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated('discount_type', context) ?? ''),
            const SizedBox(height: 8),
            LavkooChoicesWidget<String>(
              padding: EdgeInsets.zero,
              choices: <String, String>{
                for(final String type in <String>['amount', 'percent']) type: getTranslated(type, context) ?? type,
              },
              chosen: isAmountDiscount ? 'amount' : 'percent',
              onChosen: (String value) {
                couponDiscountController.setSelectedDiscountType(value);
                couponDiscountController.setDiscountTypeIndex(value == 'amount' ? 0 : 1, true);
                Provider.of<CartController>(context, listen: false).getTaxAmount();
              },
            ),
            const SizedBox(height: 16),
            Text(getTranslated(isAmountDiscount ? 'discount_amount' : 'discount_percentage', context) ?? ''),
            const SizedBox(height: 8),
            CustomTextFieldWidget(
                  hintText: getTranslated('discount_hint', context),
                  controller: couponDiscountController.extraDiscountController,
                  textInputType: MarketMoney.keyboardType(outsideMarket: TextInputType.number),
                  border: true,
                  maxSize: couponDiscountController.discountTypeIndex == 1? 2 : null,
                  isAmount: !isAmountDiscount || MarketMoney.current() == null,
                  inputFormatters: isAmountDiscount ? MarketMoney.inputFormatters() : null,
                ),
          ]),
        );
      }
    );
  }
}
