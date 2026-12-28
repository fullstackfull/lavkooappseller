import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';

/// The parts of an order's bill, and what they come to.
class OrderBill {
  const OrderBill._({
    required this.itemsPrice,
    required this.discount,
    required this.tax,
    required this.coupon,
    required this.shipping,
    required this.isFreeShipping,
    required this.extraDiscount,
    required this.referral,
    required this.isOnlyDigital,
  });

  factory OrderBill.of(List<OrderDetailsModel> lines) {
    final Order order = lines.first.order!;
    double itemsPrice = 0;
    double discount = 0;
    for (final OrderDetailsModel line in lines) {
      itemsPrice += (line.price ?? 0) * (line.qty ?? 0);
      discount += line.discount ?? 0;
    }
    final double coupon = order.discountAmount ?? 0;
    final double extra = order.extraDiscount ?? 0;

    return OrderBill._(
      itemsPrice: itemsPrice,
      discount: discount,
      tax: order.totalTaxAmount ?? 0,
      coupon: coupon,
      shipping: order.shippingCost ?? 0,
      isFreeShipping: order.isShippingFree ?? false,
      extraDiscount: !order.isOfTheTill
          ? 0
          : order.extraDiscountType == 'percent'
              ? (itemsPrice - coupon - discount) * (extra / 100)
              : extra,
      referral: order.isOfTheTill ? 0 : order.referAndEarnDiscount ?? 0,
      isOnlyDigital: !lines.any((OrderDetailsModel line) =>
          line.productDetails?.productType == 'physical'),
    );
  }

  final double itemsPrice;
  final double discount;
  final double tax;
  final double coupon;
  final double shipping;
  final bool isFreeShipping;
  final double extraDiscount;
  final double referral;

  /// Nothing of it travels: there is no fee for it and nobody who carries it.
  final bool isOnlyDigital;

  double get total =>
      itemsPrice +
      tax -
      discount +
      (isFreeShipping ? 0 : shipping) -
      coupon -
      extraDiscount -
      referral;
}
