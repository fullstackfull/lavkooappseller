import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_cart_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_submit_result.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_sum.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/services/order_edit_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_choice.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Changes the goods of an order. Every change is reckoned by the server before it can be saved.
class OrderEditController with ChangeNotifier, TellsWhatWasNotRead {
  OrderEditController({required this.orderEditServiceInterface});

  final OrderEditServiceInterface orderEditServiceInterface;

  /// Several touches in a row are one question.
  static const Duration _pause = Duration(milliseconds: 350);

  int? _orderId;
  final List<OrderEditCartModel> _lines = <OrderEditCartModel>[];

  /// All lines, those that were taken out as well.
  List<OrderEditCartModel> get lines => _lines;

  /// The order as it would be saved.
  List<OrderEditCartModel> get cartList => <OrderEditCartModel>[
        for (final OrderEditCartModel line in _lines)
          if (!line.isTakenOut) line,
      ];
  bool get isChanged =>
      _lines.any((OrderEditCartModel line) => line.isChanged);

  OrderEditSum? _sum;

  /// What the order comes to as it stands now, or nothing while that is not known.
  OrderEditSum? get sum => _sum;

  String? _refusal;

  /// Why the order cannot be saved as it stands now.
  String? get refusal => _refusal;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Timer? _soon;
  int _asked = 0;

  bool _isUpdateCartLoading = false;
  bool get isUpdateCartLoading => _isUpdateCartLoading;

  void setProductToCart(List<OrderDetailsModel> orderDetails) {
    _orderId = orderDetails.first.orderId;
    _sum = null;
    _refusal = null;
    _lines
      ..clear()
      ..addAll(orderDetails.map(_lineOf));
  }

  static OrderEditCartModel _lineOf(OrderDetailsModel detail) {
    final Product? product = detail.productDetails?.toProduct()
      ?..currentStock = detail.currentProductStock
      ..discount = detail.productAllStatus?.discount
      ..discountType = detail.productAllStatus?.discountType
      ..clearanceSale = detail.productAllStatus?.clearanceSale;

    return OrderEditCartModel(
      id: detail.productDetails?.id ?? detail.productId,
      price: detail.currentProductPrice,
      quantity: detail.qty ?? 1,
      had: detail.qty ?? 1,
      stock: detail.currentProductStock,
      discountAmount: detail.discount,
      taxAmount: detail.tax,
      variant: detail.variant,
      product: product,
      taxModel: detail.taxModel,
      color: _colourOf(detail),
      choice: _choiceOf(detail),
    );
  }

  static Map<String?, dynamic> _choiceOf(OrderDetailsModel detail) =>
      <String?, dynamic>{
        for (final ModifiedVariation taken
            in detail.variation ?? const <ModifiedVariation>[])
          if (taken.key != 'color')
            for (final ChoiceOptions set
                in detail.productDetails?.choiceOptions ??
                    const <ChoiceOptions>[])
              if (set.title == taken.key) set.name: taken.value,
      };

  static String? _colourOf(OrderDetailsModel detail) {
    for (final ModifiedVariation taken
        in detail.variation ?? const <ModifiedVariation>[]) {
      if (taken.key != 'color') continue;
      for (final colour in detail.productDetails?.colors ?? const []) {
        if (colour.name == taken.value) return colour.code;
      }
    }
    return null;
  }

  /// How many of one kind of a product the order would hold.
  int quantityOf(Product product, ProductChoice choice) =>
      _find(product, choice)?.quantity ?? 0;

  OrderEditCartModel? _find(Product product, ProductChoice choice) {
    for (final OrderEditCartModel line in cartList) {
      if (line.isOf(product.id, choice.type)) return line;
    }
    return null;
  }

  /// Puts so many of one kind of a product into the order. A line that it holds already grows or shrinks; none of it takes
  /// the line out.
  void addToCart(Product product, ProductChoice choice, int quantity) {
    final OrderEditCartModel? line = _find(product, choice);
    if (line != null) {
      return quantity == 0 ? removeFormCart(line) : setQuantity(line, quantity);
    }
    if (quantity == 0) return;

    final OrderEditCartModel? takenOut = _lines
        .where((OrderEditCartModel line) => line.isOf(product.id, choice.type))
        .firstOrNull;
    if (takenOut != null) {
      takenOut.isTakenOut = false;
      return setQuantity(takenOut, quantity);
    }
    _lines.add(OrderEditCartModel(
      id: product.id,
      price: choice.price,
      quantity: quantity,
      stock: choice.stock,
      variant: choice.type.isEmpty ? null : choice.type,
      product: product,
      color: choice.colour?.code,
      choice: choice.options,
    ));
    _reckonSoon();
  }

  void setQuantity(OrderEditCartModel line, int quantity) {
    line.quantity = quantity;
    _reckonSoon();
  }

  /// What the order held stays in its place, to be put back; what was only added goes.
  void removeFormCart(OrderEditCartModel line) {
    line.isOrderProduct ? line.isTakenOut = true : _lines.remove(line);
    _reckonSoon();
  }

  void putBack(OrderEditCartModel line) {
    line.isTakenOut = false;
    _reckonSoon();
  }

  void _reckonSoon() {
    _isLoading = true;
    notifyListeners();
    _soon?.cancel();
    _soon = Timer(_pause, () => editOrderValidation(_orderId ?? 0));
  }

