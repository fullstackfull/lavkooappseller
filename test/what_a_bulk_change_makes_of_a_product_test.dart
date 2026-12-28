import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/bulk_change.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/what_was_not_changed_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';

import 'support/a_page_with_words.dart';

/// What the sheet of a bulk change shows before it is sent is reckoned as the platform reckons it, and what a change did not reach is told by
/// its reason.
void main() {
  Becoming priceOf(Product product, String mode, num value) =>
      BulkChange(isPrice: true, mode: mode, value: value).on(product);
  Becoming stockOf(Product product, String mode, num value) =>
      BulkChange(isPrice: false, mode: mode, value: value).on(product);

  group('a price', () {
    final Product serum = Product(
        id: 1,
        name: 'Rose serum',
        unitPrice: 80,
        discount: 10,
        discountType: 'flat');

    test('is set, raised and lowered', () {
      expect(priceOf(serum, 'set', 95).after, 95);
      expect(priceOf(serum, 'increase_percent', 10).after, 88);
      expect(priceOf(serum, 'decrease_percent', 25).after, 60);
      expect(priceOf(serum, 'increase_amount', 5.5).after, 85.5);
      expect(priceOf(serum, 'decrease_amount', 30).after, 50);
    });

    test('stays where it would be nothing, or not above its own discount', () {
      expect(priceOf(serum, 'decrease_amount', 80),
          (after: null, whyNot: 'bulk_reason_price_would_be_zero_or_less'));
      expect(priceOf(serum, 'set', 10),
          (after: null, whyNot: 'bulk_reason_discount_not_below_price'));
      expect(
          priceOf(
                  Product(
                      id: 2,
                      unitPrice: 80,
                      discount: 90,
                      discountType: 'percent'),
                  'set',
                  10)
              .after,
          10,
          reason: 'a discount in percent is never more than the price');
    });

    test('that is not known is not made up', () {
      final Product unknown = Product(id: 3, name: 'Chosen from a receipt');

      expect(priceOf(unknown, 'increase_percent', 10),
          (after: null, whyNot: null));
      expect(priceOf(unknown, 'set', 20).after, 20);
    });
  });

  group('a stock', () {
    final Product serum = Product(id: 1, currentStock: 12);

    test('is set, filled up and taken from', () {
      expect(stockOf(serum, 'set', 40).after, 40);
      expect(stockOf(serum, 'increase', 8).after, 20);
      expect(stockOf(serum, 'decrease', 12).after, 0);
    });

    test('stays where it would go below nothing, or belongs to the variants',
        () {
      expect(stockOf(serum, 'decrease', 13).whyNot,
          'bulk_reason_adjustment_would_make_stock_negative');
      expect(
          stockOf(
                  Product(
                      id: 2,
                      currentStock: 12,
                      variation: <Variation>[Variation(type: '30 ml')]),
                  'set',
                  5)
              .whyNot,
          'bulk_reason_variant_stock_must_be_set_per_variant');
    });

    test('the products that stay are counted', () {
      expect(
          const BulkChange(isPrice: false, mode: 'decrease', value: 10)
              .leaves(<Product>[
            serum,
            Product(id: 2, currentStock: 4),
            Product(id: 3, currentStock: 9)
          ]),
          2);
    });
  });

  testWidgets(
      'what was not changed stands under its reason, which is said once',
      (WidgetTester tester) async {
    await openWithWords(
      tester,
      locale: const Locale('en', 'US'),
      Material(
        child: WhatWasNotChangedWidget(
          isSaving: false,
          onSave: () {},
          failures: const <BulkJobFailure>[
            BulkJobFailure(
                productId: 1,
                name: 'Rose serum',
                message: 'Discount must be lower than the price'),
            BulkJobFailure(
                productId: 2,
                name: 'Night cream',
                message: 'Discount must be lower than the price'),
            BulkJobFailure(
                productId: 99, message: 'Product not found in your catalogue'),
          ],
        ),
      ),
    );

    expect(find.text('Discount must be lower than the price'), findsOneWidget);
    expect(find.text('Rose serum'), findsOneWidget);
    expect(find.text('Night cream'), findsOneWidget);
    expect(find.text('Product number 99'), findsOneWidget);
  });
}
