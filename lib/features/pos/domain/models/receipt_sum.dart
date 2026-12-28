import 'dart:math' as math;

import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';

/// What the lines of a counter sale come to. The total is the one the server charged and never one of the app's own.
class ReceiptSum {
  factory ReceiptSum.of(InvoiceModel sale) {
    double goods = 0;
    double discount = 0;
    for (final InvoiceLine line in sale.lines) {
      goods += line.total;
      discount += line.discount;
    }
    final double coupon = sale.discountAmount ?? 0;
    final double extra = sale.extraDiscount ?? 0;

    return ReceiptSum(
      goods: goods,
      discount: discount,
      coupon: coupon,
      extraDiscount: sale.extraDiscountType == 'percent'
          ? (goods - discount - coupon) * extra / 100
          : extra,
      tax: sale.totalTaxAmount ?? 0,
      total: sale.orderAmount ?? 0,
      paid: sale.paidAmount ?? sale.orderAmount ?? 0,
    );
  }

  const ReceiptSum({
    required this.goods,
    required this.discount,
    required this.coupon,
    required this.extraDiscount,
    required this.tax,
    required this.total,
    required this.paid,
  });

  final double goods;
  final double discount;
  final double coupon;
  final double extraDiscount;
  final double tax;
  final double total;
  final double paid;

  /// What the cashier hands back: nothing where less than a coin is left over by rounding.
  double get change => math.max(0, paid - total);
}
