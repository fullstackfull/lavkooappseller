import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

/// What a product costs as a buyer reads it, written in the money it is sold in: now, before, and how much was taken off.
@immutable
class ProductPrice {
  const ProductPrice._({
    required this.now,
    required this.before,
    required this.off,
  });

  /// [unitPrice] is given for one choice of the product, which has a price of its own.
  factory ProductPrice.of(BuildContext context, Product product,
      {double? unitPrice}) {
    final double price = unitPrice ?? product.unitPrice ?? 0;
    final ({double amount, String? type, bool isClearance}) discount =
        discountOf(product);
    String written(double amount, {double? discount, String? type}) =>
        PriceConverter.convertPrice(context, amount,
            discount: discount, discountType: type, money: product.money);
    final bool isReduced = discount.amount > 0;
    final bool isAPart =
        discount.type == 'percent' || discount.type == 'percentage';

    return ProductPrice._(
      now: written(price, discount: discount.amount, type: discount.type),
      before: isReduced ? written(price) : null,
      off: !isReduced
          ? null
          : isAPart
              ? PriceConverter.percentageCalculation(
                  context, price, discount.amount, discount.type)
              : '-${written(discount.amount)}',
    );
  }

  final String now;
  final String? before;
  final String? off;

  /// What is taken off its price: a clearance sale comes before its own discount.
  static ({double amount, String? type, bool isClearance}) discountOf(
      Product product) {
    final ClearanceSale? sale = product.clearanceSale;

    return (sale?.discountAmount ?? 0) > 0
        ? (
            amount: sale!.discountAmount!.toDouble(),
            type: sale.discountType,
            isClearance: true
          )
        : (
            amount: product.discount ?? 0,
            type: product.discountType,
            isClearance: false
          );
  }
}
