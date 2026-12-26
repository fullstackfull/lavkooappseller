import 'dart:math';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/customer_body.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/place_order_body.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_idempotency_key.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_order_answer.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_screen.dart';

class CartController extends ChangeNotifier{
  final CartServiceInterface cartServiceInterface;
  CartController({required this.cartServiceInterface});


  List<CartModel> _cartList = [];
  List<CartModel> get cartList => _cartList;
  double _amount = 0.0;
  double get amount => _amount;
  double _productDiscount = 0.0;
  double get productDiscount => _productDiscount;

  final double _productTax = 0.0;
  double get productTax => _productTax;
  InvoiceModel? _invoice;
  InvoiceModel? get invoice => _invoice;

  // TemporaryCartListModel(),

  List<TemporaryCartListModel> _customerCartList = [];
  List<TemporaryCartListModel> get customerCartList => _customerCartList;

  TemporaryCartListModel? _currentCartModel;
  TemporaryCartListModel? get currentCartModel => _currentCartModel;

  double _discountOnProduct = 0;
  double get discountOnProduct => _discountOnProduct;

  double _totalTaxAmount = 0;
  double get totalTaxAmount => _totalTaxAmount;

  bool _isPaidAmountLess = true;
  bool get isPaidAmountLess => _isPaidAmountLess;

  bool _isUpdatePaidAmount = true;
  bool get updatePaidAmount => _isUpdatePaidAmount;

  final TextEditingController _collectedCashController = TextEditingController();
  TextEditingController get collectedCashController => _collectedCashController;

  final TextEditingController _customerWalletController = TextEditingController();
  TextEditingController get customerWalletController => _customerWalletController;

  final TextEditingController _extraDiscountController = TextEditingController();
  TextEditingController get extraDiscountController => _extraDiscountController;

  final double _returnToCustomerAmount = 0 ;
  double get returnToCustomerAmount => _returnToCustomerAmount;

  double? _couponCodeAmount = 0;
  double? get couponCodeAmount =>_couponCodeAmount;

  double _extraDiscountAmount = 0;
  double get extraDiscountAmount =>_extraDiscountAmount;

  final int _discountTypeIndex = 0;
  int get discountTypeIndex => _discountTypeIndex;


  final String _selectedDiscountType = '';
  String? get selectedDiscountType => _selectedDiscountType;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  final List<bool> _isSelectedList = [];
  List<bool> get isSelectedList => _isSelectedList;

  List<int?> _customerIds = [0];
  List<int?> get customerIds => _customerIds;

  List<CartModel>? _existInCartList;
  List<CartModel>? get existInCartList =>_existInCartList;

  final TextEditingController _searchCustomerController = TextEditingController();
  TextEditingController get searchCustomerController => _searchCustomerController;


  double _customerBalance = 0.0;
  double get customerBalance=> _customerBalance;
  int cartIndex = 0;

