import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';

class AddNewCouponScreen extends StatefulWidget {
  final Coupons? coupons;
  const AddNewCouponScreen({super.key, this.coupons});

  @override
  State<AddNewCouponScreen> createState() => _AddNewCouponScreenState();
}

class _AddNewCouponScreenState extends State<AddNewCouponScreen> {

  TextEditingController couponTitleController = TextEditingController();
  TextEditingController limitController = TextEditingController();
  TextEditingController couponCodeController = TextEditingController();
  TextEditingController discountAmountController = TextEditingController();
  TextEditingController minimumPurchaseController = TextEditingController();
  TextEditingController maximumDiscountController = TextEditingController();

  bool update = false;

  @override
  void initState() {
    update = widget.coupons != null ? true: false;

    if(update){
      couponTitleController.text = widget.coupons!.title!;
      couponCodeController.text = widget.coupons!.code!;
      discountAmountController.text =  widget.coupons?.discountType == 'amount' ?  PriceConverter.convertPriceWithoutSymbol(Get.context!, widget.coupons!.discount) : widget.coupons!.discount.toString();
      minimumPurchaseController.text =  PriceConverter.convertPriceWithoutSymbol(Get.context!, widget.coupons!.minPurchase);
      limitController.text = widget.coupons!.limit.toString();
      maximumDiscountController.text =   PriceConverter.convertPriceWithoutSymbol(Get.context!, widget.coupons!.maxDiscount);
      Provider.of<CouponController>(context, listen: false).startDate = DateTime.parse(widget.coupons!.startDate!);
      Provider.of<CouponController>(context, listen: false).endDate = DateTime.parse(widget.coupons!.expireDate!);
    } else {
      Provider.of<CouponController>(context, listen: false).clearCouponData();
    }
    Provider.of<CouponController>(context, listen: false).getCouponCustomerList(context,'');
    if(Provider.of<CouponController>(context, listen: false).customerSelectedName == ''){
      Provider.of<CouponController>(context, listen: false).searchCustomerController.text = 'All Customer';
      Provider.of<CouponController>(context, listen: false).setCustomerInfo( 0,  'All Customer', false);
    }
    super.initState();
  }
  void _generateCode() {
    const chars = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
    Random rnd = Random();
    String getRandomString(int length) => String.fromCharCodes(Iterable.generate(
        length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
    couponCodeController.text = getRandomString(10);
  }

  void _submit(CouponController coupon) {
    String? couponType = coupon.selectedCouponType;
    int? customerId = coupon.selectedCustomerIdForCoupon;
    String couponTitle = couponTitleController.text.trim();
    String couponCode = couponCodeController.text.trim();
    String limit = limitController.text.trim();
    String? discountType = coupon.discountTypeName;
    String discountAmount = discountAmountController.text.trim();
    String minimumPurchase = minimumPurchaseController.text.trim();
    String maxDiscount = maximumDiscountController.text.trim();
    String? startDate =  coupon.dateFormat.format(coupon.startDate?? DateTime.now()).toString();
    String? endDate =  coupon.dateFormat.format(coupon.endDate?? DateTime.now()).toString();


    if(couponTitle.isEmpty){
      showCustomSnackBarWidget(getTranslated('coupon_title_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(couponCode.isEmpty){
      showCustomSnackBarWidget(getTranslated('coupon_code_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(limit.isEmpty){
      showCustomSnackBarWidget(getTranslated('limit_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(discountAmount.isEmpty && coupon.selectedCouponType == 'discount_on_purchase'){
      showCustomSnackBarWidget(getTranslated('amount_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(minimumPurchase.isEmpty){
      showCustomSnackBarWidget(getTranslated('minimum_purchase_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(couponType != 'free_delivery' && maxDiscount.isEmpty && coupon.discountTypeName == 'percentage'){
      showCustomSnackBarWidget(getTranslated('max_discount_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(coupon.startDate == null && !update){
      showCustomSnackBarWidget(getTranslated('start_date_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(coupon.endDate == null && !update){
      showCustomSnackBarWidget(getTranslated('end_date_is_required', context), context, sanckBarType: SnackBarType.warning);
    }else if(coupon.startDate != null && coupon.endDate != null && coupon.endDate!.isBefore(coupon.startDate!)){
      showCustomSnackBarWidget(getTranslated('end_date_should_not_before_start_date', context), context, sanckBarType: SnackBarType.warning);
    }else if( couponType != 'free_delivery' && coupon.discountTypeName == 'percentage' && double.parse(discountAmount) > 100){
      showCustomSnackBarWidget(getTranslated('discount_amount_should_be_less_then', context), context, sanckBarType: SnackBarType.warning);
    }else if (couponType != 'free_delivery' && coupon.discountTypeName == 'amount' && double.parse(discountAmountController.text) > double.parse(minimumPurchaseController.text)) {
      showCustomSnackBarWidget(getTranslated('minimum_purchase_amount_should_be_greater_than_the_discount_amount', context), context, sanckBarType: SnackBarType.warning);
    } else{
      Coupons coupons = Coupons(
        id: update? widget.coupons!.id: null,
        title: couponTitle,
        couponType: couponType,
        customerId: customerId,
        code: couponCode,
        limit: double.parse(limit),
        discountType: discountType,
        discount: coupon.selectedCouponType == 'discount_on_purchase'?double.parse(discountAmount):0,
        minPurchase: double.parse(minimumPurchase),
        maxDiscount: maxDiscount.isNotEmpty? double.parse(maxDiscount) : 0,
        startDate: startDate,
        expireDate: endDate
      );
      coupon.addNewCoupon(context, coupons, update);
    }
  }

  CustomTextFieldWidget _text(TextEditingController controller, String name, String hint, {bool isLast = false, bool isCount = false}) => CustomTextFieldWidget(
    formProduct: true,
    required: true,
    border: true,
    isAmount: controller != couponTitleController,
    textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
    textInputType: isCount ? TextInputType.number : null,
    inputFormatters: isCount ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly] : null,
    controller: controller,
    labelText: name,
    hintText: hint,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('coupon_setup', context)),
      body: Consumer<CouponController>(
        builder: (context, coupon, _) {
          final bool isDiscount = coupon.selectedCouponType == 'discount_on_purchase';

          return Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: [
                LavkooGroupWidget(
                  title: getTranslated('what_the_coupon_gives', context)!,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    LavkooFilterPartWidget(title: getTranslated('coupon_type', context)!, children: [
                      for (final String type in coupon.couponTypeList)
                        ChoiceChip(
                          label: Text(getTranslated(type, context)!),
                          selected: coupon.selectedCouponType == type,
                          onSelected: (_) => coupon.setSelectedCouponType(type),
                        ),
                    ]),
                    if (isDiscount) ...[
                      const SizedBox(height: 16),
                      LavkooFilterPartWidget(title: getTranslated('discount_type', context)!, children: [
                        for (final String type in coupon.discountTypeList)
                          ChoiceChip(
                            label: Text(getTranslated(type, context)!),
                            selected: coupon.discountTypeName == type,
                            onSelected: (_) => coupon.setSelectedDiscountNameType(type),
                          ),
                      ]),
                      const SizedBox(height: 18),
                      _text(discountAmountController, getTranslated('discount_amount', context)!, getTranslated('discount_amount_hint', context)!),
                      if (coupon.discountTypeName == 'percentage') ...[
                        const SizedBox(height: 14),
                        _text(maximumDiscountController, getTranslated('maximum_discount', context)!, getTranslated('minimum_purchase_hint', context)!),
                      ],
                    ],
                  ]),
                ),

                LavkooGroupWidget(
                  title: getTranslated('its_name_and_code', context)!,
                  child: Column(children: [
                    _text(couponTitleController, getTranslated('coupon_title', context)!, getTranslated('coupon_title_hint', context)!),
                    const SizedBox(height: 14),
                    CustomTextFieldWidget(
                      formProduct: true,
                      required: true,
                      controller: couponCodeController,
                      border: true,
                      textInputAction: TextInputAction.next,
                      textInputType: TextInputType.text,
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]'))],
                      labelText: getTranslated('coupon_code', context),
                      hintText: getTranslated('coupon_code_example', context),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: _generateCode,
                        icon: const Icon(Icons.casino_outlined, size: 19),
                        label: Text(getTranslated('generate_code', context)!),
                      ),
                    ),
                  ]),
                ),

                LavkooGroupWidget(
                  title: getTranslated('who_may_use_it', context)!,
                  child: Column(children: [
                    LavkooTapFieldWidget(
                      label: getTranslated('select_customer', context)!,
                      value: coupon.searchCustomerController.text == 'All Customer' ? getTranslated('all_customer', context) : coupon.searchCustomerController.text,
                      icon: Icons.search_rounded,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerSearchScreen(isCoupon: true))),
                    ),
                    const SizedBox(height: 14),
                    _text(minimumPurchaseController, getTranslated('minimum_purchase', context)!, getTranslated('minimum_purchase_hint', context)!),
                    const SizedBox(height: 14),
                    _text(limitController, getTranslated('limit_for_same_user', context)!, getTranslated('limit_user_hint', context)!, isCount: true, isLast: true),
                  ]),
                ),

                LavkooGroupWidget(
                  title: getTranslated('when_it_works', context)!,
                  child: Row(children: [
                    Expanded(child: LavkooTapFieldWidget(
                      label: getTranslated('start_date', context)!,
                      value: coupon.startDate == null ? null : coupon.dateFormat.format(coupon.startDate!),
                      placeholder: getTranslated('select_date', context),
                      icon: Icons.calendar_today_outlined,
                      isRequired: true,
                      onTap: () => coupon.selectDate("start", context),
                    )),
                    const SizedBox(width: 10),
                    Expanded(child: LavkooTapFieldWidget(
                      label: getTranslated('expire_date', context)!,
                      value: coupon.endDate == null ? null : coupon.dateFormat.format(coupon.endDate!),
                      placeholder: getTranslated('select_date', context),
                      icon: Icons.calendar_today_outlined,
                      isRequired: true,
                      onTap: () => coupon.selectDate("end", context),
                    )),
                  ]),
                ),
              ]),
            ),
            LavkooBottomBarWidget(children: [
              LavkooBusyButtonWidget(
                text: getTranslated(update ? 'update' : 'submit', context)!,
                isBusy: coupon.isAdd,
                onPressed: () => _submit(coupon),
              ),
            ]),
          ]);
        }
      ),
    );
  }
}
