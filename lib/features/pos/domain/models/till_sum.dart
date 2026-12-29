import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

/// What the sale in hand comes to, in the money the prices are kept in: the goods, what is taken off them, the tax the
/// server worked out and what the customer pays.
@immutable
class TillSum {
  const TillSum({
    required this.goods,
    required this.productDiscount,
    required this.coupon,
    required this.extraDiscount,
    required this.tax,
  });

  factory TillSum.of(BuildContext context, CartController till) {
    final TemporaryCartListModel? basket = till.currentCartModel;
    final TillSum withoutTheDiscount = TillSum(
      goods: till.amount,
      productDiscount: till.lines
          .fold(0, (double sum, CartModel line) => sum + line.takenOff),
      coupon: basket?.couponAmount ?? 0,
      extraDiscount: 0,
      tax: till.lines.isEmpty ? 0 : till.taxSoFar,
    );

    return TillSum(
      goods: withoutTheDiscount.goods,
      productDiscount: withoutTheDiscount.productDiscount,
      coupon: withoutTheDiscount.coupon,
      extraDiscount: _extraDiscountOf(
          context, basket, withoutTheDiscount.beforeTheExtraDiscount),
      tax: withoutTheDiscount.tax,
    );
  }

  final double goods;
  final double productDiscount;
  final double coupon;
  final double extraDiscount;
  final double tax;

  double get beforeTheExtraDiscount => goods - productDiscount - coupon;
  double get total => beforeTheExtraDiscount - extraDiscount + tax;

  static double _extraDiscountOf(
          BuildContext context, TemporaryCartListModel? basket, double from) =>
      takenOff(context, basket?.extraDiscount ?? 0, basket?.extraDiscountType,
          from: from);

  /// What a discount the cashier wrote takes off [from]. An amount is written in the money on the screen, and is turned
  /// back into the money of the prices.
  static double takenOff(BuildContext context, double written, String? type,
      {required double from}) {
    if (written == 0) return 0;

    final double onTheScreen = double.parse(
        PriceConverter.discountCalculationWithOutSymbol(
            context, from, written, type,
            convertCurrency: type == 'percent'));

    return double.parse(
        PriceConverter.reverseConvertPriceWithoutSymbol(context, onTheScreen));
  }
}
