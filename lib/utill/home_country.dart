import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// The country this shop is a shop of. The server writes the same one in `config/home.php`.
///
/// It is what the app goes by where nothing else names a country: before the shop has answered for the first time, and always in a shop
/// that sells in its own country alone.
class HomeCountry {
  const HomeCountry({
    required this.code,
    required this.currency,
    required this.dialCode,
  });

  static const HomeCountry ofThisShop =
      HomeCountry(code: 'SA', currency: 'SAR', dialCode: '+966');

  /// Two letters, in capitals.
  final String code;

  /// The currency it trades in, by the three letters it is known by everywhere.
  final String currency;

  /// What its telephone numbers begin with, plus sign included.
  final String dialCode;

  /// Its capital, where a map opens that was given no place.
  LatLng get capital => switch (code) {
        'IQ' => const LatLng(33.3152, 44.3661),
        'SY' => const LatLng(33.5138, 36.2765),
        'KW' => const LatLng(29.3759, 47.9774),
        'IT' => const LatLng(41.9028, 12.4964),
        'FR' => const LatLng(48.8566, 2.3522),
        'AE' => const LatLng(24.4539, 54.3773),
        'QA' => const LatLng(25.2854, 51.5310),
        'BH' => const LatLng(26.2285, 50.5860),
        'OM' => const LatLng(23.5880, 58.3829),
        _ => const LatLng(24.7136, 46.6753),
      };

  static HomeCountry _current = ofThisShop;

  static HomeCountry get current => _current;

  /// The tests are written for a shop of Saudi Arabia, whichever shop they run in: `test/flutter_test_config.dart`.
  @visibleForTesting
  static set current(HomeCountry country) => _current = country;
}
