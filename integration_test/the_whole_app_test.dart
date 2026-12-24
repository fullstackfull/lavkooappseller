import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../test/served_world/served_world.dart';
import '../test/served_world/the_sellers_walk.dart';

/// The walk of `test/served_world` on a phone, with the phone's own storage, web view and page sizes. The server is on the computer the phone
/// is attached to, reached through `adb reverse`; `scripts/ci/the-apps-against-this-server.sh` of the server's repository starts both.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('the whole app sells in the market the seller chose',
      (WidgetTester tester) async {
    expect(ServedWorld.isOfThisMachine(Uri.parse(AppConstants.baseUrl)), isTrue,
        reason:
            'a walk buys and sells, so it is refused at any shop but the one of the tests');
    HttpOverrides.global = OnlyThisMachine();
    // The project the phone was given: nobody's. Without this the app would open its own, by the options written in it.
    await Firebase.initializeApp();

    await walkFromTheSignInToTheOtherMarket(tester);
  }, timeout: const Timeout(Duration(minutes: 15)));
}
