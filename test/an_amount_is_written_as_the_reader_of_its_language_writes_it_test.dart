import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

import 'market_money/support/money_store.dart';

/// A French reader sees "1 234,50 €" and an Italian "1.234,50 €", with spaces a line is never broken at; to everybody else an amount stands
/// as it always did, and what is typed, sent or counted with is the same in every language.
///
///   flutter test test/an_amount_is_written_as_the_reader_of_its_language_writes_it_test.dart
const List<double> _amounts = <double>[1234.5, 0.99, 1000000, -1234.5, 0];

const Map<String, List<String>> _figures = <String, List<String>>{
  'fr': <String>[
    '1\u00A0234,50',
    '0,99',
    '1\u00A0000\u00A0000,00',
    '-1\u00A0234,50',
    '0,00',
  ],
  'it': <String>['1.234,50', '0,99', '1.000.000,00', '-1.234,50', '0,00'],
  'en': <String>['1,234.50', '0.99', '1,000,000.00', '-1,234.50', '0.00'],
  'ar': <String>['1,234.50', '0.99', '1,000,000.00', '-1,234.50', '0.00'],
};

bool _hasItsOwnWay(String language) => language == 'fr' || language == 'it';

/// What [write] says to a reader of [language] in a shop that sells in euro.
Future<T> _said<T>(WidgetTester tester, String language,
    T Function(BuildContext context) write) async {
  final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
          currencyModel: 'single_currency',
          symbolPosition: 'left',
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, '€', 'EUR', 1),
            moneyStoreCurrency(2, r'$', 'USD', 1),
          ]),
      shownCurrencyCode: 'EUR');
  late T said;
  await tester.pumpWidget(ChangeNotifierProvider<SplashController>.value(
    value: splash,
    child: MaterialApp(
      locale: Locale(language),
      supportedLocales: <Locale>[
        for (final String code in _figures.keys) Locale(code)
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Builder(builder: (BuildContext context) {
        said = write(context);
        return const SizedBox();
      }),
    ),
  ));
  await tester.pump();

  return said;
}

