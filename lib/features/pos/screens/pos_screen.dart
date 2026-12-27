import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/offline_sales_banner.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/coupon_discount_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/place_order_body.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_order_answer.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/extra_discount_and_coupon_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/paid_amount_field_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_appbar_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/add_new_customer_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/cart_pricing_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/confirm_purchase_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/coupon_apply_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/item_card_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_no_product_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';


class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => PosScreenState();
}

class PosScreenState extends State<PosScreen> {

  final ScrollController _scrollController = ScrollController();
  double subTotal = 0;
  double productDiscount = 0;
  double total = 0;
  double payable = 0;
  double couponAmount = 0;
  double extraDiscountAmount = 0;
  double productTax = 0;
  double extraDiscount = 0;
  double payableWithoutExDiscount = 0;
  double includeTax = 0;
  bool hasDigitalProduct = false;

  int userId = 0;
  String customerName = '';
  final List<String> _paymentVia = ["cash", "card"];

  final TextEditingController _paidAmountController = TextEditingController();
  final FocusNode _paidAmountNode = FocusNode();
  bool isNotSet = true;


  @override
  void initState() {
    super.initState();


    final cartController = Provider.of<CartController>(context, listen: false);
    final customerController = Provider.of<CustomerController>(context, listen: false);

    if(cartController.currentCartModel == null) {
      cartController.initTempCartData(isUpdate: false);
    }

    if(Provider.of<CouponDiscountController>(context, listen: false).selectedDiscountType == null ||  Provider.of<CouponDiscountController>(context, listen: false).selectedDiscountType!.isEmpty) {
      Provider.of<CouponDiscountController>(context, listen: false).setSelectedDiscountType('amount');
      Provider.of<CouponDiscountController>(context, listen: false).setDiscountTypeIndex(0, false);
    }

    if(Provider.of<SplashController>(context, listen: false).configModel?.walletStatus ?? false) {
      _paymentVia.add("wallet");
    }

    customerController.getCustomerList('all');

    cartController.clearCardForCancel();
    cartController.extraDiscountController.text = '0';
    cartController.setPaidAmountles(true, isUpdate: false);
    cartController.setUpdatePaidAmount(true, isUpdate: false);
    if(customerController.customerSelectedName == '') {
      cartController.searchCustomerController.text = 'Walk-In Customer';
      customerController.setCustomerInfo(0,  'Walk-In Customer', '', false, 0,  fromInit: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CartController, CustomerController>(builder: (context, cartController, customerController, _) {
      _reckon(context, cartController);

      final List<CartModel> lines = cartController.currentCartModel?.cart ?? <CartModel>[];
      final bool isEmpty = lines.isEmpty;

      return Scaffold(
        appBar: const PosAppbarWidget(),
        bottomNavigationBar: isEmpty ? null : _foot(context, cartController),
        body: ListView(
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const OfflineSalesBanner(),
            const SizedBox(height: 8),
            _customer(context, cartController, customerController),
            if(isEmpty) const PosNoProductWidget()
            else ...[
              LavkooGroupWidget(
                title: '${getTranslated('cart_product_list', context)} (${lines.length})',
                child: Column(children: [
                  for(int index = 0; index < lines.length; index++) ...[
                    if(index > 0) Divider(height: 1, color: LavkooPalette.of(context).border),
                    ItemCartWidget(cartModel: lines[index], index: index, onChanged: () => isNotSet = true),
                  ],
                ]),
              ),
              _bill(context, cartController),
              _payment(context, cartController, customerController),
            ],
          ],
        ),
      );
    });
  }

  /// What the cart comes to. The figures are read by everything that is drawn after it.
  void _reckon(BuildContext context, CartController cartController) {
    hasDigitalProduct = false;
    productDiscount = 0;
    total = 0;
    productTax = 0;
    subTotal = 0;
    includeTax = 0;

    List<CartModel> cartList = [];


    if( cartController.currentCartModel != null && ((cartController.currentCartModel?.cart?.length ?? 0) > 0) ) {
      subTotal = cartController.amount;
      cartList = cartController.currentCartModel?.cart ?? [];

      _calculateCartDetails(cartController, cartList);
    }


    if(cartController.currentCartModel != null) {
      couponAmount = cartController.currentCartModel?.couponAmount ?? 0;
      extraDiscount = cartController.currentCartModel?.extraDiscount ?? 0;
    }

    payableWithoutExDiscount = subTotal - productDiscount - couponAmount;

    extraDiscountAmount =
      Provider.of<CouponDiscountController>(context, listen: false).selectedDiscountType == 'percent' ?
      double.parse(PriceConverter.discountCalculationWithOutSymbol(context, payableWithoutExDiscount, extraDiscount, Provider.of<CouponDiscountController>(context, listen: false).selectedDiscountType, convertCurrency: true)) :
      double.parse(PriceConverter.discountCalculationWithOutSymbol(context, payableWithoutExDiscount, extraDiscount, Provider.of<CouponDiscountController>(context, listen: false).selectedDiscountType, convertCurrency: false));

    total = subTotal - productDiscount - couponAmount - double.tryParse(PriceConverter.reverseConvertPriceWithoutSymbol(context, extraDiscountAmount))! + productTax;

    payable = total;



    if(isNotSet || cartController.updatePaidAmount) {
      _paidAmountController.text = PriceConverter.convertPriceWithoutSymbol(context, payable);
      cartController.setPaidAmountles(false, isUpdate: false);
      if(cartController.updatePaidAmount) {
        cartController.setUpdatePaidAmount(false, isUpdate: false);
      }
      isNotSet = false;
    }
  }

  Widget _customer(BuildContext context, CartController cartController, CustomerController customerController) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = PosCustomerId.isWalkIn(customerController.customerId)
        ? getTranslated('walk_in_customer', context) ?? ''
        : customerController.customerSelectedName ?? '';
    final String mobile = customerController.customerSelectedMobile ?? '';
    final bool hasMobile = mobile != 'NULL' && mobile != '' && cartController.containsNumberExceptZero(mobile);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerSearchScreen())),
      child: Row(children: [
        Icon(Icons.person_outline_rounded, color: palette.primary),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated('customer_information', context) ?? '',
            style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText),
          ),
          Text(name,
            semanticsLabel: '${getTranslated('name', context)}: $name',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 15.5, color: palette.text),
          ),
          if(hasMobile) Text(mobile,
            semanticsLabel: '${getTranslated('phone_no', context)}: $mobile',
            textDirection: TextDirection.ltr,
            style: robotoRegular.copyWith(fontSize: 13.5, color: palette.mutedText),
          ),
        ])),
        LavkooIconButtonWidget(
          icon: Icons.person_add_alt_1_outlined,
          label: getTranslated('add_new_customer', context) ?? '',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddNewCustomerScreen())),
        ),
      ]),
    );
  }

  Widget _bill(BuildContext context, CartController cartController) {
    return LavkooGroupWidget(
      title: getTranslated('bill_summery', context) ?? '',
      trailing: TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: LavkooPalette.of(context).primary, textStyle: robotoMedium.copyWith(fontSize: 13.5)),
        icon: const Icon(Icons.percent_rounded, size: 18),
        label: Text(getTranslated('edit_discount', context) ?? ''),
        onPressed: () => showDialog<bool>(
          context: context,
          builder: (_) => ExtraDiscountAndCouponDialogWidget(payable: payableWithoutExDiscount),
        ),
      ),
      child: Column(children: [
        PricingWidget(title: getTranslated('subtotal', context), amount: PriceConverter.convertPrice(context, subTotal+includeTax)),
        PricingWidget(title: getTranslated('product_discount', context), amount: PriceConverter.convertPrice(context,productDiscount)),
        PricingWidget(title: getTranslated('coupon_discount', context), amount: PriceConverter.convertPrice(context,couponAmount),
          isCoupon: true, onTap: () {
            showAnimatedDialogWidget(
              context,
              CouponDialogWidget(extraDiscountAmount: extraDiscountAmount, productDiscountAmount: productDiscount),
              dismissible: false,
              isFlip: false
            );
          }
        ),
        PricingWidget(title: getTranslated('extra_discount', context), amount: PriceConverter.discountCalculation(context,
            subTotal, extraDiscountAmount, 'amount')),
        PricingWidget(title: getTranslated('vat', context), amount: PriceConverter.convertPrice(context, cartController.modifiedCart?.totalTaxAmount ?? 0)),
      ]),
    );
  }

  Widget _payment(BuildContext context, CartController cartController, CustomerController customerController) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int ways = (customerController.customerId != 0 && !customerController.customerSelectedName!.contains('Walk')) ? _paymentVia.length : 2;
    final bool isWalletShort = cartController.paymentTypeIndex ==2 && !customerController.checkWalletAmount(customerController.customerId, payable);

    return LavkooGroupWidget(
      title: getTranslated('paid_by', context) ?? '',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LavkooChoicesWidget<int>(
          padding: EdgeInsets.zero,
          choices: <int, String>{
            for(int index = 0; index < ways; index++) index: getTranslated(_paymentVia[index], context) ?? _paymentVia[index],
          },
          chosen: cartController.paymentTypeIndex,
          onChosen: (int index) {
            cartController.setPaymentTypeIndex(index, true);
            _paidAmountController.text = PriceConverter.convertPriceWithoutSymbol(context, payable);
          },
        ),
        const SizedBox(height: 16),
        if(isWalletShort) LavkooNoticeWidget(
          icon: Icons.account_balance_wallet_outlined,
          color: palette.error,
          child: Text(getTranslated('insufficient_balance', context) ?? ''),
        ),
        Row(children: [
          Expanded(child: Text(getTranslated('paid_amount', context) ?? '',
            style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text),
          )),
          const SizedBox(width: 12),
          SizedBox(width: 170, child: PaidAmountFieldWidget(
            controller: _paidAmountController,
            focusNode: _paidAmountNode,
            isEnabled: cartController.paymentTypeIndex == 0,
            isPaidAmountLess: cartController.isPaidAmountLess,
            onChanged: (value) {
              double? amount = double.tryParse(value);

              if((amount! >= total)) {
                cartController.setPaidAmountles(false);
              }

              if ((amount < double.parse(PriceConverter.convertPriceWithoutSymbol(context, total))) && !cartController.isPaidAmountLess) {
                cartController.setPaidAmountles(true);
              }
            },
          )),
        ]),
        const SizedBox(height: 8),
        LavkooFactWidget(name: getTranslated('change_amount', context) ?? '', value: getChangeAmount(context), isStrong: true),
      ]),
    );
  }

  /// The total and what can be done with the sale, in reach however long the cart is.
  Widget _foot(BuildContext context, CartController cartController) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return DecoratedBox(
      decoration: LavkooShape.bar(context),
      child: SafeArea(top: false, child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated('total', context) ?? '', style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
              FittedBox(fit: BoxFit.scaleDown, child: Text(PriceConverter.convertPrice(context, total),
                style: robotoBold.copyWith(fontSize: 24, height: 1.3, color: palette.text),
              )),
            ])),
            LavkooIconButtonWidget(
              icon: Icons.delete_sweep_outlined,
              label: getTranslated('clear', context) ?? '',
              color: palette.error,
              onTap: cartController.isLoading ? null : () {
                subTotal = 0; productDiscount = 0; total = 0; payable = 0; couponAmount = 0; extraDiscountAmount = 0; productTax = 0;
                cartController.resetUserCard();
              },
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: palette.primary,
                backgroundColor: palette.primary.withValues(alpha: .07),
                minimumSize: const Size(0, LavkooShape.touch),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                textStyle: robotoMedium.copyWith(fontSize: 14),
              ),
              icon: const Icon(Icons.pause_rounded, size: 20),
              label: Text(getTranslated('hold', context) ?? ''),
              onPressed: cartController.isLoading ? null : () {
                if((cartController.currentCartModel?.cart?.length ?? 0) <= 0) {
                  showCustomSnackBarWidget(getTranslated('no_item_in_your_cart', context)!, context);
                } else {
                  cartController.addToHoldUserList();
                  cartController.removeModifiedTax();
                }
              },
            ),
          ]),
          const SizedBox(height: 10),
          cartController.isLoading
              ? const SizedBox(height: LavkooShape.touch, child: Center(child: SizedBox.square(dimension: 25, child: CircularProgressIndicator(strokeWidth: 2))))
              : CustomButtonWidget(
                  btnTxt: getTranslated('place_order', context),
                  textSize: 16,
                  onTap: () => _placeOrder(context, cartController),
                ),
        ]),
      )),
    );
  }

  void _placeOrder(BuildContext context, CartController cartController) {
    CustomerController customerController = Provider.of<CustomerController>(context, listen: false);

    if(hasDigitalProduct && PosCustomerId.isWalkIn(customerController.customerId)) {
      showCustomSnackBarWidget(getTranslated('orders_with_digital_products', context), context, sanckBarType: SnackBarType.warning);
    } else if((cartController.paymentTypeIndex == 0 && cartController.isPaidAmountLess)) {
      showCustomSnackBarWidget(getTranslated('paid_amount_cannot_less_then_order_amount', context), context, sanckBarType: SnackBarType.warning);
    } else if(double.tryParse(_paidAmountController.text) ==0){
      showCustomSnackBarWidget(getTranslated('paid_amount_cannot_zero', context), context, sanckBarType: SnackBarType.warning);
    } else if (cartController.paymentTypeIndex ==2 && !customerController.checkWalletAmount(customerController.customerId, payable)) {
      showCustomSnackBarWidget(getTranslated('your_wallet_balance_is_less_then_order_amount', context), context, sanckBarType: SnackBarType.warning);
    } else if((cartController.currentCartModel?.cart?.length ?? 0) <= 0)  {
      showCustomSnackBarWidget(getTranslated('please_select_at_least_one_product', context), context);
    }
    else{
      showAnimatedDialogWidget(context,
        ConfirmPurchaseDialogWidget(
          onYesPressed: cartController.isLoading ? null : () {
            List<Cart> carts = [];
            productDiscount = 0;
            for (int index = 0; index < (cartController.currentCartModel?.cart?.length ?? 0); index++) {
              CartModel cart = cartController.currentCartModel!.cart![index];
              double? digitalVPrice = cart.digitalVariationPrice;
              carts.add(Cart(
                cart.product!.id.toString(),
                cart.price.toString(),
                cart.product!.discountType == 'flat'?
                productDiscount + cart.product!.discount! : productDiscount + ((cart.product!.discount!/100)* (digitalVPrice ?? cart.product!.unitPrice!)),
                cart.quantity,
                cart.variant,
                cart.varientKey,
                cart.digitalVariationPrice,
                cart.variation !=null ?
                [cart.variation] : [],
              ));
            }


            PlaceOrderBody placeOrderBody = onPlaceOrder(paidAmount: _paidAmountController.text, amountDue: payable);

            cartController.placeOrder(Get.context!, placeOrderBody).then((value) {
              // A refusal comes with a 200 too, and the cart a refused sale keeps must keep its priced lines: the retry is sent with them.
              if(PosOrderAnswer.isPlacedAnswer(statusCode: value.response?.statusCode, data: value.response?.data)) {
                couponAmount = 0;
                extraDiscountAmount = 0;
                cartController.removeModifiedTax();
              }
            });

          }
        ),
       dismissible: false, isFlip: false
      );
    }
  }


  String getChangeAmount(BuildContext context) {
    final paidAmountText = _paidAmountController.text;

    final reversedPaidAmountStr = PriceConverter.reverseConvertPriceWithoutSymbol(
      context,
      double.tryParse(paidAmountText),
      removeDecimalPoint: false,
    );

    final reversedPaidAmount = double.tryParse(reversedPaidAmountStr) ?? 0.0;
    final totalAmount = double.tryParse(total.toString()) ?? 0.0;

    return _sanitizeNegativeZero(PriceConverter.convertPrice(context, reversedPaidAmount - totalAmount));
  }


  void _calculateCartDetails(CartController cartController, List<CartModel> cartList) {
    for (var cartItem in cartList) {
      double productUnitPrice = _getProductUnitPrice(cartItem);
      int productQuantity = cartItem.quantity ?? 0;

      /// Product Discount
      if (cartItem.product?.clearanceSale != null && cartItem.product?.clearanceSale?.isActive == 1) {
        productDiscount += _calculateClearanceDiscount(cartItem, productUnitPrice, productQuantity);
      } else {
        productDiscount += _calculateDiscount(cartItem, productUnitPrice, productQuantity);
      }

      /// Tax Calculation
      // if (cartItem.product?.taxModel == "exclude") {
      //   productTax += ((cartItem.product?.tax ?? 0) / 100) * productUnitPrice * productQuantity;
      // } else if (cartItem.product?.taxModel == "include") {
      //   double _includeTax = cartController.calculateIncludedTax(
      //     (productUnitPrice * productQuantity),
      //     (cartItem.product?.tax ?? 0),
      //   );
      //   productTax += _includeTax;
      //   includeTax += _includeTax;
      // }
      productTax = cartController.modifiedCart?.totalTaxAmount ?? 0;

      /// Check for Digital Product
      if (cartItem.product?.productType == 'digital' && !hasDigitalProduct) {
        hasDigitalProduct = true;
      }
    }
  }


  double _calculateClearanceDiscount(CartModel cartItem, double unitPrice, int quantity) {
    if (cartItem.product?.clearanceSale != null && cartItem.product?.clearanceSale?.isActive == 1) {
      double discountAmount = cartItem.product?.clearanceSale?.discountAmount ?? 0;

      return (cartItem.product!.clearanceSale?.discountType == 'flat')
        ? discountAmount * quantity
        : (discountAmount / 100) * unitPrice * quantity;
    }
    return 0;
  }


  double _calculateDiscount(CartModel cartItem, double unitPrice, int quantity) {
    double discountAmount = cartItem.product?.discount ?? 0;

    if (cartItem.product!.discountType == 'flat') {
      return discountAmount * quantity;
    } else {
      return (discountAmount / 100) * unitPrice * quantity;
    }
  }


  double _getProductUnitPrice (CartModel cartModel) {
    double unitPrice = 0;

    if(cartModel.variation != null) {
      unitPrice = cartModel.variation!.price!;
    } else if (cartModel.digitalVariationPrice != null) {
      unitPrice = cartModel.digitalVariationPrice!;
    } else {
      unitPrice = cartModel.price ?? 0;
    }
    return unitPrice;
  }


  String _sanitizeNegativeZero(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9\.-]'), '');

    final numValue = double.tryParse(cleaned) ?? 0.0;

    if (numValue == 0.0) {
      return value.replaceFirst('-', '');
    }
    return value;
  }
}

