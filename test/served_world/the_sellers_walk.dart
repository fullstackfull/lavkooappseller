import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_product_card_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/cookies_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_selector_tile.dart';
import 'package:syriacosmeticsmanger/main.dart' as app;

import 'a_seller.dart';

/// A seller signs in to Saudi Arabia, puts a product on the till, moves to the Emirates and finds a till and a list that are the Emirates'. Then
/// the app is closed and opened again. The app is the whole app, from its own `main()`, and the server is the platform; only the shop and its two
/// products are the test's (`tests/Feature/Storefront/TheSellerAppsWorldIsServedTest.php` of the server's repository).
///
/// A computer walks it in `the_whole_app_sells_in_the_market_the_seller_chose_test.dart` and a phone in `integration_test/`.
Future<void> walkFromTheSignInToTheOtherMarket(WidgetTester tester) async {
  final ASeller seller = ASeller(tester);

  await _open(seller, on: LoginScreen);
  await seller.wait(1000);
  await seller.write(find.byType(TextField).at(0), 'seller-one@example.test');
  await seller.write(find.byType(TextField).at(1), 'password-of-the-test');
  await seller.tap(find.text(seller.words('login')));
  await seller.see(find.byType(DashboardScreen));
  await seller.see(_named(_riyadhProduct));
  // A product runs low, and the notice of it stands on the first page until it is closed.
  await seller.tap(find.descendant(
      of: find.byType(CookiesWidget), matching: find.byType(InkWell)));
  await seller.wait(1000);
  _isReadFromTheRight(tester);

  await seller.tap(find.text(seller.words('pos')));
  await seller.see(_onTheTill(_riyadhProduct));
  expect(_onTheTill(_dubaiProduct), findsNothing);
  await seller.tap(find.descendant(
      of: find.byType(POSProductWidget),
      matching: find.byIcon(Icons.add_circle)));
  expect(_productsInTheCart(), 1);

  await seller.tap(find.text(seller.words('more')));
  await seller.tap(find.byType(MarketSelectorTile));
  await seller.tap(find.text(seller.words('market_united_arab_emirates')));
  await seller.see(find.descendant(
      of: find.byType(MarketSelectorTile),
      matching: find.text(seller.words('market_united_arab_emirates'))));

  await seller.tap(find.text(seller.words('pos')));
  await seller.see(_onTheTill(_dubaiProduct));
  expect(_onTheTill(_riyadhProduct), findsNothing);
  expect(_productsInTheCart(), 0,
      reason: 'a product of Riyadh is not sold at a till in Dubai');

  await seller.tap(find.text(seller.words('products')));
  await seller.see(_named(_dubaiProduct));
  await seller.see(_priced('30.00 AED'));
  expect(_named(_riyadhProduct), findsNothing);

  await seller.tap(find.text(seller.words('home')));
  await seller
      .see(find.text(seller.words('market_united_arab_emirates_short')));
  await seller.wait(8000); // the home page's last figures arrive
  expect(_named(_riyadhProduct), findsNothing,
      reason: 'what runs low in Riyadh is not said in Dubai');

  await tester.pumpWidget(const SizedBox.shrink());
  // What a closed app loses, and what only the device keeps: everything but the storage.
  await GetIt.instance.reset();
  await _open(seller, on: DashboardScreen);
  await seller
      .see(find.text(seller.words('market_united_arab_emirates_short')));
  await seller.tap(find.text(seller.words('products')));
  await seller.see(_named(_dubaiProduct));
  expect(_named(_riyadhProduct), findsNothing);
}

const String _riyadhProduct = 'Product 811';
const String _dubaiProduct = 'Product 812';

/// A name as the app writes it: the number at its end keeps to the word before it.
Finder _named(String product) => find.text(lavkooProductName(product));

Finder _priced(String amount) => find.byWidgetPredicate(
    (Widget part) => part is LavkooFigureText && part.text == amount);

int _productsInTheCart() =>
    Provider.of<CartController>(Get.context!, listen: false)
        .currentCartModel!
        .cart!
        .length;

Finder _onTheTill(String product) => find.descendant(
    of: find.byType(POSProductWidget), matching: _named(product));

void _isReadFromTheRight(WidgetTester tester) => expect(
    Directionality.of(tester.element(find.byType(Scaffold).last)),
    TextDirection.rtl);

/// Starts the app and waits for its first page. `main()` answers before it has started, and takes every error for the crash reports of a phone:
/// from the first page on they are the test's again, so that one fails the walk.
Future<void> _open(ASeller seller, {required Type on}) async {
  final void Function(FlutterErrorDetails)? ofTheTest = FlutterError.onError;
  final ErrorCallback? unseen = PlatformDispatcher.instance.onError;
  try {
    await app.main();
    await seller.see(find.byType(on));
  } finally {
    FlutterError.onError = ofTheTest;
    PlatformDispatcher.instance.onError = unseen;
  }
}
