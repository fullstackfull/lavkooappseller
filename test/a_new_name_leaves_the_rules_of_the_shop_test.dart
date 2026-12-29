import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/repositories/shop_repository.dart';

import 'market_selector/support/market_support.dart';
import 'market_selector/support/recording_adapter.dart';

class _NoAuthService extends Fake implements AuthServiceInterface {}

class _SignedIn extends AuthController {
  _SignedIn() : super(authServiceInterface: _NoAuthService());

  @override
  String getUserToken() => 'dummy-session-token-for-the-tests';
}

typedef _Rules = ({
  String? least,
  String? freeFrom,
  String? isFree,
  String? lowStock
});

const _Rules _untouched =
    (least: null, freeFrom: null, isFree: null, lowStock: null);

/// What the form of the shop sent, as the server reads it.
Future<String> _sentFor(WidgetTester tester,
    {_Rules rules = _untouched, String? taxNumber}) async {
  await tester.pumpWidget(ChangeNotifierProvider<AuthController>(
    create: (_) => _SignedIn(),
    child:
        MaterialApp(navigatorKey: navigatorKey, home: const SizedBox.shrink()),
  ));
  final SharedPreferences preferences = await preferencesWith();
  final List<String> bodies = <String>[];

  await tester.runAsync(
    () => http.runWithClient(
      () => ShopRepository(
              dioClient: clientOn(preferences, RecordingAdapter()),
              sharedPreferences: preferences)
          .updateShop(
        ShopModel(
          name: 'A new name',
          address: 'Street',
          contact: '500000000',
          taxIdentificationNumber: '300045678900003',
          tinExpireDate: '2027-01-14',
        ),
        null,
        null,
        null,
        null,
        minimumOrderAmount: rules.least,
        freeDeliveryStatus: rules.isFree,
        freeDeliveryOverAmount: rules.freeFrom,
        taxIdentificationNumber: taxNumber,
        stockLimit: rules.lowStock,
      ),
      () => MockClient((http.Request request) async {
        bodies.add(request.body);

        return http.Response('{}', 200);
      }),
    ),
  );

  return bodies.single;
}

/// The value the body gives a field, or null when it does not name it.
String? _valueOf(String field, String body) =>
    RegExp('name="$field"\\r\\n\\r\\n([^\\r]*)').firstMatch(body)?.group(1);

/// The server writes what the form names. A shop that changed its name once found its smallest order, its free delivery, its low
/// stock warning and its tax number set to nothing, because the form named them all with a zero.
void main() {
  testWidgets('a new name leaves the rules and the tax number of the shop',
      (WidgetTester tester) async {
    final String body = await _sentFor(tester);

    expect(_valueOf('name', body), 'A new name');
    for (final String rule in <String>[
      'minimum_order_amount',
      'free_delivery_status',
      'free_delivery_over_amount',
      'stock_limit'
    ]) {
      expect(_valueOf(rule, body), isNull,
          reason: '$rule is not being changed');
    }
    expect(_valueOf('tax_identification_number', body), '300045678900003');
    expect(_valueOf('tin_expire_date', body), '2027-01-14');
  });

  testWidgets('a rule that is changed is named with its new value',
      (WidgetTester tester) async {
    final String body = await _sentFor(tester,
        rules: (least: '75', freeFrom: '300', isFree: 'true', lowStock: '6'),
        taxNumber: '1');

    expect(_valueOf('minimum_order_amount', body), '75');
    expect(_valueOf('free_delivery_over_amount', body), '300');
    expect(_valueOf('free_delivery_status', body), 'true');
    expect(_valueOf('stock_limit', body), '6');
    expect(_valueOf('tax_identification_number', body), '1');
  });
}
