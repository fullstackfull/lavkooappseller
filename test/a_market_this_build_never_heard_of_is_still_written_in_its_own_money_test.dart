import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/offered_market.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// A1-429, the half that lives in this app: the apps learn their markets FROM the backend, not from a list inside themselves.
///
/// **What was wrong, and it was not the list.** `MarketScope` compiles the six GCC markets with their currencies AND their decimals, so a
/// seventh market the shop opens is listed by the server, offered, chosen and stored -- and then no amount in it can be printed, because
/// the only place the app could read "KWD is written with three places" was the enum. The customer app met the same wall and its resolver
/// now reads the server's own list first; this is the money half of the same thing for the seller app.
///
/// `GET api/v3/seller/seller-center/markets` now answers `currency_decimals` per market (`SellerMarketListing`, round 12), which is the
/// fact the app cannot guess: three for the dinars and the rial of Kuwait, Bahrain and Oman, two for everything else. With the currency and
/// its scale, a market needs no constant in this build.
///
/// **The compiled six stay FIRST**, which is the one ordering decision here: they are the floor for a device that has never been online,
/// and a stored answer never overrides what this build knows for the markets it was released with.
Future<SharedPreferences> _preferencesWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);

  return SharedPreferences.getInstance();
}

const String _egypt = '['
    '{"country":"EG","currency":"EGP","currency_decimals":2,"active":true,"is_default":false},'
    '{"country":"KW","currency":"KWD","currency_decimals":3,"active":true,"is_default":false}'
    ']';

