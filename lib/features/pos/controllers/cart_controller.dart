import 'dart:async';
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
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';

/// The sales at the counter: the one in hand, those that were put aside, and the way of a sale to the server.
class CartController extends ChangeNotifier with TellsWhatWasNotRead {
  final CartServiceInterface cartServiceInterface;
  CartController({required this.cartServiceInterface});

  /// What this controller reads from the server, for `whyNotRead`.
  static const String receipt = 'receipt';
  static const String tax = 'tax';

  InvoiceModel? _invoice;
  InvoiceModel? get invoice => _invoice;

  /// The sales that were put aside for their customers.
  List<TemporaryCartListModel> _customerCartList = [];
  List<TemporaryCartListModel> get customerCartList => _customerCartList;

  /// The sale in hand.
  TemporaryCartListModel? _currentCartModel;
  TemporaryCartListModel? get currentCartModel => _currentCartModel;
  List<CartModel> get lines => _currentCartModel?.lines ?? const <CartModel>[];

  /// How many of a product are on the bill, in all its kinds.
  int countOf(Product product) => lines.where((CartModel line) => line.product?.id == product.id).fold(0, (int sum, CartModel line) => sum + (line.quantity ?? 0));
  int get pieces => lines.fold(0, (int sum, CartModel line) => sum + (line.quantity ?? 0));

  /// What the goods in hand come to before any discount, without the tax that is part of a price.
  double get amount => lines.fold(0, (double sum, CartModel line) => sum + line.worthWithoutTax);

  /// A coupon and a discount were counted from the goods as they were. They fall away with the next change of them, and
  /// the bill says so until one is entered again.
  bool _hasLostItsDiscounts = false;
  bool get hasLostItsDiscounts => _hasLostItsDiscounts;

  /// The goods in hand as the server prices and taxes them, which are the lines it sells. An answer for other goods, or
  /// for another discount, is not kept.
  PlaceOrderBody? modifiedCart;

  /// The server has not answered for the bill as it stands.
  bool _isTaxAwaited = false;
  bool get isTaxAwaited => _isTaxAwaited;

