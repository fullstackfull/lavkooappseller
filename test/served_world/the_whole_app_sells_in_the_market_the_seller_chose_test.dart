import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import 'a_phone_of_the_tests.dart';
import 'served_world.dart';
import 'the_sellers_walk.dart';

/// The whole app on this computer. It runs alone, with the build set for the served world:
///
/// `SERVED_WORLD_ADDRESS=http://127.0.0.1:8811 flutter test --dart-define=SHOP_ADDRESS=http://127.0.0.1:8811
/// --dart-define=GCC_STOREFRONTS_ENABLED=true test/served_world/the_whole_app_sells_in_the_market_the_seller_chose_test.dart`
void main() {
  final String? skipped = ServedWorld.skipped ??
      (AppConstants.baseUrl == ServedWorld.address
          ? null
          : 'The app is built for ${AppConstants.baseUrl}. Build it with --dart-define=SHOP_ADDRESS=<the served world>.');
  if (skipped != null) {
    // ignore: avoid_print
    print('Skipped: $skipped');
    test('the whole app sells', () {}, skip: skipped);
    return;
  }

  final LiveTestWidgetsFlutterBinding binding = LiveTestWidgetsFlutterBinding()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('the whole app sells in the market the seller chose',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    HttpOverrides.global = OnlyThisMachine();
    await beAPhone(binding);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    await Firebase.initializeApp();

    await walkFromTheSignInToTheOtherMarket(tester);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