void main() {
  group('the server\'s answer is read', () {
    test(
        'a market entry carries its currency and the decimals that currency is written with',
        () {
      final List<OfferedMarket> markets = OfferedMarket.listFromJson(<Object>[
        <String, Object?>{
          'country': 'kw',
          'currency': 'kwd',
          'currency_decimals': 3,
          'active': true,
          'is_default': false,
        },
      ]);

      expect(markets, hasLength(1));
      expect(markets.first.country, 'KW',
          reason: 'a code is a code whatever case it arrives in');
      expect(markets.first.currency, 'KWD');
      expect(markets.first.decimals, 3);
      expect(markets.first.active, isTrue);
      expect(markets.first.isDefault, isFalse);
    });

    test(
        'an answer from a server too old to send the scale is read as two places, not refused',
        () {
      final List<OfferedMarket> markets = OfferedMarket.listFromJson(<Object>[
        <String, Object?>{
          'country': 'AE',
          'currency': 'AED',
          'active': true,
          'is_default': false
        },
      ]);

      expect(markets.single.decimals, 2,
          reason:
              'two is what every currency outside the three dinar-and-rial markets uses');
    });

    test('a scale sent as a string is read, and a negative one is not', () {
      expect(
          OfferedMarket.fromJson(<String, Object?>{
            'country': 'BH',
            'currency': 'BHD',
            'currency_decimals': '3'
          })?.decimals,
          3);
      expect(
          OfferedMarket.fromJson(<String, Object?>{
            'country': 'BH',
            'currency': 'BHD',
            'currency_decimals': -1
          })?.decimals,
          2);
    });

    test(
        'an entry with no country or no currency is left out rather than guessed at',
        () {
      expect(
          OfferedMarket.fromJson(<String, Object?>{'currency': 'EGP'}), isNull);
      expect(
          OfferedMarket.fromJson(<String, Object?>{'country': 'EG'}), isNull);
      expect(
          OfferedMarket.listFromJson(<Object>[
            <String, Object?>{'country': 'EG'}
          ]),
          isEmpty);
      expect(OfferedMarket.listFromJson('not a list'), isEmpty);
    });
  });

  group('what the device keeps', () {
    test('the stored copy reads back as the answer it was', () async {
      final SharedPreferences preferences =
          await _preferencesWith(<String, Object>{});
      final List<OfferedMarket> answered = OfferedMarket.listFromStored(_egypt);

      expect(await StoredServerMarkets(preferences).remember(answered), isTrue);
      expect(StoredServerMarkets(preferences).read(), answered);
      expect(StoredServerMarkets(preferences).of('eg')?.currency, 'EGP');
      expect(StoredServerMarkets(preferences).of('QA'), isNull,
          reason: 'the server did not list it, so nothing is known about it');
    });

    test('an empty answer does not erase what the device already knew',
        () async {
      final SharedPreferences preferences =
          await _preferencesWith(<String, Object>{
        AppConstants.storefrontServerMarkets: _egypt,
      });

      expect(
          await StoredServerMarkets(preferences)
              .remember(const <OfferedMarket>[]),
          isFalse);
      expect(StoredServerMarkets(preferences).of('EG')?.currency, 'EGP',
          reason: 'a failed request must not leave a market unwritable');
    });

    test('a value no build wrote is an empty list and not an error', () async {
      final SharedPreferences preferences =
          await _preferencesWith(<String, Object>{
        AppConstants.storefrontServerMarkets: '{not json',
      });

      expect(StoredServerMarkets(preferences).read(), isEmpty);
      expect(StoredServerMarkets(preferences).of('EG'), isNull);
    });
  });

  group('the money of a market this build has no constant for', () {
    test(
        'is the currency and the scale the server gave, so an amount in it can be printed at all',
        () async {
      final SharedPreferences preferences =
          await _preferencesWith(<String, Object>{
        AppConstants.storefrontCountry: 'EG',
        AppConstants.storefrontServerMarkets: _egypt,
      });

      final MarketMoney? money = MarketMoney.fromPreferences(preferences);

      expect(money, isNotNull,
          reason:
              'before this, a market the build never heard of had no money at all');
      expect(money!.currencyCode, 'EGP');
      expect(
          money.amountWithCurrency(1234.5, markOnRight: true), '1,234.50 EGP');
    });

    test(
        'is nothing when the server has not listed it, which is every market before the first answer',
        () async {
      final SharedPreferences preferences =
          await _preferencesWith(<String, Object>{
        AppConstants.storefrontCountry: 'EG',
      });

      expect(MarketMoney.fromPreferences(preferences), isNull,
          reason:
              'the shared currency settings of the config write the money then, as they always have');
    });

    test(
        'a three-place currency keeps its third place through the server, as the enum does through the build',
        () async {
      final SharedPreferences preferences =
          await _preferencesWith(<String, Object>{
        AppConstants.storefrontCountry: 'EG',
        AppConstants.storefrontServerMarkets:
            '[{"country":"EG","currency":"XYD","currency_decimals":3,"active":true,"is_default":false}]',
      });

      // Three places, so the amount keeps a third digit: at two it would read 1.23 and the third would be gone.
      expect(MarketMoney.fromPreferences(preferences)!.amountText(1.2345),
          '1.235');
      expect(
          MarketMoney.fromPreferences(preferences)!
              .amountText(1.2345, truncate: true),
          '1.234');
    });
  });

  group('the markets this build was released with', () {
    test(
        'are written in the money the server names, and in their own while it names none',
        () async {
      final MarketMoney told =
          MarketMoney.fromPreferences(await _preferencesWith(<String, Object>{
        AppConstants.storefrontCountry: 'KW',
        AppConstants.storefrontServerMarkets:
            '[{"country":"KW","currency":"USD","currency_decimals":2,"active":true,"is_default":false}]',
      }))!;
      expect(told.currencyCode, 'USD');
      expect(told.decimals, 2);

      final MarketMoney untold =
          MarketMoney.fromPreferences(await _preferencesWith(<String, Object>{
        AppConstants.storefrontCountry: 'KW',
      }))!;
      expect(untold.currencyCode, MarketScope.kuwait.currencyCode);
      expect(untold.decimals, MarketScope.kuwait.decimals,
          reason: 'three places for the dinar, from the build');
    });

    test('no market stored is still no market money', () async {
      final SharedPreferences preferences =
          await _preferencesWith(<String, Object>{
        AppConstants.storefrontServerMarkets: _egypt,
      });

      expect(MarketMoney.fromPreferences(preferences), isNull);
    });
  });
}
