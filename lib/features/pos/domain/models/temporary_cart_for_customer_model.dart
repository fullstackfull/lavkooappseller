import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// A sale at the counter that is not paid yet: the one in hand, or one that was put aside for its customer.
class TemporaryCartListModel {
  List<CartModel>? cart;
  int? userId;
  String? customerName;
  int? userIndex;
  double? customerBalance;
  double? couponAmount;
  String? couponCode;

  /// As the cashier wrote it: an amount of money or a percentage, as [extraDiscountType] says.
  double? extraDiscount;
  String? extraDiscountType;
  bool? isUser;
  String? phoneNumber;

  /// When it was put aside. A sale that an earlier version put aside does not know.
  DateTime? heldAt;

  TemporaryCartListModel({
    this.cart,
    this.userId,
    this.customerName,
    this.userIndex,
    this.customerBalance,
    this.couponAmount,
    this.couponCode,
    this.extraDiscount,
    this.extraDiscountType,
    this.isUser,
    this.phoneNumber,
    this.heldAt,
  });

  List<CartModel> get lines => cart ?? const <CartModel>[];

  /// What its goods come to after what is taken off each of them.
  double get worth => lines.fold(0, (double sum, CartModel line) => sum + line.toPay);

  TemporaryCartListModel.fromJson(Map<String, dynamic> json) {
    if (json['cart'] != null) {
      cart = [];
      json['cart'].forEach((v) {
        cart!.add(CartModel.fromJson(v));
      });
    }
    userId = json['user_id'];
    userIndex = json['user_index'];
    customerName = json['customer_name'];
    customerBalance = doubleOf(json['customer_balance']);
    couponCode = json['coupon_code'];
    couponAmount = doubleOf(json['coupon_discount_amount']);
    extraDiscount = doubleOf(json['extra_discount']);
    extraDiscountType = json['extra_discount_type'];
    isUser = json['is_user'];
    phoneNumber = json['phone_number'];
    heldAt = DateTime.tryParse('${json['held_at']}');
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (cart != null) 'cart': <Map<String, dynamic>>[for (final CartModel line in cart!) line.toJson()],
        'user_id': userId,
        'user_index': userIndex,
        'customer_name': customerName,
        'customer_balance': customerBalance,
        'coupon_code': couponCode,
        'coupon_discount_amount': couponAmount,
        'extra_discount': extraDiscount,
        'extra_discount_type': extraDiscountType,
        'is_user': isUser,
        'phone_number': phoneNumber,
        'held_at': heldAt?.toIso8601String(),
      };
}
