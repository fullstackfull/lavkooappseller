import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';

/// The copy of a product an order keeps is handed out as it was written: one number written as text left the whole order empty.
void main() {
  Map<String, dynamic> copy({required bool asText}) {
    Object as(num number) => asText ? '$number' : number;

    return <String, dynamic>{
      'id': as(3991),
      'user_id': as(1),
      'name': 'Sun cream',
      'product_type': 'physical',
      'brand_id': as(14),
      'min_qty': as(1),
      'unit_price': as(46.75),
      'purchase_price': as(28.05),
      'discount': as(0),
      'current_stock': as(4),
      'free_shipping': as(0),
      'minimum_order_qty': as(1),
    };
  }

  for (final bool asText in <bool>[false, true]) {
    test('the copy is read with its numbers as ${asText ? 'text' : 'numbers'}',
        () {
      final ProductDetails product =
          ProductDetails.fromJson(copy(asText: asText));

      expect(product.id, 3991);
      expect(product.brandId, 14);
      expect(product.unitPrice, 46.75);
      expect(product.discount, 0);
      expect(product.currentStock, 4);
    });
  }
}
