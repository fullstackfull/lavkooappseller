import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/collected_cash_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_detail_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_earning_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/repositories/delivery_man_repository.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/services/delivery_service.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/services/delivery_service_interface.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/delivery_man_collect_cash_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_order_history_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'support/money_store.dart';

/// Keeps what it was asked to collect and refuses, so that the dialog stays open.
class _RecordingDeliveryService implements DeliveryServiceInterface {
  final List<(String, String?)> collected = <(String, String?)>[];

  @override
  Future<dynamic> collectCashFromDeliveryMan(int? deliveryManId, String amount,
      {String? currencyCode}) async {
    collected.add((amount, currencyCode));
    return ResponseModel(false, 'refused');
  }

  Map<String, dynamic> details = <String, dynamic>{};

  @override
  Future<dynamic> deliveryManDetails(int? id) async =>
      ApiResponse.withSuccess(Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/details'),
          statusCode: 200,
          data: details));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Keeps the body of each request and answers that it went well.
class _RecordingDio implements DioClient {
  final List<Object?> bodies = <Object?>[];

  @override
  Future<Response> post(String uri,
      {data,
      queryParameters,
      options,
      cancelToken,
      onSendProgress,
      onReceiveProgress}) async {
    bodies.add(data);
    return Response<dynamic>(
        requestOptions: RequestOptions(path: uri), statusCode: 200);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoProfile implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Map<String, dynamic> _balance(String code,
        {required bool own, required num cash, int decimals = 2}) =>
    <String, dynamic>{
      'currency_code': code,
      'currency_symbol': code,
      'decimals': decimals,
      'is_platform_money': own,
      'current_balance': 1.25,
      'cash_in_hand': cash,
      'pending_withdraw': 0,
      'total_withdraw': 0,
      'withdrawable_balance': 1.25,
      'total_earn': 1.25,
    };

final Map<String, dynamic> _riyals = _balance('SAR', own: true, cash: 40);
final Map<String, dynamic> _dinars =
    _balance('KWD', own: false, cash: 10.5, decimals: 3);

DeliveryManDetailsModel _details(List<Map<String, dynamic>>? balances) =>
    DeliveryManDetailsModel.fromJson(<String, dynamic>{
      'delivery_man': null,
      'withdrawbale_balance': 1.25,
      if (balances != null) 'balances_by_currency': balances,
    });

/// Shows [child] in a store of one currency, the riyal, or in one that converts and counts in dollars.
Future<_RecordingDeliveryService> _show(WidgetTester tester, Widget child,
    {bool converts = false, MarketScope? market}) async {
  MarketMoney.lookUpWith(
      market == null ? null : () => MarketMoney.forScope(market));
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final Map<String, dynamic> config = moneyStoreConfig(
    currencyModel: converts ? 'multi_currency' : 'single_currency',
    symbolPosition: 'right',
    decimals: 2,
    currencies: <Map<String, dynamic>>[
      moneyStoreCurrency(1, 'SR', 'SAR', 3.75),
      moneyStoreCurrency(2, r'$', 'USD', 1)
    ],
  );
  final SplashController splash =
      await loadedSplashController(config: config, shownCurrencyCode: 'SAR');
  final _RecordingDeliveryService service = _RecordingDeliveryService();

  await tester.pumpWidget(
    MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<SplashController>.value(value: splash),
        ChangeNotifierProvider<ThemeController>.value(
            value: ThemeController(sharedPreferences: preferences)),
        ChangeNotifierProvider<ProfileController>.value(
            value: ProfileController(profileServiceInterface: _NoProfile())),
        ChangeNotifierProvider<DeliveryManController>.value(
            value: DeliveryManController(deliveryServiceInterface: service)),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pump();

  return service;
}

Widget _dialog(List<Map<String, dynamic>>? balances) =>
    CollectedCashFromDeliveryManDialog(
        totalCashInHand: 40,
        deliveryManId: 4,
        balances: _details(balances).balances);

Future<void> _collect(WidgetTester tester, String amount) async {
  await tester.enterText(find.byType(TextFormField), amount);
  await tester.pump();
  await tester.tap(find.byType(CustomButtonWidget));
  await tester.pumpAndSettle();
}

/// i:140: what a delivery man holds is in the currencies of the orders he delivered, and no figure is riyals and dinars together.
void main() {
  // The app does this when it starts; the day of an order is written by its name.
  setUpAll(initializeDateFormatting);

  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => MarketMoney.lookUpWith(null));

  group('the answer', () {
    test('with a second currency gives each balance its own figures', () {
      final DeliveryManDetailsModel details =
          _details(<Map<String, dynamic>>[_riyals, _dinars]);

      expect(
          details.balances.map((balance) =>
              (balance.currencyCode, balance.cashInHand, balance.decimals)),
          <(String, double, int)>[('SAR', 40, 2), ('KWD', 10.5, 3)]);
    });

    test(
        'of an older server, and of one that lists the money of the platform alone, is read as it always was',
        () {
      expect(_details(null).balances, isEmpty);
      expect(_details(<Map<String, dynamic>>[_riyals]).balances, isEmpty);
      expect(_details(<Map<String, dynamic>>[_dinars]).balances, hasLength(1),
          reason: 'the figures beside the list say nothing of dinars');
    });

    test('names the currency of each row that has one', () {
      Earning earning(Object? rate) => Earning.fromJson(<String, dynamic>{
            'id': 1,
            'delivery_man_id': 4,
            'currency_code': 'KWD',
            'currency_rate': rate
          });

      expect(earning(1).currencyCode, 'KWD');
      expect(earning('1.0000').currencyCode, 'KWD');
      expect(earning(12.2).currencyCode, isNull,
          reason: 'the amounts of that order are not in dinars');
      expect(earning(null).currencyCode, isNull);
      expect(
          CollectedCash.fromJson(<String, dynamic>{
            'id': 1,
            'credit': 10.5,
            'currency_code': 'KWD'
          }).currencyCode,
          'KWD');
      expect(
          Withdraws.fromJson(<String, dynamic>{
            'id': 1,
            'amount': 1.25,
            'currency_code': 'KWD'
          }).currencyCode,
          'KWD');
    });
  });

  group('collecting cash', () {
    test(
        'names the currency to the server where there is one to name, and sends the request of today where there is none',
        () async {
      final _RecordingDio dio = _RecordingDio();
      final DeliveryService service = DeliveryService(
          deliveryManRepoInterface: DeliveryManRepository(dioClient: dio));

      await service.collectCashFromDeliveryMan(4, '10.500',
          currencyCode: 'KWD');
      await service.collectCashFromDeliveryMan(4, '40');

      expect(dio.bodies, <Map<String, Object?>>[
        <String, Object?>{
          'deliveryman_id': 4,
          'amount': '10.500',
          'currency_code': 'KWD'
        },
        <String, Object?>{'deliveryman_id': 4, 'amount': '40'},
      ]);
    });

    testWidgets(
        'of a delivery man with one currency shows and sends what it always did',
        (WidgetTester tester) async {
      final _RecordingDeliveryService service =
          await _show(tester, _dialog(<Map<String, dynamic>>[_riyals]));

      expect(find.byType(LavkooSegmentsWidget<RiderBalance>), findsNothing);
      expect(find.text('SR'), findsOneWidget);
      expect(find.textContaining('40.00SR'), findsOneWidget);
      await _collect(tester, '12.5');
      expect(service.collected, <(String, String?)>[('12.5', null)]);
    });

    testWidgets(
        'of one with two lets the seller choose the money, and names it',
        (WidgetTester tester) async {
      final _RecordingDeliveryService service = await _show(
          tester, _dialog(<Map<String, dynamic>>[_riyals, _dinars]));

      expect(find.byType(LavkooSegmentsWidget<RiderBalance>), findsOneWidget);
      expect(find.text('40.00 SAR'), findsOneWidget);
      await tester.tap(find.text('KWD'));
      await tester.pump();
      expect(find.text('10.500 KWD'), findsOneWidget);
      expect(find.text('40.00 SAR'), findsNothing);

      await _collect(tester, '10.5004');
      expect(service.collected, <(String, String?)>[('10.500', 'KWD')],
          reason: 'a dinar has three decimals');
    });

    testWidgets(
        'takes no more dinars than are held, though the riyals would cover it',
        (WidgetTester tester) async {
      final _RecordingDeliveryService service = await _show(
          tester, _dialog(<Map<String, dynamic>>[_riyals, _dinars]));
      await tester.tap(find.text('KWD'));
      await tester.pump();

      await _collect(tester, '20');

      expect(service.collected, isEmpty);
    });

    testWidgets('of one who holds dinars alone names them without a choice',
        (WidgetTester tester) async {
      final _RecordingDeliveryService service =
          await _show(tester, _dialog(<Map<String, dynamic>>[_dinars]));

      expect(find.byType(LavkooSegmentsWidget<RiderBalance>), findsNothing);
      await _collect(tester, '1.250');
      expect(service.collected, <(String, String?)>[('1.250', 'KWD')]);
    });
  });

  group('the cash in hand', () {
    Future<void> show(
        WidgetTester tester, List<Map<String, dynamic>> balances) async {
      final _RecordingDeliveryService service = _RecordingDeliveryService()
        ..details = <String, dynamic>{
          'delivery_man': <String, dynamic>{
            'id': 4,
            'wallet': <String, dynamic>{
              'id': 1,
              'delivery_man_id': 4,
              'cash_in_hand': 40
            }
          },
          'balances_by_currency': balances,
        };
      final DeliveryManController controller =
          DeliveryManController(deliveryServiceInterface: service);
      await controller.getDeliveryManDetails(4);
      await _show(tester,
          DeliveryManWithdrawBalanceWidget(deliveryManProvider: controller));
    }

    testWidgets(
        'of two currencies is a line for each on the card, which keeps its size',
        (WidgetTester tester) async {
      await show(tester, <Map<String, dynamic>>[_riyals, _dinars]);

      final Offset riyals = tester.getTopLeft(find.text('40.00 SAR'));
      final Offset dinars = tester.getTopLeft(find.text('10.500 KWD'));
      expect(riyals.dy, lessThan(dinars.dy));
      expect(tester.takeException(), isNull);
    });

    testWidgets('of one is the figure it always was',
        (WidgetTester tester) async {
      await show(tester, <Map<String, dynamic>>[_riyals]);

      expect(find.text('40.00SR'), findsOneWidget);
    });
  });

  group('what is written', () {
    Future<String> written(
        WidgetTester tester, String Function(BuildContext context) money,
        {bool converts = false, MarketScope? market}) async {
      late String text;
      await _show(tester, Builder(builder: (BuildContext context) {
        text = money(context);
        return const SizedBox();
      }), converts: converts, market: market);

      return text;
    }

    final balances =
        _details(<Map<String, dynamic>>[_riyals, _dinars]).balances;

    testWidgets('is a line for each currency and never a sum',
        (WidgetTester tester) async {
      expect(
          await written(
              tester,
              (context) => RiderMoney.ofEach(
                  context, balances, (balance) => balance.cashInHand)),
          '40.00 SAR\n10.500 KWD');
    });

    testWidgets(
        'stays in the currency it is held in, whatever market the seller works in',
        (WidgetTester tester) async {
      expect(
          await written(
              tester,
              (context) => RiderMoney.ofEach(
                  context, balances, (balance) => balance.cashInHand),
              market: MarketScope.kuwait),
          '40.00 SAR\n10.500 KWD');
      expect(
          await written(
              tester, (context) => RiderMoney.ofRow(context, 40, 'SAR'),
              market: MarketScope.kuwait),
          '40.00 SAR');
    });

    testWidgets('is the amount the server gave, where the store converts too',
        (WidgetTester tester) async {
      expect(
          await written(
              tester,
              (context) => RiderMoney.ofEach(
                  context, balances, (balance) => balance.cashInHand),
              converts: true),
          '40.00 SAR\n10.500 KWD');
    });

    testWidgets(
        'of a row is as it was where the row names no currency or the one the store has',
        (WidgetTester tester) async {
      expect(
          await written(
              tester, (context) => RiderMoney.ofRow(context, 40, null)),
          '40.00SR');
      expect(
          await written(
              tester, (context) => RiderMoney.ofRow(context, 40, 'SAR')),
          '40.00SR');
      expect(
          await written(
              tester, (context) => RiderMoney.ofRow(context, 10.5, 'KWD')),
          '10.500 KWD');
    });

    testWidgets('of an order he delivered is in the currency of the order',
        (WidgetTester tester) async {
      Future<void> delivered(Object? rate) => _show(
          tester,
          DeliveryManOrderHistoryWidget(
              orderModel: Order.fromJson(<String, dynamic>{
            'id': 7,
            'order_amount': 10.5,
            'order_status': 'delivered',
            'payment_method': 'cash_on_delivery',
            'created_at': '2026-12-22T09:00:00.000000Z',
            'currency_code': 'KWD',
            'currency_rate': rate
          })));

      await delivered(1);
      expect(find.text('10.500 KWD'), findsOneWidget);

      await delivered(12.2);
      expect(find.text('10.500 KWD'), findsNothing,
          reason: 'the amount of that order is not in dinars');
      expect(find.text('10.50SR'), findsOneWidget);
    });
  });
}
