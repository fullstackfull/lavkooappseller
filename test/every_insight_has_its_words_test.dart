import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The titles the server gives an insight of the action centre (`app/Services/SellerIntelligence/Producers`). It sends the key, and the app says it.
const List<String> _titles = <String>[
  'insight_brand_listings_blocked',
  'insight_brand_not_claimed',
  'insight_delivered_without_earning',
  'insight_duplicate_barcodes',
  'insight_inventory_not_moving',
  'insight_listing_hidden_with_stock',
  'insight_listing_incomplete',
  'insight_listing_live_without_stock',
  'insight_missing_required_attributes',
  'insight_order_due_soon',
  'insight_order_late',
  'insight_order_state_canceled_paid',
  'insight_order_state_delivered_unpaid',
  'insight_order_stuck',
  'insight_out_of_stock',
  'insight_price_below_cost',
  'insight_price_dropped_sharply',
  'insight_price_rose_sharply',
  'insight_product_rejected',
  'insight_refund_response_overdue',
  'insight_returns_awaiting_processing',
  'insight_running_out',
  'insight_shipments_not_moving',
];

void main() {
  for (final String language in <String>['ar', 'en']) {
    test('every insight of the action centre has a title in $language', () {
      final Map<String, dynamic> words =
          jsonDecode(File('assets/language/$language.json').readAsStringSync())
              as Map<String, dynamic>;

      expect(
          _titles
              .where((String title) => (words[title] as String? ?? '').isEmpty),
          isEmpty);
    });
  }
}
