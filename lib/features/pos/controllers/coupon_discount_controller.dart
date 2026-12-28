import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';


/// What is taken off the whole sale at the counter: a coupon the server knows, and a discount the cashier gives.
class CouponDiscountController extends ChangeNotifier{
  final CartServiceInterface cartServiceInterface;
  CouponDiscountController({required this.cartServiceInterface});


  final TextEditingController _couponController = TextEditingController();
  TextEditingController get couponController => _couponController;

  final TextEditingController _extraDiscountController = TextEditingController();
  TextEditingController get extraDiscountController => _extraDiscountController;

  String? _selectedDiscountType = 'amount';
  String? get selectedDiscountType =>_selectedDiscountType;

  int _discountTypeIndex = 0;
  int get discountTypeIndex => _discountTypeIndex;

  /// A coupon left less to pay than the discount in money the cashier had given, so that discount was taken back.
  bool _isDiscountTakenBack = false;
  bool get isDiscountTakenBack => _isDiscountTakenBack;


  /// Asks the server what a coupon takes off these goods and puts it on the bill. Answers why not when it is refused.
  Future<String?> getCouponDiscount(BuildContext context,String couponCode, int? userId, double orderAmount, double extraDisAmount) async {
    final CartController till = Provider.of<CartController>(context, listen: false);
    _isDiscountTakenBack = false;

    final ApiResponse response = await cartServiceInterface.getCouponDiscount(couponCode, userId, orderAmount);
    if(response.response?.statusCode != 200) {
      final Object? answer = response.response?.data;

      return answer is Map && answer['message'] != null ? '${answer['message']}' : ApiChecker.reasonOf(response);
    }

    final double taken = doubleOf(response.response!.data['coupon_discount_amount']) ?? 0;
    till.setCouponCodeAndAmount(taken, couponCode);
    if(till.currentCartModel?.extraDiscountType != 'percent' && orderAmount - taken < extraDisAmount) {
      till.setExtraDiscountAmount(0);
      _isDiscountTakenBack = true;
    }
    _couponController.clear();
    till.getTaxAmount();
    notifyListeners();

    return null;
  }


  /// Puts the discount that was written on the bill. Answers why not when it cannot be given.
  String? applyCouponCodeAndExtraDiscount(BuildContext context, double payable) {
    final double written = double.tryParse(_extraDiscountController.text.trim()) ?? 0;
    if(written <= 0) return getTranslated('discount_amount_must_be_grater_then', context);

    final double takenOff = double.parse(PriceConverter.discountCalculationWithOutSymbol(context, payable, written, _selectedDiscountType));
    if(takenOff > double.parse(PriceConverter.convertPriceWithoutSymbol(context, payable))) {
      return getTranslated('discount_cant_greater_than_order_amount', context);
    }

    final CartController till = Provider.of<CartController>(Get.context!, listen: false);
    till.setExtraDiscountAmount(written, type: _selectedDiscountType);
    till.getTaxAmount();
    notifyListeners();

    return null;
  }

  void setSelectedDiscountType(String? type, {bool isUpdate = true}){
    _selectedDiscountType = type;
    _extraDiscountController.text = '';

    if(isUpdate){
      notifyListeners();
    }
  }

  void setDiscountTypeIndex(int index, bool notify) {
    _discountTypeIndex = index;
    if(notify) {
      notifyListeners();
    }
  }
}
