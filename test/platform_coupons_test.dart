import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/coupon_list_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_card_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

class _UnusedProfileService extends Fake implements ProfileServiceInterface {}

class _CouponAnswers extends Fake implements CouponServiceInterface {
  final Map<String, dynamic> answer;
  _CouponAnswers(this.answer);

  @override
  Future<dynamic> getCouponList(int offset) async => ApiResponse.withSuccess(
        Response(
            requestOptions: RequestOptions(), statusCode: 200, data: answer),
      );
}

Map<String, dynamic> _coupon(String code,
        {String addedBy = 'seller',
        String bearer = 'seller',
        bool? mayChange}) =>
    {
      'id': code.hashCode,
      'added_by': addedBy,
      'coupon_type': 'free_delivery',
      'coupon_bearer': bearer,
      'seller_id': 0,
      'customer_id': 0,
      'title': 'Coupon $code',
      'code': code,
      'start_date': '2026-12-01T00:00:00.000000Z',
      'expire_date': '2027-12-01T00:00:00.000000Z',
      'min_purchase': 10,
      'max_discount': 0,
      'discount': 0,
      'discount_type': 'amount',
      'status': 1,
      'limit': 1,
      if (mayChange != null) 'may_change': mayChange,
    };

Map<String, dynamic> _answer(List<Map<String, dynamic>> coupons,
        [List<Map<String, dynamic>>? ofThePlatform]) =>
    {
      'total_size': coupons.length,
      'limit': '10',
      'offset': '1',
      'coupons': coupons,
      if (ofThePlatform != null) 'platform_coupons': ofThePlatform,
    };

/// A shop's coupons are its own to change, and the platform's stand below them to be read (i:261). A server that keeps one list is shown as
/// it always was.
void main() {
  late ThemeController theme;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    theme = ThemeController(
        sharedPreferences: await SharedPreferences.getInstance());
  });

  Future<void> open(WidgetTester tester, Map<String, dynamic> answer) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider(
              create: (_) => CouponController(
                  couponServiceInterface: _CouponAnswers(answer))),
          ChangeNotifierProvider(
              create: (_) => ProfileController(
                  profileServiceInterface: _UnusedProfileService())),
        ],
        child: const MaterialApp(home: CouponListScreen()),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Finder menuOf(String code) => find.descendant(
        of: find
            .ancestor(
                of: find.text('Coupon $code'), matching: find.byType(CouponCardWidget))
            .first,
        matching: find.byType(LavkooMoreWidget),
      );

  testWidgets('the platform\'s coupons stand apart with who pays and no menu',
      (tester) async {
    await open(
      tester,
      _answer(
        [_coupon('MINE', mayChange: true)],
        [
          _coupon('SHOPPAYS', addedBy: 'admin', mayChange: false),
          _coupon('PLATFORMPAYS',
              addedBy: 'admin', bearer: 'inhouse', mayChange: false),
        ],
      ),
    );

    expect(menuOf('MINE'), findsOneWidget);
    expect(menuOf('SHOPPAYS'), findsNothing);
    expect(menuOf('PLATFORMPAYS'), findsNothing);
    expect(find.byType(LavkooMoreWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a shop that made no coupon still reads the platform\'s',
      (tester) async {
    await open(tester,
        _answer([], [_coupon('SHOPPAYS', addedBy: 'admin', mayChange: false)]));

    expect(find.text('Coupon SHOPPAYS'), findsOneWidget);
  });

  testWidgets(
      'one list from the server is one list on the screen, each with its menu',
      (tester) async {
    await open(tester,
        _answer([_coupon('MINE'), _coupon('SHOPPAYS', addedBy: 'admin')]));

    expect(find.byType(LavkooMoreWidget), findsNWidgets(2));
  });

  test(
      'the server\'s word on a coupon is taken, and without one the coupon is read as before',
      () {
    bool mayChange(Map<String, dynamic> row, {int shop = 7}) =>
        Coupons.fromJson(row).mayBeChangedBy(shop);

    expect(mayChange(_coupon('A', mayChange: false)), isFalse);
    expect(
        mayChange(
            _coupon('A', addedBy: 'admin', bearer: 'inhouse', mayChange: true)),
        isTrue);
    expect(mayChange(_coupon('A')), isTrue);
    expect(mayChange(_coupon('A', addedBy: 'admin')), isFalse,
        reason: 'it is every shop\'s');
    expect(mayChange(_coupon('A', addedBy: 'admin'), shop: 0), isTrue);
    expect(
        mayChange(_coupon('A', addedBy: 'admin', bearer: 'inhouse'), shop: 0),
        isFalse);
  });
}
