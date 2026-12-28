import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What may be taken off a product in the sale.
abstract final class ClearanceDiscount {
  /// The lowest price the product is sold at. A fixed discount above it is refused by the server, in the
  /// money of the product.
  static double _cheapestPriceOf(BuildContext context, Product? product) {
    final List<Variation>? kinds = product?.variation;

    return kinds == null || kinds.isEmpty
        ? product?.unitPrice ?? 0
        : Provider.of<ClearanceSaleController>(context, listen: false)
            .getMinMaxValues(kinds)
            .minPrice;
  }

  /// What is wrong with the discount [typed] for [product], or nothing. [type] is `percent` or `amount`.
  static String? faultOf(BuildContext context,
      {required String typed,
      required String? type,
      required Product? product,
      required ProductMoney? money}) {
    final double? amount = double.tryParse(typed);
    if (amount == null) return getTranslated('discount_amount_is', context);
    if (type == 'percent') {
      return amount > 100
          ? getTranslated('discount_cannot_grater_then', context)
          : null;
    }

    return amount >
            PriceConverter.convertAmount(
                _cheapestPriceOf(context, product), context, money: money)
        ? getTranslated(
            'discount_amount_cannot_grater_then_product_price', context)
        : null;
  }
}