PlaceOrderBody onPlaceOrder({String? paidAmount, double? amountDue}) {
  CartController cartController = Provider.of<CartController>(Get.context!,listen: false);
  CustomerController customerController = Provider.of<CustomerController>(Get.context!,listen: false);
  CouponDiscountController couponDiscountController = Provider.of<CouponDiscountController>(Get.context!,listen: false);

  List<Cart> carts = [];
  double productDiscount = 0;

  double extraDiscount = cartController.currentCartModel?.extraDiscount ?? 0;
  double subTotal = cartController.amount;

  double extraDiscountAmount =
  Provider.of<CouponDiscountController>(Get.context!, listen: false).selectedDiscountType == 'percent' ?
  double.parse(PriceConverter.discountCalculationWithOutSymbol(Get.context!, subTotal, extraDiscount, Provider.of<CouponDiscountController>(Get.context!, listen: false).selectedDiscountType, convertCurrency: true)) :
  double.parse(PriceConverter.discountCalculationWithOutSymbol(Get.context!, subTotal, extraDiscount, Provider.of<CouponDiscountController>(Get.context!, listen: false).selectedDiscountType, convertCurrency: false));


  for (int index = 0; index < (cartController.currentCartModel?.cart?.length ?? 0); index++) {
    CartModel cart = cartController.currentCartModel!.cart![index];
    double? digitalVPrice = cart.digitalVariationPrice;
    carts.add(Cart(
      cart.product!.id.toString(),
      cart.price.toString(),
      cart.product!.discountType == 'flat'?
      productDiscount + cart.product!.discount! : productDiscount + ((cart.product!.discount!/100)* (digitalVPrice ?? cart.product!.unitPrice!)),
      cart.quantity,
      cart.variant,
      cart.varientKey,
      cart.digitalVariationPrice,
      cart.variation !=null ?
      [cart.variation] : [],
    ));
  }



  PlaceOrderBody placeOrderBody = PlaceOrderBody(
    cart: carts,
    couponDiscountAmount: cartController.couponCodeAmount,
    couponCode: cartController.currentCartModel?.couponCode,
    couponAmount: cartController.currentCartModel?.couponAmount,
    orderAmount: double.tryParse(PriceConverter.convertPriceWithoutSymbol(Get.context!, cartController.amount)),
    userId:  PosCustomerId.forServer(customerController.customerId),
    extraDiscountType: couponDiscountController.selectedDiscountType,
    paymentMethod: cartController.paymentTypeIndex == 0 ? 'cash' : cartController.paymentTypeIndex == 1 ? 'card' : 'wallet' ,
    extraDiscount: couponDiscountController.extraDiscountController.text.trim().isEmpty ? 0.0 :
    couponDiscountController.selectedDiscountType == 'percent' ? cartController.currentCartModel?.extraDiscount :
    extraDiscountAmount,
    totalTaxAmount: cartController.modifiedCart?.totalTaxAmount ?? 0,
    paidAmount: paidAmount != null ? double.tryParse(paidAmount) : null,
    amountDue: amountDue,
    modifiedCart: cartController.modifiedCart?.modifiedCart,
  );

  return placeOrderBody;
}



