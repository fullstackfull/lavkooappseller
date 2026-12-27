import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/title_and_description_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/services/ai_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

class _Products implements AddProductServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Assistant implements AiServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'the page that is leaving after a save does not ask for the names that were emptied',
      (WidgetTester tester) async {
    final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          decimals: 2,
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, 'SAR', 'SAR', 1),
          ]),
      shownCurrencyCode: 'SAR',
    );
    final AddProductController form =
        AddProductController(shopServiceInterface: _Products());
    form.titleControllerList.add(TextEditingController(text: 'Clay mask'));
    form.descriptionControllerList.add(TextEditingController(text: 'A mask'));

    await openWithWords(
      tester,
      Scaffold(
        body: Consumer<AddProductController>(
          builder: (_, AddProductController it, __) =>
              TitleAndDescriptionWidget(
                  resProvider: it, index: 0, langCode: 'en'),
        ),
      ),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<AddProductController>.value(value: form),
        ChangeNotifierProvider<SplashController>.value(value: splash),
        ChangeNotifierProvider<AiController>(
            create: (_) => AiController(aiServiceInterface: _Assistant())),
      ],
    );
    expect(find.text('Clay mask'), findsOneWidget);

    form.titleControllerList.clear();
    form.descriptionControllerList.clear();
    form.notifyListeners();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
