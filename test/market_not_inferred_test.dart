import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// K-02 criterion 5: the market a seller works in is the one they chose or, when
/// they chose none, the market the platform serves by default. Nothing derives it
/// from the seller's IP address, from the language or region of their phone, or
/// from where the phone is.
///
/// The seller app had no test for this at all, and the tracker said so: the claim
/// rested on a `git grep` somebody ran once, which a later commit can undo without
/// anything going red. The scan below is that grep as a test. The behaviour beside
/// it is the other half of the criterion -- a manual choice always wins -- read on
/// three phones set to three different places.
///
/// A read of `Platform.localeName` is not changed by the test value of the locale,
/// so only the scan sees one. The scan looks for the spellings of such a read in
/// the code, comments removed, so a sentence about the locale is not a hit.
void main() {
  final Map<String, String> sources = <String, String>{
    for (final FileSystemEntity entity
        in Directory('lib').listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart'))
        entity.path: entity.readAsStringSync(),
  };

  /// The code of a source without its comments: a whole line that is one, the end
  /// of a line that has one, and the blocks. A `//` after a colon is the one of an
  /// address inside a string, and stays.
  String codeOf(String source) => source
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .split('\n')
      .map((String line) => line.replaceFirst(RegExp(r'(?<!:)//.*'), ''))
      .join('\n');

  Set<String> importersOf(String package) {
    final RegExp importOfPackage =
        RegExp('''(?:import|export)\\s+['"]package:$package/''');

    return <String>{
      for (final MapEntry<String, String> source in sources.entries)
        if (importOfPackage.hasMatch(source.value)) source.key,
    };
  }

  Set<String> filesWithCode(String text) => <String>{
        for (final MapEntry<String, String> source in sources.entries)
          if (codeOf(source.value).contains(text)) source.key,
      };

  /// The first thing [pattern] finds in the code of each file of [paths], so a
  /// failure says which file and what was found in it.
  Map<String, String> foundIn(
    Iterable<String> paths, {
    required RegExp pattern,
  }) {
    final Map<String, String> found = <String, String>{};
    for (final String path in paths) {
      final RegExpMatch? match = pattern.firstMatch(codeOf(sources[path]!));
      if (match != null) {
        found[path] = match.group(0)!;
      }
    }

    return found;
  }

  final RegExp marketClass = RegExp(r'SellerMarketChoice|MarketScope'
      r'|StorefrontConfig|MarketScopedState|SellerMarketGrant'
      r'|PlatformDefaultMarket|StorefrontInterceptor|storefront_interceptor');

  /// Everything that decides the market or reads it: the whole of the storefront
  /// feature, and every other file that names one of its classes.
  final List<String> marketCode = <String>[
    for (final MapEntry<String, String> source in sources.entries)
      if (source.key.startsWith('lib/features/storefront/') ||
          marketClass.hasMatch(codeOf(source.value)))
        source.key,
  ];

  final List<String> marketFeature = <String>[
    for (final String path in sources.keys)
      if (path.startsWith('lib/features/storefront/')) path,
  ];

  group('the sources', () {
    test('give the code that decides the market, and the code that reads it',
        () {
      expect(
        marketCode,
        containsAll(<String>[
          'lib/features/storefront/seller_market_choice.dart',
          'lib/features/storefront/storefront_config.dart',
          'lib/features/storefront/domain/models/market_scope.dart',
          'lib/data/datasource/remote/dio/storefront_interceptor.dart',
          'lib/data/datasource/remote/dio/dio_client.dart',
        ]),
      );
      expect(marketFeature.length, greaterThan(10));
    });

    test('keep the chosen market in one place, which one class writes', () {
      expect(filesWithCode('AppConstants.storefrontCountry'), <String>{
        'lib/features/auth/domain/repositories/auth_repository.dart',
        'lib/features/storefront/market_money.dart',
        'lib/features/storefront/seller_market_choice.dart',
      });
      expect(filesWithCode('StorefrontConfig.resolveHeaderValue'), <String>{
        'lib/features/storefront/seller_market_choice.dart',
      });
    });
  });

  group('where the phone is', () {
    test(
        'is asked for by nothing, and a map is drawn only where an order is delivered',
        () {
      expect(importersOf('google_maps_flutter'), isEmpty);
      expect(importersOf('flutter_map'), <String>{
        'lib/features/order/screens/edit_address_screen.dart',
        'lib/features/order/screens/select_location_screen.dart',
        'lib/features/order/widgets/address_label_widget.dart',
        'lib/features/order/widgets/place_map_widget.dart',
        'lib/features/order_details/widgets/show_on_map_dialog_widget.dart',
      });
      expect(importersOf('geolocator'), isEmpty);
      expect(importersOf('geocoding'), isEmpty);
    });

    test('is asked for by no file that decides or reads the market', () {
      expect(
        marketCode,
        isNot(contains('lib/features/order/screens/edit_address_screen.dart')),
      );
      expect(
        marketCode,
        isNot(
            contains('lib/features/order/screens/select_location_screen.dart')),
      );
    });

    test(
        'is not read by any file that decides or reads the market, nor the '
        'locale of the phone, nor an address on the network', () {
      final RegExp derivesFromThePhone = RegExp(
          r'Platform\.localeName|\blocaleName\b|\bsystemLocales?\b'
          r'|didChangeLocales'
          r'|(?:PlatformDispatcher\.instance|platformDispatcher|\bwindow)'
          r'\s*\.\s*locales?\b'
          r'|Intl\.(?:systemLocale|getCurrentLocale|defaultLocale)'
          r'|findSystemLocale'
          r'|package:geolocator/|package:geocoding/|package:google_maps_flutter/'
          r'|Geolocator|placemarkFromCoordinates|\bLatLng\b'
          r'|ipify|ip-api|ipapi|ipinfo|ipwho|ipgeolocation|geoip|geo-ip'
          r'|ifconfig|checkip|whatismyip|ipstack|ipdata|freegeoip'
          r'|NetworkInterface|InternetAddress');

      expect(foundIn(marketCode, pattern: derivesFromThePhone), isEmpty);
    });

    test(
        'is not read by the storefront feature itself in any way: no locale, '
        'no position, no address on the network', () {
      final RegExp anyUse = RegExp(
          r'Localizations\.localeOf|PlatformDispatcher|platformDispatcher'
          r'|\bwindow\b'
          r'|geolocator|geocoding|Geolocator|placemarkFromCoordinates'
          r'|LocationController|LocationPermission'
          r'|\blatitude\b|\blongitude\b|\bLatLng\b|google_maps_flutter'
          r'|https?://|dart:io|package:http/|HttpClient');

      expect(foundIn(marketFeature, pattern: anyUse), isEmpty);
    });

    test('is not what the dial code of a form is: no market code reads one',
        () {
      final Set<String> picker = importersOf('country_code_picker');

      expect(picker, isNotEmpty);
      expect(picker.intersection(marketCode.toSet()), isEmpty);
    });
  });

  group('the market the app works in', () {
    const List<Locale> phones = <Locale>[
      Locale('ar', 'AE'),
      Locale('en', 'KW'),
      Locale('fr', 'FR'),
    ];

    Future<SharedPreferences> preferencesWith(
        Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);

      return SharedPreferences.getInstance();
    }

    for (final Locale phone in phones) {
      group('on a phone set to ${phone.toLanguageTag()}', () {
        void setPhone(WidgetTester tester) {
          tester.platformDispatcher.localeTestValue = phone;
          tester.platformDispatcher.localesTestValue = <Locale>[phone];
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          expect(WidgetsBinding.instance.platformDispatcher.locale, phone);
        }

        testWidgets('is Saudi Arabia while the seller has chosen none',
            (WidgetTester tester) async {
          setPhone(tester);
          final SharedPreferences preferences =
              await preferencesWith(<String, Object>{});

          expect(
            SellerMarketChoice(preferences, enabled: true).current(),
            MarketScope.saudiArabia,
          );
        });

        testWidgets('is the one the seller chose, whatever the phone is set to',
            (WidgetTester tester) async {
          setPhone(tester);
          final SharedPreferences preferences = await preferencesWith(
            <String, Object>{AppConstants.storefrontCountry: 'QA'},
          );
          final SellerMarketChoice choice =
              SellerMarketChoice(preferences, enabled: true);

          expect(choice.current(), MarketScope.qatar);
          expect(choice.storefrontCode(), 'QA');
        });

        testWidgets('is the default the platform serves when nothing is chosen',
            (WidgetTester tester) async {
          setPhone(tester);
          final SharedPreferences preferences = await preferencesWith(
            <String, Object>{AppConstants.storefrontDefaultCountry: 'OM'},
          );

          expect(
            SellerMarketChoice(preferences, enabled: true).current(),
            MarketScope.oman,
          );
        });

        testWidgets('is the chosen one even when the platform default differs',
            (WidgetTester tester) async {
          setPhone(tester);
          final SharedPreferences preferences = await preferencesWith(
            <String, Object>{
              AppConstants.storefrontCountry: 'BH',
              AppConstants.storefrontDefaultCountry: 'OM',
            },
          );

          expect(
            SellerMarketChoice(preferences, enabled: true).current(),
            MarketScope.bahrain,
          );
        });

        testWidgets(
            'is All Markets while storefronts are off, and no request '
            'names one', (WidgetTester tester) async {
          setPhone(tester);
          final SharedPreferences preferences = await preferencesWith(
            <String, Object>{AppConstants.storefrontCountry: 'KW'},
          );
          final SellerMarketChoice choice =
              SellerMarketChoice(preferences, enabled: false);

          expect(choice.current(), MarketScope.allMarkets);
          expect(choice.requestHeaders(), isEmpty);
        });
      });
    }
  });
}