  PlaceOrderBody? modifiedCart;

  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);


  int _paymentTypeIndex = 0;
  int get paymentTypeIndex => _paymentTypeIndex;
  void setPaymentTypeIndex(int index, bool notify) {
    _paymentTypeIndex = index;
    if(notify) {
      notifyListeners();
    }
  }



  void applyCouponCodeAndExtraDiscount(BuildContext context, double payable) {
    _extraDiscountAmount = 0;
    String extraDiscount = _extraDiscountController.text.trim();
    _extraDiscountAmount = double.parse(extraDiscount);

    double extraDiscountPercent = double.parse(PriceConverter.discountCalculationWithOutSymbol(context, amount, _extraDiscountAmount, _selectedDiscountType));

    if(_selectedDiscountType == 'percent' ?
    extraDiscountPercent > double.tryParse(PriceConverter.convertPriceWithoutSymbol(Get.context!, payable))! :
    _extraDiscountAmount >  double.tryParse(PriceConverter.convertPriceWithoutSymbol(Get.context!, payable))!
    ) {
      showCustomSnackBarWidget(getTranslated('discount_cant_greater_than_order_amount', Get.context!), Get.context!, sanckBarType: SnackBarType.warning, isToaster: true, );
    }else{
      _currentCartModel?.extraDiscount = _extraDiscountAmount;
      showCustomSnackBarWidget(getTranslated('extra_discount_added_successfully', Get.context!), Get.context!, isToaster: true, isError: false);
    }
    notifyListeners();
  }

  void addToCart(BuildContext context, CartModel cartModel, {bool decreaseQuantity= false, bool updateToCart = false}) {

    _amount = 0;

    // The first product of a session is added from the product list, before the cart's own screen was ever opened.
    _currentCartModel ??= getInitialTempCartData();

    if(_currentCartModel != null) {
      _currentCartModel?.couponAmount = 0;
      _currentCartModel?.extraDiscount = 0;
      _extraDiscountController.text = '';
      _extraDiscountAmount = 0;
    }


    bool exists = _currentCartModel!.cart!.any((cart) {
      return cart.product!.id == cartModel.product!.id &&
          ((cartModel.varientKey == null && cart.variant == cartModel.variant) ||
              (cartModel.varientKey != null && cart.varientKey == cartModel.varientKey));
    });


    if(exists && updateToCart) {
      updateCart(context, cartModel);
      _debounce.run(() {
        getTaxAmount();
      });
    } else if (exists) {
      isExistInCart(context, cartModel, decreaseQuantity: decreaseQuantity);
      _debounce.run(() {
        getTaxAmount();
      });
    } else {
      _currentCartModel!.cart!.add(cartModel);
      calculateTotalAmount();
      _debounce.run(() {
        getTaxAmount();
      });
      showCustomSnackBarWidget(getTranslated('added_cart_successfully', context),context ,isToaster: true, isError: false);
    }
    notifyListeners();

  }




  void calculateHoldOrderPrice() {
    calculateTotalAmount();
    _isUpdatePaidAmount = true;
    notifyListeners();
  }

  void calculateTotalAmount() {
    _amount = 0;
    if(_currentCartModel?.cart != null && _currentCartModel!.cart!.isNotEmpty) {
      for(int i = 0; i< _currentCartModel!.cart!.length; i++) {
        int? quantity = _currentCartModel!.cart![i].quantity!;
        double unitPrice =  0;
        double includeTax = 0;

        if(_currentCartModel!.cart![i].variation != null) {
          unitPrice = _currentCartModel?.cart?[i].variation?.price ?? 0;
        } else if (_currentCartModel?.cart?[i].varientKey != null) {
          unitPrice = _currentCartModel?.cart?[i].digitalVariationPrice ?? 0;
        } else {
          unitPrice = _currentCartModel?.cart?[i].price ?? 0;
        }

        if (_currentCartModel?.cart?[i].product?.taxModel == "include") {
          includeTax = calculateIncludedTax(unitPrice * quantity, _currentCartModel?.cart?[i].product?.tax ?? 0);
        }

        _amount += (unitPrice * quantity) - includeTax;
      }
    }
  }




  double calculateIncludedTax(double totalPrice, double taxRate) {
    return (totalPrice * taxRate) / 100;
  }



  void setQuantity(BuildContext context, bool isIncrement, int? index, {bool showToaster = false}) {
    if(_currentCartModel != null) {
      _currentCartModel?.couponAmount = 0;
      _currentCartModel?.extraDiscount = 0;
      _extraDiscountController.text = '';
      _extraDiscountAmount = 0;
    }

    if (isIncrement) {
      if(_currentCartModel!.cart![index!].product!.currentStock! > _currentCartModel!.cart![index].quantity! && _currentCartModel!.cart![index].product!.productType == 'physical')
      {
        _amount = 0;
        _currentCartModel!.cart![index].quantity = _currentCartModel!.cart![index].quantity! + 1;

        calculateTotalAmount();
        if(showToaster){
          showCustomSnackBarWidget(getTranslated('quantity_updated', context), context, isToaster: true, isError: false);
        }

      }else if(_currentCartModel!.cart![index].product!.productType == 'digital')
      {
        _amount = 0;
        _currentCartModel!.cart![index].quantity = _currentCartModel!.cart![index].quantity! + 1;

        if(showToaster){
          showCustomSnackBarWidget(getTranslated('quantity_updated', context), context, isToaster: true, isError: false);
        }

        calculateTotalAmount();
      }else{
        showCustomSnackBarWidget(getTranslated('stock_out', context), context, isToaster: true);
      }
    } else {
      _amount = 0;
      if(_currentCartModel!.cart![index!].quantity! > 1){
        showCustomSnackBarWidget(getTranslated('quantity_updated', context), context, isToaster: true, isError: false);
        _currentCartModel!.cart![index].quantity = _currentCartModel!.cart![index].quantity! - 1;

        calculateTotalAmount();
      }else{
        showCustomSnackBarWidget(getTranslated('minimum_quantity_1', context), context, isToaster: true);

        calculateTotalAmount();
      }
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    CartModel cartItem = _currentCartModel!.cart![index];
    int? quantity = _currentCartModel!.cart![index].quantity!;

    double cartItemPrice = calculateBaseAmount(cartItem, quantity);

    if (cartItem.product!.taxModel == "include") {
      final includedTax = calculateIncludedTax(cartItemPrice, cartItem.product!.tax!);
      cartItemPrice -= includedTax;
    }

    _amount -= cartItemPrice;

    if(_currentCartModel != null) {
      _currentCartModel!.couponAmount = 0;
      _currentCartModel!.extraDiscount = 0;
      _extraDiscountController.text = '';
      _extraDiscountAmount = 0;
    }
    _currentCartModel!.cart!.removeAt(index);
    _couponCodeAmount = 0;
    notifyListeners();
  }

  double calculateBaseAmount(CartModel cartItem, int quantity) {
    if (cartItem.variation != null) {
      return cartItem.variation!.price! * quantity;
    } else if (cartItem.varientKey != null) {
      return cartItem.digitalVariationPrice! * quantity;
    } else {
      return cartItem.price! * quantity;
    }
  }

  void removeAllCartList() {
    _cartList =[];
    _customerWalletController.clear();
    _extraDiscountAmount = 0;
    _amount = 0;
    _collectedCashController.clear();
    _customerCartList =[];
    _customerIds = [];
    searchCustomerController.text = 'Walk-In Customer';

    Provider.of<CustomerController>(Get.context!, listen: false).setCustomerInfo(0,  'Walk-In Customer', '', true, 0);
    notifyListeners();
  }



  void updateCart(BuildContext context,CartModel cartModel) {
    String variantKey = getVariantKey(cartModel);

    for(int index = 0; index < (_currentCartModel?.cart?.length ?? 0); index++) {
      if(_currentCartModel?.cart![index].product!.id == cartModel.product!.id && (variantKey != '' ? variantKey == getVariantKey(_currentCartModel!.cart![index]) : true)) {
        _currentCartModel!.cart![index] = cartModel;
      }
    }
  }


  bool isExistInCart(BuildContext context,CartModel cartModel, {bool decreaseQuantity= false}) {
    cartIndex = 0;

    String variantKey = getVariantKey(cartModel);

    for(int index = 0; index < (_currentCartModel?.cart?.length ?? 0); index++) {
      if(_currentCartModel?.cart![index].product!.id == cartModel.product!.id && (variantKey != '' ? variantKey == getVariantKey(_currentCartModel!.cart![index]) : true)) {
        if(decreaseQuantity){
          setQuantity(context, false, index);
          showCustomSnackBarWidget('1 ${getTranslated('item', context)} ${getTranslated('remove_from_cart_successfully', context)}',context, isToaster: true, isError: false);
        }else{
          setQuantity(context, true, index);
          showCustomSnackBarWidget('${getTranslated('added_cart_successfully', context)} ${ _currentCartModel?.cart![index].quantity} ${getTranslated('items', context)}',context, isToaster: true, isError: false);
        }
      }
    }
    return false;
  }

  String getVariantKey(CartModel cartModel) {
    String variantKey = '';

    if (cartModel.variant != null && cartModel.variant != '') {
      return cartModel.variant!;
    } else if (cartModel.varientKey != null && cartModel.varientKey != '') {
      return cartModel.varientKey!;
    }
    return variantKey;
  }


  void setExtraDiscountAmount(double? extraDiscountAmount, {bool isUpdate = true}) {
    _currentCartModel?.extraDiscount = extraDiscountAmount;
    _extraDiscountAmount = extraDiscountAmount ?? 0;
    _isUpdatePaidAmount = true;
    if(isUpdate) {
      notifyListeners();
    }
  }

  void setCouponCodeAndAmount(double? couponAmount, String? couponCode, {bool isUpdate = true}) {
    _couponCodeAmount = couponAmount;
    _currentCartModel?.couponAmount = couponAmount;
    _currentCartModel?.couponCode = couponCode;
    if(isUpdate) {
      notifyListeners();
    }
  }


  void clearCardForCancel(){
    _couponCodeAmount = 0;
    _extraDiscountAmount = 0;
  }

  Future<ApiResponse> placeOrder(BuildContext context, PlaceOrderBody placeOrderBody) async {
    _isLoading = true;
    notifyListeners();

    // One key for this sale: the request carries it, and when the answer is lost the outbox replays the sale under the same one, so the server records it once.
    final String idempotencyKey = PosIdempotencyKey.generate();
    ApiResponse response = await cartServiceInterface.placeOrder(placeOrderBody, idempotencyKey: idempotencyKey);

    // The request never reached the server (no connectivity, timeout, DNS).
    // Park the sale in the offline outbox instead of dereferencing a null
    // response, which used to throw in the middle of checkout.
    if(response.response == null) {
      _isLoading = false;
      if (context.mounted) await _handleOfflineOrder(context, placeOrderBody, idempotencyKey);
      notifyListeners();
      return response;
    }

    // The server refuses a sale with a 200 that names no order: nothing was recorded, so the cart stays as it is and the cashier is told why.
    final bool placed = PosOrderAnswer.isPlacedAnswer(statusCode: response.response?.statusCode, data: response.response?.data);
    if(response.response?.statusCode == 200 && !placed) {
      showCustomSnackBarWidget(PosOrderAnswer.refusalMessage(response.response?.data) ?? getTranslated('something_went_wrong', Get.context!), Get.context!, isToaster: true, isError: false, sanckBarType: SnackBarType.error);
      _isLoading = false;
    } else if(placed) {
      _isLoading = false;
      _couponCodeAmount = 0;
      _productDiscount = 0;
      _customerBalance = 0;
      _customerWalletController.clear();
      Provider.of<OrderController>(Get.context!, listen: false).getOrderList(Get.context!, 1,'all', null);
      showCustomSnackBarWidget(getTranslated('order_placed_successfully', Get.context!), Get.context!, isToaster: true, isError: false);
      _extraDiscountAmount = 0;
      _extraDiscountController.text = '';
      _extraDiscountAmount = 0;
      _amount = 0;
      _collectedCashController.clear();

      _extraDiscountAmount = 0;

      resetUserCard();
      saveCardData();

      _isUpdatePaidAmount = true;
      Provider.of<CustomerController>(Get.context!, listen: false).setCustomerInfo( 0,  'Walk-In Customer', '', true, 0);
      searchCustomerController.text = 'Walk-In Customer';
      if(_customerIds.isNotEmpty) {
        _amount = 0;

      }
      Navigator.push(Get.context!, MaterialPageRoute(builder: (_)=> InVoiceScreen(orderId: response.response!.data['order_id'])));

    }else{
      _isLoading = false;
      ApiChecker.checkApi( response);
    }
    notifyListeners();
    return response;
  }


  /// Saves a sale that could not be sent and tells the cashier it is safe to
  /// carry on: the outbox replays it automatically when connectivity returns.
  Future<void> _handleOfflineOrder(BuildContext context, PlaceOrderBody placeOrderBody, String idempotencyKey) async {
    try {
      final OfflineSalesController offlineSales = Provider.of<OfflineSalesController>(context, listen: false);
      await offlineSales.enqueue(
        orderBody: placeOrderBody.toJson(),
        orderAmount: placeOrderBody.orderAmount ?? 0,
        customerName: searchCustomerController.text,
        idempotencyKey: idempotencyKey,
      );

      if (!context.mounted) return;
      showCustomSnackBarWidget(
        getTranslated('sale_saved_offline', context),
        context,
        isToaster: true,
        sanckBarType: SnackBarType.warning,
      );

      _couponCodeAmount = 0;
      _productDiscount = 0;
      _extraDiscountAmount = 0;
      _extraDiscountController.text = '';
      _amount = 0;
      _collectedCashController.clear();
      resetUserCard();
      saveCardData();
    } catch (e) {
      debugPrint('Offline order queueing failed: $e');
      if (context.mounted) {
        showCustomSnackBarWidget(
          getTranslated('no_internet_connection', context),
          context,
          sanckBarType: SnackBarType.error,
        );
      }
    }
  }

  void setCurrentCartCustomerInfo(int? id, String? name, String? phone, double? customerBalance, bool notify) {
    _currentCartModel?.userId = id;
    _currentCartModel?.customerName = name;
    _currentCartModel?.phoneNumber = phone;
    _currentCartModel?.customerBalance = customerBalance;

    _paymentTypeIndex = 0;

    if(notify) {
      notifyListeners();
    }
  }

  void addToHoldUserList() {
    TemporaryCartListModel userCart = _currentCartModel!;

    if(userCart.userIndex != null && userCart.userIndex != 0 && isUserExists(userCart.userId!)) {
      updateHoldUser(userCart);
    } else if (userCart.userId == 0) {
      int heldWalkInId = PosCustomerId.newHeldWalkInId(Random());
      userCart.userId = heldWalkInId;
      userCart.customerName = PosCustomerId.heldWalkInName(userCart.customerName, heldWalkInId);
      addUserCart(userCart);
    } else {
      addUserCart(userCart);
    }
  }

  void addUserCart(TemporaryCartListModel userCart) {
    final rng = Random();
    userCart.userIndex = rng.nextInt(10000);
    _customerCartList.add(userCart);
    resetUserCard();
    saveCardData();
  }

  void updateHoldUser(TemporaryCartListModel userCart) {
    if(isUserExists(userCart.userId!)) {
      int index = getCartIndexByUserId(userCart.userId!);
      _customerCartList[index] = userCart;
      resetUserCard();
      saveCardData();
    }
  }

  void resumeHoldOrder(TemporaryCartListModel userCart, int index) {
    TemporaryCartListModel tempCart = userCart;

    removeCartItem(index);
    resetUserCard();
    saveCardData();


    Provider.of<CustomerController>(Get.context!, listen: false).setCustomerInfo(PosCustomerId.forServer(tempCart.userId), tempCart.customerName, tempCart.phoneNumber, true, 0);
    _currentCartModel = tempCart;

    notifyListeners();
    calculateHoldOrderPrice();
  }

  void removeCartItem(int index) {
    _customerCartList.removeAt(index);
    notifyListeners();
  }

  void resetUserCard () {
     _currentCartModel = TemporaryCartListModel(
      userId: 0,
      customerName: 'Walk-In Customer',
      phoneNumber: '',
      cart: []
    );

    notifyListeners();
  }

  bool isUserExists(int userId) {
    for (int i = 1; i < _customerCartList.length; i++) {
      if (_customerCartList[i].userId == userId) {
        return true;
      }
    }
    return false;
  }


  TemporaryCartListModel getCartByUserId(int userId) {
    for (int i = 0; i < _customerCartList.length; i++) {
      if (_customerCartList[i].userId == userId) {
        return _customerCartList[i];
      }
    }
    throw Exception("Cart not found for user ID: $userId");
  }

  int getCartIndexByUserId(int userId) {
    for (int i = 0; i < _customerCartList.length; i++) {
      if (_customerCartList[i].userId == userId) {
        return i;
      }
    }
    throw Exception("Cart not found for user ID: $userId");
  }


  void saveCardData() async {
    cartServiceInterface.addToCartList(_customerCartList);
  }

  /// Everything the POS holds for the seller at the counter: the cart in hand, the carts put aside for customers, the discount and the
  /// tax worked out for them, and the customer being served. There is one cart controller for the whole app and it outlives both a
  /// sign-out and a switch of market, so what it holds has to be dropped by hand; left alone, the next session opens the POS on the
  /// sale the session before it was ringing up, priced and ready to place.
  ///
  /// What the device has stored is the caller's to deal with: a switch of market writes the emptied carts back with [saveCardData],
  /// while a sign-out takes the key off the device altogether.
  void dropPosCart() {
    removeAllCartList();
    clearCardForCancel();
    removeModifiedTax();
    resetUserCard();
  }

  /// The carts on hold are the ones the device has stored, and none when it has stored none. A sign-out empties that store, so a cart
  /// kept here instead would be handed to the next seller to sign in on the same device.
  void getCartData() {
    final List<TemporaryCartListModel> localCartList = cartServiceInterface.getCartList();

    PosCustomerId.markLegacyWalkInCarts(localCartList);
    _customerCartList = localCartList;
  }


  Future<void> addNewCustomer(BuildContext context, CustomerBody customerBody) async {
    _isLoading = true;
    notifyListeners();

    ApiResponse response = await cartServiceInterface.addNewCustomer(customerBody);

    if(response.error == 'The email has already been taken.' || response.error == 'The phone has already been taken.') {
      showCustomSnackBarWidget(response.error, Get.context!, isError: true, sanckBarType: SnackBarType.warning);
      _isLoading = false;
      notifyListeners();
    } else if(response.response?.statusCode == 200) {
      /// ToDo: get form cosutomer controller
     //  getCustomerList("all");
      _isLoading = false;
      Navigator.pop(Get.context!);
      Map map = response.response!.data;
      String? message = map['message'];
      showCustomSnackBarWidget(message, Get.context!, isError: false);
    }
    else {
      _isLoading = false;
      ApiChecker.checkApi( response);
    }
    notifyListeners();
  }


  Future<void> getInvoiceData(int? orderId) async {
    _isLoading = true;
    ApiResponse response = await cartServiceInterface.getInvoiceData(orderId);
    if(response.response != null && response.response!.statusCode == 200) {
      _discountOnProduct = 0;
      _totalTaxAmount = 0;
      _invoice = InvoiceModel.fromJson(response.response!.data);
      for(int i=0; i< _invoice!.details!.length; i++ ){
        _discountOnProduct += invoice!.details![i].discount!;
        // if(invoice!.details![i].productDetails!.taxModel == "exclude"){
        //   _totalTaxAmount += invoice!.details![i].tax!;
        // }
      }
      _isLoading = false;
    }else {
      _isLoading = false;
      ApiChecker.checkApi(response);
    }
    notifyListeners();
  }


  String? getBluetoothMacAddress() => cartServiceInterface.getBluetoothAddress();

  void setBluetoothMacAddress(String? address) => cartServiceInterface.setBluetoothAddress(address);


  void setPaidAmountles(bool value, {bool isUpdate = true}) {
    _isPaidAmountLess = value;
    if(isUpdate){
      notifyListeners();
    }
  }

  void setUpdatePaidAmount(bool value, {bool isUpdate = true}) {
    _isUpdatePaidAmount = value;
    if(isUpdate){
      notifyListeners();
    }
  }




  double calculateProductPrice(CartModel cartModel) {
    Product? product = cartModel.product;
    double? digitalVPrice = cartModel.digitalVariationPrice;
    Variation? variation = cartModel.variation;
    double? unitPrice = product?.unitPrice;
    double productDiscount = 0;

    if (product?.clearanceSale != null && product?.clearanceSale?.isActive == 1) {
      productDiscount = product!.clearanceSale?.discountType == 'flat'
        ? (product.clearanceSale?.discountAmount ?? 0) * cartModel.quantity!
        : ((product.clearanceSale?.discountAmount ?? 0) / 100) *
        (variation?.price ?? digitalVPrice ?? unitPrice!) *
        cartModel.quantity!;
    } else {
      productDiscount = product?.discountType == 'flat'
        ? product!.discount! * cartModel.quantity!
        : (product!.discount! / 100) *
        (variation?.price ?? digitalVPrice ?? unitPrice!) *
        cartModel.quantity!;
    }


    double productPrice = (variation?.price ?? digitalVPrice ?? unitPrice!) * cartModel.quantity!;
    return productPrice - productDiscount;
  }


  bool containsNumberExceptZero(String input) {
    final regex = RegExp(r'[1-9]');
    return regex.hasMatch(input);
  }


  double calculateInvoiceProductPrice(Details cartItem) {
    double productPrice = 0.0;

    var productDetails = cartItem.productDetails;
    var variant = cartItem.variant;
    var qty = cartItem.qty;


    // Check for variant and product type
    if (variant != null && variant.isNotEmpty && productDetails?.productType == 'physical') {

      Variation? variantMatch = productDetails?.variation?.where((v) => v.type == variant).isNotEmpty == true
          ? productDetails!.variation!.firstWhere((v) => v.type == variant) : null;

      if (variantMatch != null) {
        productPrice = variantMatch.price ?? 0;
      }

    } else if (variant != null && variant.isNotEmpty && productDetails?.productType == 'digital') {

      DigitalVariation? digitalVariation = productDetails?.digitalVariation?.where((v) => v.variantKey == variant).isNotEmpty == true
        ? productDetails!.digitalVariation!.firstWhere((v) => v.variantKey == variant) : null;

      if (digitalVariation != null) {
        productPrice = digitalVariation.price ?? 0;
      }
    } else {
      // If no variant or empty, use unit_price
      productPrice = productDetails?.unitPrice ?? 0;
    }

    // The discount is deliberately NOT subtracted here: the line below shows the
    // original `(productPrice * qty) - productDiscount` was commented out. The
    // discount computation that fed it is gone with it — it was dead work whose
    // only remaining effect was a possible null-assertion crash on products
    // with no discount set.
    //double priceAfterDiscount = (productPrice * qty) - productDiscount;
    double priceAfterDiscount = (productPrice * qty!);

    // Multiply by quantity and return final price
    //priceAfterDiscount *= qty;
    return priceAfterDiscount;
  }


  double calculateInvoiceProductDiscount(Details cartItem) {
    double productPrice = 0.0;
    double productDiscount = 0.0;

    var productDetails = cartItem.productDetails;
    var variant = cartItem.variant;
    var qty = cartItem.qty;
    var discountType = productDetails?.discountType;
    var discount = productDetails?.discount;



    // Check for variant and product type
    if (variant != null && variant.isNotEmpty && productDetails?.productType == 'physical') {

      Variation? variantMatch = productDetails?.variation?.where((v) => v.type == variant).isNotEmpty == true
          ? productDetails!.variation!.firstWhere((v) => v.type == variant) : null;

      if (variantMatch != null) {
        productPrice = variantMatch.price ?? 0;
      }

    } else if (variant != null && variant.isNotEmpty && productDetails?.productType == 'digital') {

      DigitalVariation? digitalVariation = productDetails?.digitalVariation?.where((v) => v.variantKey == variant).isNotEmpty == true
          ? productDetails!.digitalVariation!.firstWhere((v) => v.variantKey == variant) : null;

      if (digitalVariation != null) {
        productPrice = digitalVariation.price ?? 0;
      }
    } else {
      // If no variant or empty, use unit_price
      productPrice = productDetails?.unitPrice ?? 0;
    }

    // Calculate discount
    if (productDetails?.clearanceSale != null && productDetails?.clearanceSale?.isActive == 1) {
      if (productDetails?.clearanceSale?.discountType == 'flat') {
        productDiscount = (productDetails!.clearanceSale!.discountAmount! * qty!);
      } else {
        productDiscount = ((productDetails!.clearanceSale!.discountAmount! / 100) * productPrice * qty!);
      }
    } else {
      // Apply regular discount based on the type
      if (discountType == 'flat') {
        productDiscount = discount! * qty!;
      } else {
        productDiscount = (discount! / 100) * productPrice * qty!;
      }
    }

    // Apply tax if applicable
    //double priceAfterDiscount = (productPrice * qty) - productDiscount;

    // Multiply by quantity and return final price
    //priceAfterDiscount *= qty;
    return productDiscount;
  }



  void initTempCartData({bool isUpdate = true}){
    _currentCartModel = getInitialTempCartData();
    if(isUpdate) {
      notifyListeners();
    }
  }

  TemporaryCartListModel getInitialTempCartData() {
    searchCustomerController.text = 'Walk-In Customer';

    Provider.of<CustomerController>(Get.context!, listen: false).setCustomerInfo(0, 'Walk-In Customer', null, false, 0);
    _customerBalance = 0;

    return TemporaryCartListModel(
      cart: [],
      userId: 0,
      customerName: 'Walk-In Customer',
      phoneNumber: '',
      customerBalance: 0,
    );
  }

  void emptyCustomerTextField() {
    _searchCustomerController.text = '';
  }


  Future<void> getTaxAmount() async {
    _isLoading = true;

    PlaceOrderBody? placeOrderBody =  onPlaceOrder();

    ApiResponse response = await cartServiceInterface.getTaxAmount(placeOrderBody);

    if(response.response != null && response.response!.statusCode == 200) {
      modifiedCart = PlaceOrderBody.fromJson(response.response?.data);
      if((modifiedCart?.totalTaxAmount ?? 0) > 0) {
        _isUpdatePaidAmount = true;
      }
      _isLoading = false;
    }else {
      _isLoading = false;
      ApiChecker.checkApi(response);
    }
    notifyListeners();
  }

  void removeModifiedTax({bool isUpdate = false}) {
    modifiedCart = null;
    _invoice = null;
    if(isUpdate) {
      notifyListeners();
    }
  }




}