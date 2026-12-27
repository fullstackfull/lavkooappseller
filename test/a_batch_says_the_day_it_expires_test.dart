import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/inventory/controllers/inventory_controller.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/services/inventory_service_interface.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/inventory_view.dart';

import 'support/a_page_with_words.dart';

class _Service implements InventoryServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Object>.value(answered(switch (invocation.memberName) {
        #getOverview => <String, Object>{
            'batches_enabled': true,
            'total_units': 20
          },
        #getBatches => <String, Object>{
            'expiring_soon': <Object>[
              <String, Object>{
                'id': 1,
                'product_id': 43,
                'batch_number': 'B-SOON',
                'expiry_date': '2027-01-08',
                'quantity': 14
              }
            ],
            'expired': <Object>[
              <String, Object>{
                'id': 2,
                'product_id': 54,
                'batch_number': 'B-OLD',
                'expiry_date': '2026-12-21T12:00:00.000000Z',
                'quantity': 6
              }
            ],
          },
        _ => <String, Object>{},
      }));
}

void main() {
  testWidgets(
      'a batch says the day it expires and not the instant the server keeps',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold(body: InventoryView()),
        providers: <ChangeNotifierProvider<InventoryController>>[
          ChangeNotifierProvider<InventoryController>(
              create: (_) =>
                  InventoryController(inventoryServiceInterface: _Service())),
        ]);

    expect(find.textContaining('تنتهي في 8 '), findsOneWidget);
    expect(find.textContaining('انتهت في 21 '), findsOneWidget);
    expect(find.textContaining('T12:00'), findsNothing);
  });

  testWidgets('the stock of one product names only its own batches',
      (WidgetTester tester) async {
    await openWithWords(
        tester, const Scaffold(body: InventoryView(productId: 43)),
        providers: <ChangeNotifierProvider<InventoryController>>[
          ChangeNotifierProvider<InventoryController>(
              create: (_) =>
                  InventoryController(inventoryServiceInterface: _Service())),
        ]);

    expect(find.text('B-SOON'), findsOneWidget);
    expect(find.text('B-OLD'), findsNothing);
  });
}
