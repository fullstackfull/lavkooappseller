import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/features/control_tower/widgets/control_tower_widgets.dart';
import 'package:syriacosmeticsmanger/features/inventory/controllers/inventory_controller.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/services/inventory_service_interface.dart';
import 'package:syriacosmeticsmanger/features/inventory/screens/inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

class _Movements implements InventoryServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(answered(<String, dynamic>{
        'movements': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'type': 'return',
            'qty_change': 1,
            'reason': 'Damaged on arrival',
            'note': 'order_edited'
          },
          <String, dynamic>{
            'id': 2,
            'type': 'adjustment',
            'qty_change': -1,
            'reason': 'damaged'
          },
        ],
      }));
}

void main() {
  testWidgets('A movement of stock never shows the key of a word',
      (WidgetTester tester) async {
    await openWithWords(tester, const InventoryScreen(),
        locale: const Locale('en', 'US'),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<InventoryController>(
              create: (_) =>
                  InventoryController(inventoryServiceInterface: _Movements())),
        ]);
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('Damaged on arrival', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('reason_', findRichText: true), findsNothing);
    expect(
        find.textContaining('order_edited', findRichText: true), findsNothing);
  });

  testWidgets('A matter of the control tower is worth its own currency',
      (WidgetTester tester) async {
    final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          currencies: <Map<String, Object?>>[
            moneyStoreCurrency(1, 'SR', 'SAR', 1),
            moneyStoreCurrency(2, 'AED', 'AED', 1),
          ]),
      shownCurrencyCode: 'SAR',
    );
    await openWithWords(
      tester,
      Scaffold(
        body: IssueCardWidget(
          issue: IssueModel.fromJson(const <String, dynamic>{
            'id': 1,
            'title': 'x',
            'impact': 757.2,
            'impact_currency': 'AED'
          }),
        ),
      ),
      locale: const Locale('en', 'US'),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<SplashController>.value(value: splash)
      ],
    );

    expect(find.textContaining('AED'), findsOneWidget);
    expect(find.textContaining('SAR'), findsNothing);
  });
}
