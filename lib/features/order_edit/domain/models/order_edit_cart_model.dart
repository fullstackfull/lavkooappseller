import 'dart:math' as math;

import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

/// A line of an order that is being changed: what it is, how many it held and how many it shall hold.
class OrderEditCartModel {
  OrderEditCartModel({
    required this.id,
    required this.price,
    required this.quantity,
    this.had = 0,
    this.stock,
    this.discountAmount = 0,
    this.taxAmount = 0,
    this.variant,
    this.product,
    this.taxModel,
    this.color,
    this.choice = const <String?, dynamic>{},
  });

  final int? id;
  final double? price;
  int quantity;

  /// How many of it the order holds as it is saved now. Nothing of a line that is only being added.
  final int had;

  /// How many there are of it, those that the order holds counted in.
  final int? stock;
  final double? discountAmount;
  final double? taxAmount;
  final String? variant;
  final Product? product;
  final String? taxModel;
  final String? color;
  final Map<String?, dynamic> choice;

  /// It is not sent any more, and stays in its place until the order is saved.
  bool isTakenOut = false;

  bool get isOrderProduct => had > 0;
  bool get isChanged => isTakenOut || quantity != had;

  /// Files are sent once they are paid, and a product that is gone has no price to be reckoned with again.
  bool get mayBeChanged => product != null && product!.productType != 'digital';

  int get least =>
      math.min(quantity, math.max(1, product?.minimumOrderQty ?? 1));
  int get most => math.max(quantity, math.max(stock ?? 0, had));

  bool isOf(int? product, String? variant) =>
      id == product && (this.variant ?? '') == (variant ?? '');

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id ?? 0,
        'price': price ?? 0,
        'discount_amount': discountAmount ?? 0,
        'quantity': quantity,
        'tax_amount': taxAmount ?? 0,
        'variant': variant ?? '',
        'product': product?.toJson() ?? <String, dynamic>{},
        'tax_model': taxModel ?? '',
        'is_order_product': isOrderProduct,
        'color': color ?? '',
        'choice': <Map<String, dynamic>>[
          for (final MapEntry<String?, dynamic> one in choice.entries)
            <String, dynamic>{'key': one.key, 'value': one.value},
        ],
      };
}