  /// The former tax stays on the bill until the new one is there.
  double _formerTax = 0;
  double get taxSoFar => modifiedCart?.totalTaxAmount ?? (_isTaxAwaited ? _formerTax : 0);
  int _lastQuestion = 0;
  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);

  bool _isPaidAmountLess = true;
  bool get isPaidAmountLess => _isPaidAmountLess;

  final TextEditingController _collectedCashController = TextEditingController();
  TextEditingController get collectedCashController => _collectedCashController;

  final TextEditingController _extraDiscountController = TextEditingController();
  TextEditingController get extraDiscountController => _extraDiscountController;

  final TextEditingController _searchCustomerController = TextEditingController();
  TextEditingController get searchCustomerController => _searchCustomerController;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _paymentTypeIndex = 0;
  int get paymentTypeIndex => _paymentTypeIndex;
  void setPaymentTypeIndex(int index, bool notify) {
    _paymentTypeIndex = index;
    if(notify) {
      notifyListeners();
    }
  }

  /// Puts one more of it on the bill, takes one away, or puts the line in the place of the one that is there.
  void addToCart(BuildContext context, CartModel cartModel, {bool decreaseQuantity= false, bool updateToCart = false}) {
    // The first product of a session is added from the product list, before the cart's own screen was ever opened.
    _currentCartModel ??= getInitialTempCartData();

    final List<CartModel> cart = _currentCartModel!.cart!;
    final int index = cart.indexWhere(cartModel.isTheSameAs);

    if(index == -1) {
      cart.add(cartModel);
      _goodsChanged();
    } else if(updateToCart) {
      cart[index] = cartModel;
      _goodsChanged();
    } else {
      setQuantity(context, !decreaseQuantity, index);
    }
    askForTheTaxSoon();
  }

  void setQuantity(BuildContext context, bool isIncrement, int? index, {bool showToaster = false}) {
    final CartModel line = _currentCartModel!.cart![index!];
    final int? most = line.most;
    final bool isRunOut = isIncrement && most != null && line.quantity! >= most;

    // A step that is refused leaves the bill as it stands, its coupon and its discount too.
    if (isRunOut || (!isIncrement && line.quantity! <= 1)) {
      showCustomSnackBarWidget(getTranslated(isRunOut ? 'stock_out' : 'minimum_quantity_1', context), context, isToaster: true);

      return;
    }

    line.quantity = line.quantity! + (isIncrement ? 1 : -1);
    _goodsChanged();
  }

  void removeFromCart(int index) {
    _currentCartModel!.cart!.removeAt(index);
    _goodsChanged();
    askForTheTaxSoon();
  }

  /// One piece less; the last of them takes its line with it.
  void takeOneOff(BuildContext context, Product product) {
    final int index = lines.indexWhere((CartModel line) => line.product?.id == product.id);
    if(index == -1) return;

    if(lines[index].quantity! > 1) {
      setQuantity(context, false, index);
      askForTheTaxSoon();
    } else {
      removeFromCart(index);
    }
  }

  /// A line that was taken off by mistake comes back where it stood.
  void putBack(int index, CartModel line) {
    _currentCartModel!.cart!.insert(min(index, lines.length), line);
    _goodsChanged();
    askForTheTaxSoon();
  }

  void _goodsChanged() {
    final TemporaryCartListModel basket = _currentCartModel!;
    _hasLostItsDiscounts = basket.lines.isNotEmpty && (_hasLostItsDiscounts || (basket.couponAmount ?? 0) > 0 || (basket.extraDiscount ?? 0) > 0);
    basket.couponAmount = 0;
    basket.couponCode = null;
    basket.extraDiscount = 0;
    _extraDiscountController.text = '';
    _awaitTheTax();
    notifyListeners();
  }

  void _awaitTheTax() {
    _formerTax = taxSoFar;
    modifiedCart = null;
    _isTaxAwaited = lines.isNotEmpty;
  }

  /// Once the hand rests.
  void askForTheTaxSoon() => _debounce.run(getTaxAmount);

  Future<void> getTaxAmount() async {
    final int question = ++_lastQuestion;
    _awaitTheTax();
    readsAgain(tax);
    notifyListeners();
    if(lines.isEmpty) return;

    final ApiResponse response = await cartServiceInterface.getTaxAmount(onPlaceOrder());
    // The bill was changed in the meantime, and is asked about again.
    if(question != _lastQuestion || lines.isEmpty) return;

    _isTaxAwaited = false;
    if(response.response?.statusCode == 200) {
      modifiedCart = PlaceOrderBody.fromJson(response.response?.data);
    } else {
      wasNotRead(response, tax);
    }
    notifyListeners();
  }

  void removeModifiedTax({bool isUpdate = false}) {
    modifiedCart = null;
    _isTaxAwaited = false;
    _invoice = null;
    if(isUpdate) {
      notifyListeners();
    }
  }

  void setExtraDiscountAmount(double? extraDiscountAmount, {String? type, bool isUpdate = true}) {
    _currentCartModel?.extraDiscount = extraDiscountAmount;
    _currentCartModel?.extraDiscountType = type;
    _hasLostItsDiscounts = false;
    if(isUpdate) {
      notifyListeners();
    }
  }

  void setCouponCodeAndAmount(double? couponAmount, String? couponCode, {bool isUpdate = true}) {
    _currentCartModel?.couponAmount = couponAmount;
    _currentCartModel?.couponCode = couponCode;
    _hasLostItsDiscounts = false;
    if(isUpdate) {
      notifyListeners();
    }
  }

  void clearCardForCancel(){
    _hasLostItsDiscounts = false;
    _extraDiscountController.clear();
    _collectedCashController.clear();
  }

  void removeAllCartList() {
    _collectedCashController.clear();
    _customerCartList =[];
    searchCustomerController.text = PosCustomerId.walkInName;

    Provider.of<CustomerController>(Get.context!, listen: false).setCustomerInfo(0, PosCustomerId.walkInName, '', true, 0);
    notifyListeners();
  }

  /// The sale of which it is not known whether the server recorded it, where it could not be put aside either. Sent once more as it is, it is the
  /// same sale to the server.
  ({String key, String sale})? _unsettled;

  /// Sends a sale. What came of it is told by a message, unless the sheet that sends it tells it in its own place.
  Future<ApiResponse> placeOrder(BuildContext context, PlaceOrderBody placeOrderBody, {bool isToldByItsSheet = false}) async {
    _isLoading = true;
    notifyListeners();

    // One key for this sale: the request carries it, and when the answer is lost the outbox replays the sale under the same one, so the server records it once.
    final String sale = '${placeOrderBody.toJson()}';
    final String idempotencyKey = _unsettled?.sale == sale ? _unsettled!.key : PosIdempotencyKey.generate();
    ApiResponse response = await cartServiceInterface.placeOrder(placeOrderBody, idempotencyKey: idempotencyKey);
    _isLoading = false;
    _unsettled = null;

    // Nothing clear came back (no connectivity, timeout, DNS, a server or a proxy that failed).
    // Park the sale in the offline outbox instead of dereferencing a null
    // response, which used to throw in the middle of checkout.
    if(response.response == null) {
      _unsettled = (key: idempotencyKey, sale: sale);
      if (context.mounted) {
        final bool isKept = await _handleOfflineOrder(context, placeOrderBody, idempotencyKey);
        if (isKept) _unsettled = null;
        if (context.mounted && !isToldByItsSheet) {
          showCustomSnackBarWidget(
            getTranslated(isKept ? 'sale_saved_offline' : 'no_internet_connection', context),
            context,
            isToaster: isKept,
            sanckBarType: isKept ? SnackBarType.warning : SnackBarType.error,
          );
        }
      }
      notifyListeners();
      return response;
    }

    // The server refuses a sale with a 200 that names no order: nothing was recorded, so the cart stays as it is and the cashier is told why.
    final bool placed = PosOrderAnswer.isPlacedAnswer(statusCode: response.response?.statusCode, data: response.response?.data);
    if(placed) {
      Provider.of<OrderController>(Get.context!, listen: false).getOrderList(Get.context!, 1,'all', null);
      _closeTheSale();
    } else if(!isToldByItsSheet) {
      response.response?.statusCode == 200
          ? showCustomSnackBarWidget(PosOrderAnswer.refusalMessage(response.response?.data) ?? getTranslated('something_went_wrong', Get.context!), Get.context!, isToaster: true, isError: false, sanckBarType: SnackBarType.error)
          : ApiChecker.checkApi( response);
    }
    notifyListeners();
    return response;
  }

  /// Saves a sale that could not be sent and says whether it is safe to carry
  /// on: the outbox replays it automatically when connectivity returns.
  Future<bool> _handleOfflineOrder(BuildContext context, PlaceOrderBody placeOrderBody, String idempotencyKey) async {
    try {
      final OfflineSalesController offlineSales = Provider.of<OfflineSalesController>(context, listen: false);
      await offlineSales.enqueue(
        orderBody: placeOrderBody.toJson(),
        orderAmount: placeOrderBody.amountDue ?? placeOrderBody.orderAmount ?? 0,
        customerName: searchCustomerController.text,
        idempotencyKey: idempotencyKey,
      );
      _closeTheSale();

      return true;
    } catch (e) {
      debugPrint('Offline order queueing failed: $e');

      return false;
    }
  }

  void _closeTheSale() {
    clearCardForCancel();
    resetUserCard();
    saveCardData();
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

  /// Puts the sale in hand aside, for whoever comes back to it.
  void addToHoldUserList() {
    final TemporaryCartListModel userCart = _currentCartModel!;

    if (userCart.userId == 0) {
      final int heldWalkInId = PosCustomerId.newHeldWalkInId(Random());
      userCart.userId = heldWalkInId;
      userCart.customerName = PosCustomerId.heldWalkInName(userCart.customerName, heldWalkInId);
    }
    userCart.heldAt = DateTime.now();
    addUserCart(userCart);
    removeModifiedTax();
  }

  void addUserCart(TemporaryCartListModel userCart) {
    final Random chance = Random();
    userCart.userIndex = chance.nextInt(10000);
    _customerCartList.add(userCart);
    resetUserCard();
    saveCardData();
  }

  /// Takes up a sale that was put aside. One that is in hand is put aside in its place.
  void resumeHoldOrder(TemporaryCartListModel userCart, int index) {
    final TemporaryCartListModel tempCart = userCart;
    final double? balance = tempCart.customerBalance;

    removeCartItem(index);
    if(lines.isNotEmpty) addToHoldUserList();
    resetUserCard();

    searchCustomerController.text = tempCart.customerName ?? '';
    Provider.of<CustomerController>(Get.context!, listen: false).setCustomerInfo(PosCustomerId.forServer(tempCart.userId), tempCart.customerName, tempCart.phoneNumber, true, balance);
    _currentCartModel = tempCart;

    notifyListeners();
    unawaited(getTaxAmount());
  }

  void removeCartItem(int index) {
    _customerCartList.removeAt(index);
    saveCardData();
    notifyListeners();
  }

  void resetUserCard () {
    _currentCartModel = TemporaryCartListModel(
      userId: 0,
      customerName: PosCustomerId.walkInName,
      phoneNumber: '',
      cart: []
    );
    _hasLostItsDiscounts = false;

    notifyListeners();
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

  /// Writes a customer down. Answers nothing when it is done, and otherwise why it was not.
  Future<String?> addNewCustomer(CustomerBody customerBody) async {
    final ApiResponse response = await cartServiceInterface.addNewCustomer(customerBody);

    return response.response?.statusCode == 200 ? null : ApiChecker.reasonOf(response);
  }

  Future<void> getInvoiceData(int? orderId) async {
    _invoice = null;
    readsAgain(receipt);
    final ApiResponse answer = await cartServiceInterface.getInvoiceData(orderId);
    final bool isAnswered = answer.response?.statusCode == 200;

    // A sale of another shop, or one that is gone, is answered with nothing.
    if (isAnswered && answer.response!.data is Map<String, dynamic>) {
      _invoice = InvoiceModel.fromJson(answer.response!.data);
    } else {
      wasNotRead(isAnswered ? ApiResponse.withError('this_sale_is_not_there') : answer, receipt);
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

  void initTempCartData({bool isUpdate = true}){
    _currentCartModel = getInitialTempCartData();
    if(isUpdate) {
      notifyListeners();
    }
  }

  TemporaryCartListModel getInitialTempCartData() {
    searchCustomerController.text = PosCustomerId.walkInName;

    Provider.of<CustomerController>(Get.context!, listen: false).setCustomerInfo(0, PosCustomerId.walkInName, null, false, 0);

    return TemporaryCartListModel(
      cart: [],
      userId: 0,
      customerName: PosCustomerId.walkInName,
      phoneNumber: '',
      customerBalance: 0,
    );
  }
}