void main() {
  tearDown(() => MarketMoney.lookUpWith(null));

  for (final MapEntry<String, List<String>> language in _figures.entries) {
    final String code = language.key;
    final List<String> besideTheSign = <String>[
      for (final String figure in language.value)
        _hasItsOwnWay(code) ? '$figure\u00A0€' : '€$figure'
    ];
    final List<String> besideTheCode = <String>[
      for (final String figure in language.value)
        _hasItsOwnWay(code) ? '$figure\u00A0EUR' : 'EUR $figure'
    ];

    testWidgets('the money of the platform follows $code',
        (WidgetTester tester) async {
      MarketMoney.lookUpWith(() => null);

      final List<List<String>> said = await _said(
          tester,
          code,
          (BuildContext context) => <List<String>>[
                for (final String Function(double amount) write
                    in <String Function(double)>[
                  (double amount) =>
                      PriceConverter.convertPrice(context, amount),
                  (double amount) =>
                      PriceConverter.convertPriceForWithdraw(context, amount),
                  (double amount) =>
                      PriceConverter.getUnitCurrency(context, amount),
                  (double amount) => PriceConverter.amountOfBalance(
                      context, amount, const <String>[]),
                ])
                  _amounts.map(write).toList(),
              ]);

      expect(said, everyElement(besideTheSign));
    });

    testWidgets('the money of a market follows $code',
        (WidgetTester tester) async {
      MarketMoney.lookUpWith(() => MarketMoney.forCurrency('EUR'));

      final List<List<String>> said = await _said(
          tester,
          code,
          (BuildContext context) => <List<String>>[
                for (final String Function(double amount) write
                    in <String Function(double)>[
                  (double amount) =>
                      PriceConverter.convertPrice(context, amount),
                  (double amount) =>
                      PriceConverter.convertPriceForWithdraw(context, amount),
                  (double amount) => PriceConverter.amountOfBalance(
                      context, amount, const <String>['EUR']),
                  (double amount) => RiderMoney.ofRow(context, amount, 'EUR'),
                ])
                  _amounts.map(write).toList(),
              ]);

      expect(said, everyElement(besideTheCode));
    });

    testWidgets('a figure that names its currency elsewhere follows $code',
        (WidgetTester tester) async {
      final List<List<String>> said = await _said(
          tester,
          code,
          (BuildContext context) => <List<String>>[
                for (final double amount in _amounts)
                  <String>[
                    PriceConverter.convertPriceWithoutMark(context, amount),
                    PriceConverter.amountOfCurrency(context, amount, 'EUR'),
                  ],
              ]);

      expect(said, <List<String>>[
        for (final String figure in language.value) <String>[figure, figure]
      ]);
    });

    testWidgets('what is typed, sent and counted with is the same in $code',
        (WidgetTester tester) async {
      final List<Object> said = await _said(
          tester,
          code,
          (BuildContext context) => <Object>[
                PriceConverter.amountToType(context, 1234.5),
                PriceConverter.convertPriceWithoutSymbol(context, 1234.5),
                PriceConverter.convertPriceWithoutSymbolForWithdraw(
                    context, 1234.5),
                PriceConverter.discountCalculationWithOutSymbol(
                    context, 1234.5, 1234.5, 'amount'),
                PriceConverter.reverseConvertPriceWithoutSymbol(
                    context, 1234.5),
                PriceConverter.convertAmount(1234.5, context),
              ]);

      expect(said, <Object>[
        '1234.50',
        '1234.50',
        '1234.50',
        '1234.50',
        '1234.5',
        1234.5
      ]);
    });
  }

  test('an amount that is typed stands beside its mark as it is read', () {
    expect(
        AmountInWords.typed('12.5', mark: '€', language: 'fr'), '12,5\u00A0€');
    expect(
        AmountInWords.typed('12.5', mark: 'EUR', language: 'en'), 'EUR 12.5');
    expect(
        AmountInWords.typed('12.5',
            mark: 'EUR', language: 'ar', isMarkFirst: false),
        '12.5 EUR');
  });

  test('an amount is drawn with its decimals and its sign apart', () {
    List<String?> partsOf(String text) =>
        (lavkooFigureSpan(text, size: 30).children ?? <InlineSpan>[])
            .map((InlineSpan part) => (part as TextSpan).text)
            .toList();

    expect(partsOf('1\u00A0234,50\u00A0€'),
        <String>['1\u00A0234', ',50', '\u00A0€']);
    expect(partsOf('-1.234,50\u00A0€'), <String>['-1.234', ',50', '\u00A0€']);
    expect(partsOf('0,99\u00A0EUR'), <String>['0', ',99', '\u00A0EUR']);
    expect(partsOf('EUR 1,234.50'), <String>['EUR ', '1,234', '.50']);
    expect(partsOf('1,234'), <String>['1,234']);
    for (final String figure in _figures.values.expand((it) => it)) {
      expect(LavkooFigureText.isFigure('$figure\u00A0€'), isTrue,
          reason: figure);
    }
  });

  test('a part of a hundred follows the language', () {
    expect(AmountInWords.percent('12.5', language: 'fr'), '12,5\u00A0%');
    expect(AmountInWords.percent('12.5', language: 'it'), '12,5%');
    expect(AmountInWords.percent('12.5', language: 'en'), '12.5%');
    expect(AmountInWords.percent('12.5', language: 'ar'), '12.5%');
  });

  test('the pages of the platform write what the server sent the same way', () {
    String said(String language) =>
        PlatformAdminTexts.money('1234567.50', 'EUR', language: language);
    expect(said('fr'), '1\u00A0234\u00A0567,50\u00A0EUR');
    expect(said('it'), '1.234.567,50\u00A0EUR');
    expect(said('en'), 'EUR 1,234,567.50');
    expect(said('ar'), 'EUR 1,234,567.50');
    expect(PlatformAdminTexts.money('5', null, language: 'en'), '5');
    expect(PlatformAdminTexts.codeFirst('1,234.50 EUR', language: 'ar'),
        'EUR 1,234.50');
    expect(PlatformAdminTexts.codeFirst('1.234,50\u00A0EUR', language: 'it'),
        '1.234,50\u00A0EUR');
  });
}