double getPayableWithExtraDiscount() {
  CartController cartController = Provider.of<CartController>(Get.context!,listen: false);
  double productDiscount = 0;


  for (int index = 0; index < (cartController.currentCartModel?.cart?.length ?? 0); index++) {
    CartModel cartItem = cartController.currentCartModel!.cart![index];
    double productUnitPrice = _getProductUnitPrice(cartItem);

    if (cartItem.product?.clearanceSale != null && cartItem.product?.clearanceSale?.isActive == 1) {
      productDiscount += _calculateClearanceDiscount(cartItem, productUnitPrice, cartItem.quantity ?? 0);
    } else {
      productDiscount += _calculateDiscount(cartItem, productUnitPrice, cartItem.quantity ?? 0);
    }

  }

  return (cartController.amount - productDiscount);
}


double _calculateClearanceDiscount(CartModel cartItem, double unitPrice, int quantity) {
  if (cartItem.product?.clearanceSale != null && cartItem.product?.clearanceSale?.isActive == 1) {
    double discountAmount = cartItem.product?.clearanceSale?.discountAmount ?? 0;

    return (cartItem.product!.clearanceSale?.discountType == 'flat')
        ? discountAmount * quantity
        : (discountAmount / 100) * unitPrice * quantity;
  }
  return 0;
}


double _calculateDiscount(CartModel cartItem, double unitPrice, int quantity) {
  double discountAmount = cartItem.product?.discount ?? 0;

  if (cartItem.product!.discountType == 'flat') {
    return discountAmount * quantity;
  } else {
    return (discountAmount / 100) * unitPrice * quantity;
  }
}

double _getProductUnitPrice (CartModel cartModel) {
  double unitPrice = 0;

  if(cartModel.variation != null) {
    unitPrice = cartModel.variation!.price!;
  } else if (cartModel.digitalVariationPrice != null) {
    unitPrice = cartModel.digitalVariationPrice!;
  } else {
    unitPrice = cartModel.price ?? 0;
  }
  return unitPrice;
}

