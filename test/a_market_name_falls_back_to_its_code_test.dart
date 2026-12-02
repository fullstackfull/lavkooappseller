import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';

/// A1-429, the naming half: a market the shop opens after this release has no translated name in this build, and the app says something
/// rather than nothing.
///
/// `MarketNames.of` was a switch over the six constants of `MarketScope`, which is exhaustive by construction -- there was no seventh case
/// to write. Now the names are kept by COUNTRY CODE and a code this build has no string for is printed AS the code: a seller who sees `EG`
/// in their market list can tell their markets apart and ask what it is, and a seller shown a blank row cannot. The customer app made the
/// same choice in `OrderCountryName.ofCode`.
///
/// In these tests `getTranslated` has no localisation to read, so it answers the KEY it was given -- which is what makes the distinction
/// visible: a market this build knows answers its translation KEY, and a market it does not answers the CODE itself.
void main() {
  Future<String?> nameOf(
      WidgetTester tester, String? Function(BuildContext) read) async {
    String? name;
    await tester.pumpWidget(Builder(builder: (BuildContext context) {
      name = read(context);

      return const SizedBox.shrink();
    }));

    return name;
  }

  testWidgets('each market this build was released with keeps the name it had',
      (WidgetTester tester) async {
    for (final MapEntry<MarketScope, String> expected in <MarketScope, String>{
      MarketScope.saudiArabia: 'market_saudi_arabia',
      MarketScope.unitedArabEmirates: 'market_united_arab_emirates',
      MarketScope.kuwait: 'market_kuwait',
      MarketScope.qatar: 'market_qatar',
      MarketScope.bahrain: 'market_bahrain',
      MarketScope.oman: 'market_oman',
    }.entries) {
      expect(
        await nameOf(tester,
            (BuildContext context) => MarketNames.of(expected.key, context)),
        expected.value,
        reason:
            'the six strings are the strings they were: this change must not rename a market',
      );
    }
  });

  testWidgets(
      'All Markets has no name, because it is a way of looking and not a market',
      (WidgetTester tester) async {
    expect(
      await nameOf(
          tester,
          (BuildContext context) =>
              MarketNames.of(MarketScope.allMarkets, context)),
      isNull,
    );
  });

  testWidgets(
      'a market the server opened and this build has no string for is named by its code',
      (WidgetTester tester) async {
    expect(
      await nameOf(
          tester, (BuildContext context) => MarketNames.ofCode('EG', context)),
      'EG',
      reason: 'the code is something a seller can act on; a blank row is not',
    );
    expect(
      await nameOf(
          tester, (BuildContext context) => MarketNames.ofCode('eg', context)),
      'EG',
      reason: 'a code is a code whatever case the server sent it in',
    );
  });

  testWidgets('no market named is no name at all', (WidgetTester tester) async {
    expect(
        await nameOf(tester,
            (BuildContext context) => MarketNames.ofCode(null, context)),
        isNull);
    expect(
        await nameOf(tester,
            (BuildContext context) => MarketNames.ofCode('   ', context)),
        isNull);
  });

  testWidgets(
      'a known code is named through the same door, so the two ways cannot drift apart',
      (WidgetTester tester) async {
    expect(
      await nameOf(
          tester, (BuildContext context) => MarketNames.ofCode('KW', context)),
      await nameOf(
          tester,
          (BuildContext context) =>
              MarketNames.of(MarketScope.kuwait, context)),
    );
  });
}
