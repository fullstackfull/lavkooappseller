import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/finance_control/controllers/finance_control_controller.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/services/finance_control_service_interface.dart';
import 'package:syriacosmeticsmanger/features/finance_control/screens/finance_control_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

import 'market_money/support/money_store.dart';
import 'support/a_page_with_words.dart';

const Map<String, dynamic> _twoCurrencies = <String, dynamic>{
  'from': '2026-11-27',
  'to': '2026-12-27',
  'delivered': <String, dynamic>{'lines': 90, 'orders': 38, 'gross': null},
  'recorded': <String, dynamic>{
    'lines': 131,
    'commission': null,
    'net': null,
    'source': 'commission_ledger'
  },
  'credited': <String, dynamic>{'entries': 131, 'amount': null},
  'gaps': <String, dynamic>{
    'lines_without_earning': <String, dynamic>{
      'count': 1,
      'amount': null,
      'sample': <Map<String, dynamic>>[
        <String, dynamic>{
          'order_detail_id': 11813,
          'order_id': 105463,
          'qty': 2,
          'price': 268.25,
          'created_at': '2026-12-05 15:36:12'
        },
      ],
    },
    'earnings_without_credit': <String, dynamic>{
      'count': 0,
      'amount': null,
      'sample': <Object>[]
    },
  },
  'delivered_by_currency': <Map<String, dynamic>>[
    <String, dynamic>{
      'currency_code': 'AED',
      'lines': 49,
      'orders': 20,
      'gross': 4976.33
    },
    <String, dynamic>{
      'currency_code': 'SAR',
      'lines': 41,
      'orders': 18,
      'gross': 5851.37
    },
  ],
  'recorded_by_currency': <Map<String, dynamic>>[
    <String, dynamic>{
      'currency_code': 'AED',
      'lines': 74,
      'commission': 508.04,
      'net': 6265.40
    },
    <String, dynamic>{
      'currency_code': 'SAR',
      'lines': 57,
      'commission': 516.98,
      'net': 6375.30
    },
  ],
  'credited_by_currency': <Map<String, dynamic>>[
    <String, dynamic>{'currency_code': 'AED', 'entries': 74, 'amount': 6265.40},
    <String, dynamic>{'currency_code': 'SAR', 'entries': 57, 'amount': 6375.30},
  ],
  'reconciles': null,
  'totals_refused_because': 'totals_of_different_currencies_are_not_added',
};

class _Finance implements FinanceControlServiceInterface {
  @override
  Future<dynamic> getReconciliation({String? from, String? to}) async =>
      answered(_twoCurrencies);

  @override
  Future<dynamic> getPriceChanges({int? productId, String? source}) async =>
      answered(<String, dynamic>{'changes': <Object>[]});

  @override
  Future<dynamic> getPricingPolicy() async => answered(<String, dynamic>{});

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'a period in two currencies shows the figures of each, and never a zero or a verdict',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          decimals: 2,
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, 'SAR', 'SAR', 1)
          ]),
      shownCurrencyCode: 'SAR',
    );
    await openWithWords(tester, const FinanceControlScreen(),
        providers: <ChangeNotifierProvider<dynamic>>[
          ChangeNotifierProvider<SplashController>.value(value: splash),
          ChangeNotifierProvider<FinanceControlController>(
              create: (_) => FinanceControlController(
                  financeControlServiceInterface: _Finance())),
        ]);
    await tester.pump(const Duration(seconds: 1));

    for (final String figure in <String>[
      '4,976.33',
      '5,851.37',
      '6,265.40',
      '6,375.30'
    ]) {
      expect(find.textContaining(figure), findsWidgets, reason: figure);
    }
    for (final RegExp paidIn in <RegExp>[
      RegExp(r'AED\s*6,265\.40'),
      RegExp(r'SAR\s*6,375\.30'),
    ]) {
      expect(find.textContaining(paidIn), findsOneWidget);
    }
    expect(find.text('لا تُجمع الإجماليات بعملات مختلفة'), findsOneWidget);
    expect(find.textContaining('0.00'), findsNothing);
    expect(find.text('هناك ما لا يتطابق في هذه الفترة.'), findsNothing);
    expect(find.text('#105463'), findsOneWidget);
    expect(find.text('5 ديسمبر 2026'), findsOneWidget);
  });
}