  /// The page is left: nothing is asked for it any more.
  void leave() {
    _soon?.cancel();
    _asked++;
    _isLoading = false;
  }

  /// Has the server reckon the order as it stands now. An answer to an earlier question is not listened to.
  Future<void> editOrderValidation(int orderId) async {
    final int question = ++_asked;
    _isLoading = true;
    notifyListeners();

    final ApiResponse answer = await orderEditServiceInterface
        .editOrderValidation(data: <String, dynamic>{
      'order_id': '$orderId',
      'products': jsonEncode(cartList)
    });
    if (question != _asked) return;

    final Object? told = answer.response?.data;
    _isLoading = false;
    if (answer.response?.statusCode != 200 || told is! Map) {
      _refusal = ApiChecker.reasonOf(answer);
    } else if ('${told['status']}'.toLowerCase() == 'error') {
      _refusal = '${told['message'] ?? _generalRefusal ?? ''}';
    } else {
      _refusal = null;
      _sum = OrderEditSum.fromJson(told);
    }
    notifyListeners();
  }

  /// Saves the order. Why it was not saved is said in a message, or to [tell] where there is a better place for it.
  Future<OrderEditSubmitResult> editOrderSubmit(Map<String, dynamic> data,
      {ValueChanged<String>? tell}) async {
    _isUpdateCartLoading = true;
    notifyListeners();
    final ApiResponse answer =
        await orderEditServiceInterface.editOrderSubmit(data: data);
    final OrderEditSubmitResult result =
        OrderEditSubmitResult.fromApiResponse(answer);

    if (result.isSaved) {
      Provider.of<OrderDetailsController>(Get.context!, listen: false)
        ..getOrderDetails(data['order_id'])
        ..getOrderBreakdown(data['order_id']);
    } else if (tell != null) {
      tell(result.isRefused
          ? result.message ?? _generalRefusal ?? ''
          : ApiChecker.reasonOf(answer));
    } else if (result.isRefused) {
      _showRefusal(result.message);
    } else {
      ApiChecker.checkApi(answer);
    }

    _isUpdateCartLoading = false;
    notifyListeners();
    return result;
  }

  static String? get _generalRefusal => Get.context == null
      ? null
      : getTranslated('something_went_wrong', Get.context!);

  void _showRefusal(String? serverMessage) {
    final BuildContext? context = Get.context;
    if (context == null) return;

    showCustomSnackBarWidget(
      getTranslated(serverMessage ?? 'something_went_wrong', context),
      context,
      sanckBarType: SnackBarType.error,
    );
  }

  /// Has the difference of an edited order collected on delivery. Answers why not, or nothing when it is done.
  Future<String?> switchToCod(int orderId) => _settle(
      orderId, () => orderEditServiceInterface.switchToCod(orderId));

  /// Gives the customer back what an edit made the order cheaper by, into the wallet or by the shop's own hand. Answers
  /// why not, or nothing when it is done.
  Future<String?> returnDifference(int orderId,
          {required double amount,
          required bool isToWallet,
          required String note}) =>
      _settle(
          orderId,
          () => orderEditServiceInterface.returnAmountToCustomer(
              orderId: orderId,
              amount: amount,
              way: isToWallet ? 'wallet' : 'manually',
              note: note));

  /// Records the cash an edit added to the order. Answers why not, or nothing when it is done.
  Future<String?> recordCashOfDifference(int orderId) => _settle(
      orderId, () => orderEditServiceInterface.markDueAmountAsPaid(orderId));

  Future<String?> _settle(
      int orderId, Future<ApiResponse> Function() send) async {
    _isLoading = true;
    notifyListeners();
    final ApiResponse answer = await send();
    final bool isDone = answer.response?.statusCode == 200;

    if (isDone) {
      Provider.of<OrderDetailsController>(Get.context!, listen: false)
        ..readOrderAgain('$orderId')
        ..getOrderBreakdown('$orderId');
    }
    _isLoading = false;
    notifyListeners();
    return isDone ? null : ApiChecker.reasonOf(answer);
  }

  ProductModel? _sellerProductModel;

  /// The goods that were found, to be added.
  ProductModel? get sellerProductModel => _sellerProductModel;

  int _searched = 0;

  Future<void> getSearchProductList(String sellerId, String orderId, int offset,
      String languageCode, String search) async {
    final int question = ++_searched;
    readsAgain();
    if (offset == 1) {
      _sellerProductModel = null;
      notifyListeners();
    }

    final ApiResponse answer =
        await orderEditServiceInterface.getSellerProductList(
            sellerId: sellerId,
            offset: offset,
            languageCode: languageCode,
            search: search,
            orderId: orderId);
    if (question != _searched) return;

    if (answer.response?.statusCode == 200) {
      final ProductModel page =
          ProductModel.fromJson(answer.response!.data, fromGetProducts: true);
      page.products?.insertAll(
          0, offset > 1 ? _sellerProductModel?.products ?? <Product>[] : <Product>[]);
      _sellerProductModel = page..offset = offset;
    } else {
      wasNotRead(answer);
    }
    notifyListeners();
  }

  void emptySearchListAddList() {
    _searched++;
    _sellerProductModel = null;
  }
}
