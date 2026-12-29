import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

/// What a product becomes by a change, or the word for why it stays as it is. Neither where the app does not know what it is now.
typedef Becoming = ({num? after, String? whyNot});

/// One change for many products, reckoned on the phone the way the platform reckons it (`BulkPriceOperation`, `BulkStockOperation`), so
/// the seller sees what becomes of the goods before anything is sent. The platform reckons again, and its receipt has the last word.
class BulkChange {
  const BulkChange(
      {required this.isPrice, required this.mode, required this.value});

  final bool isPrice;
  final String mode;
  final num value;

  /// How many of the [goods] it would leave as they are.
  int leaves(Iterable<Product> goods) =>
      goods.where((Product product) => on(product).whyNot != null).length;

  Becoming on(Product product) =>
      isPrice ? _priceOf(product) : _stockOf(product);

  Becoming _priceOf(Product product) {
    final double? price = product.unitPrice;
    final num? after = switch (mode) {
      'set' => value,
      _ when price == null => null,
      'increase_percent' => price + price * value / 100,
      'decrease_percent' => price - price * value / 100,
      'increase_amount' => price + value,
      _ => price - value,
    };
    if (after == null) return (after: null, whyNot: null);
    if (after <= 0) {
      return (after: null, whyNot: 'bulk_reason_price_would_be_zero_or_less');
    }

    return product.discountType != 'percent' && (product.discount ?? 0) >= after
        ? (after: null, whyNot: 'bulk_reason_discount_not_below_price')
        : (after: after, whyNot: null);
  }

  Becoming _stockOf(Product product) {
    if (product.variation?.isNotEmpty ?? false) {
      return (
        after: null,
        whyNot: 'bulk_reason_variant_stock_must_be_set_per_variant'
      );
    }
    final int? stock = product.currentStock;
    final num? after = switch (mode) {
      'set' => value,
      _ when stock == null => null,
      'increase' => stock + value,
      _ => stock - value,
    };

    return after != null && after < 0
        ? (
            after: null,
            whyNot: 'bulk_reason_adjustment_would_make_stock_negative'
          )
        : (after: after, whyNot: null);
  }
}
