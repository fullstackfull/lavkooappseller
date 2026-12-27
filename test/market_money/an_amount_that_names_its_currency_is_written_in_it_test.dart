import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/statement/domain/models/statement_models.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_details_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

import '../support/a_page_with_words.dart';
import 'support/money_store.dart';

/// A shop that sells in two markets reads its account and its orders in one app: a line of dirhams or of dinars never wears the riyal of the market
/// the app stands in.
void main() {
  Future<String> written(WidgetTester tester, String? currencyCode) async {
    final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
        currencyModel: 'single_currency',
        symbolPosition: 'left',
        currencies: <Map<String, dynamic>>[
          moneyStoreCurrency(1, 'SR', 'SAR', 1)
        ],
      ),
      shownCurrencyCode: 'SAR',
    );

    await tester.pumpWidget(ChangeNotifierProvider<SplashController>.value(
      value: splash,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: AmountsInWidget(
          currencyCode: currencyCode,
          child: Builder(
              builder: (BuildContext context) =>
                  Text(PriceConverter.convertPrice(context, 96.49))),
        ),
      ),
    ));

    return tester.widget<Text>(find.byType(Text)).data!;
  }

  testWidgets('an amount of an order in dirhams is written in dirhams',
      (WidgetTester tester) async {
    expect(await written(tester, 'AED'), contains('AED'));
  });

  testWidgets('an amount in dinars has three decimals',
      (WidgetTester tester) async {
    expect(await written(tester, 'KWD'),
        allOf(contains('KWD'), contains('96.490')));
  });

  testWidgets('an amount that names no currency stays in the money of the shop',
      (WidgetTester tester) async {
    expect(await written(tester, null), contains('SR'));
  });

  testWidgets(
      'what a return did to the balance is written in the currency of its line',
      (WidgetTester tester) async {
    final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, 'SR', 'SAR', 1)
          ]),
      shownCurrencyCode: 'SAR',
    );
    ReturnLedgerLineWidget line(Object? currency) => ReturnLedgerLineWidget(
            entry: ReturnLedgerEntryModel.fromJson(<String, dynamic>{
          'entry_type': 'refund',
          'debit': 96.49,
          'currency': currency
        }));

    await tester.pumpWidget(ChangeNotifierProvider<SplashController>.value(
      value: splash,
      child: MaterialApp(
          home: Scaffold(
              body: Column(children: <Widget>[line('AED'), line(null)]))),
    ));

    expect(find.textContaining('AED'), findsOneWidget);
    expect(find.textContaining('SR'), findsOneWidget);
  });

  testWidgets(
      'a withdrawal asked from the balance of another country is written in its currency, in the list and in its details',
      (WidgetTester tester) async {
    TransactionModel request(String? currency) =>
        TransactionModel.fromJson(<String, dynamic>{
          'id': 29,
          'seller_id': 2,
          'amount': '8465.50',
          'approved': 1,
          'created_at': '2026-12-26T03:00:00.000000Z',
          'currency_code': currency
        });
    await openWithWords(
      tester,
      Scaffold(
          body: ListView(children: <Widget>[
        TransactionWidget(transactionModel: request('AED')),
        TransactionDetailsWidget(transactionModel: request('AED')),
        TransactionWidget(transactionModel: request(null))
      ])),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<SplashController>.value(
          value: await loadedSplashController(
            config: moneyStoreConfig(
                currencyModel: 'single_currency',
                symbolPosition: 'left',
                currencies: <Map<String, dynamic>>[
                  moneyStoreCurrency(1, 'SR', 'SAR', 1)
                ]),
            shownCurrencyCode: 'SAR',
          ),
        ),
      ],
    );

    expect(find.textContaining('AED'), findsNWidgets(2));
    expect(find.textContaining('SR'), findsOneWidget);
  });

  test('a line of the statement keeps the currency the server named', () {
    expect(
        StatementEntryModel.fromJson(const <String, dynamic>{
          'id': 1,
          'credit': 5,
          'currency_code': 'AED'
        }).currencyCode,
        'AED');
  });
}
