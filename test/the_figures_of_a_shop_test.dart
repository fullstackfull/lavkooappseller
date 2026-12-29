import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/services/control_tower_service_interface.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/home/domain/services/seller_analytics_service_interface.dart';

/// What the first page of a shop reads: today, the last two weeks and the month, one currency at a time.
void main() {
  late _Figures server;
  late _Briefings briefings;
  late ShopFiguresController figures;

  setUp(() {
    server = _Figures();
    briefings = _Briefings();
    figures = ShopFiguresController(
        analytics: server,
        controlTower: briefings,
        now: () => DateTime(2026, 12, 28, 3));
  });

  test('today, two weeks with the day to come, and the month are asked for',
      () async {
    await figures.load();

    expect(server.asked, <Map<String, String>>[
      <String, String>{'period': 'today'},
      <String, String>{
        'period': 'custom_date',
        'from': '2026-12-14',
        'to': '2026-12-29',
      },
      <String, String>{'period': 'this_month'},
    ]);
    expect(figures.wasRead, isTrue);
    expect(figures.whyUnread, isNull);
    expect(briefings.wasAsked, isFalse);
    expect(figures.stock?.soldOut, 7);
  });

  test('a day that has not come is no day without sales', () async {
    await figures.load();

    expect(figures.lately!.moneyIn('SAR')!.series, <double?>[120.5, 0, null]);
  });

  test('money of two currencies is read one at a time and never added',
      () async {
    await figures.load();
    expect(figures.currencies, <String>['SAR', 'AED']);
    expect(figures.currency, 'SAR');

    int told = 0;
    figures.addListener(() => told++);
    figures.choose('AED');
    figures.choose('AED');

    expect(figures.currency, 'AED');
    expect(told, 1);
    expect(figures.lately!.moneyIn(figures.currency)!.text, 'AED90.00');

    server.currencies = <String>['SAR'];
    await figures.load();
    expect(figures.currency, 'SAR', reason: 'the other is not offered now');
  });

  test('a server that does not know the figures is asked for its briefing',
      () async {
    server.refusal = 404;
    await figures.load();

    expect(figures.lately, isNull);
    expect(figures.briefing!.orders, 5);
    expect(figures.whyUnread, isNull, reason: 'nothing went wrong');
    expect(figures.wasRead, isTrue);
  });

  test('why nothing came is kept only where another try may help', () async {
    server.refusal = 500;
    briefings.isRefused = true;
    await figures.load();
    expect(figures.whyUnread, 'server_error');

    server.refusal = 403;
    await figures.load();
    expect(figures.whyUnread, isNull);
  });

  test('an answer about the shop before is dropped', () async {
    server.isHeld = true;
    final Future<void> loading = figures.load();
    figures.forget();
    server.letGo();
    await loading;

    expect(figures.lately, isNull);
    expect(figures.wasRead, isFalse);
  });

  test('a period is asked for once, and again when it came to nothing',
      () async {
    await figures.load();
    server.asked.clear();

    await figures.readOver(FiguresOver.month);
    expect(server.asked, isEmpty);

    server.refusal = 500;
    await figures.readOver(FiguresOver.year);
    expect(figures.whyUnreadOver(FiguresOver.year), 'server_error');

    server.refusal = null;
    await figures.readOver(FiguresOver.year);
    expect(figures.whyUnreadOver(FiguresOver.year), isNull);
    expect(figures.over(FiguresOver.year), isNotNull);
    expect(server.asked, hasLength(2));
  });

  group('a stock lasts as many days as the pace of the period says', () {
    BestSeller seller({int? stock, int units = 10}) => BestSeller(
        id: 1,
        name: '',
        image: '',
        amount: '',
        units: units,
        stock: stock,
        series: const <double?>[4, 0, 0, 6, null, null]);

    test('counted over the days that have passed', () {
      expect(seller(stock: 25).daysTheStockLasts, 10);
      expect(seller(stock: 0).daysTheStockLasts, 0);
    });

    test('and from what stands on the shelf now, where it was filled since',
        () {
      expect(seller(stock: 0).daysThatLast(50), 20);
      expect(seller(stock: 25).daysThatLast(null), isNull);
    });

    test('and nothing is said of what has no stock or was not sold', () {
      expect(seller().daysTheStockLasts, isNull);
      expect(seller(stock: 25, units: 0).daysTheStockLasts, isNull);
    });
  });
}

class _Figures extends Fake implements SellerAnalyticsServiceInterface {
  final List<Map<String, String>> asked = <Map<String, String>>[];
  List<String> currencies = <String>['SAR', 'AED'];
  int? refusal;
  bool isHeld = false;
  final Completer<void> _held = Completer<void>();

  void letGo() => _held.complete();

  @override
  Future<ApiResponse> getFigures(Map<String, String> period) async {
    asked.add(period);
    if (isHeld) await _held.future;

    return switch (refusal) {
      null => _answered(_figures),
      404 => ApiResponse.withError('not_found'),
      403 => ApiResponse.withError('access_denied'),
      _ => ApiResponse.withError('server_error'),
    };
  }

  Map<String, dynamic> get _figures => <String, dynamic>{
        'period': <String, dynamic>{
          'words': '14 – 29 ديسمبر 2026',
          'marks': <String>['27 ديسمبر', '28 ديسمبر', '29 ديسمبر'],
        },
        'orders': <String, dynamic>{
          'value': 3,
          'series': <int?>[3, 0, null],
        },
        'sales': <Map<String, dynamic>>[
          for (final String currency in currencies)
            <String, dynamic>{
              'currency': currency,
              'value': 90,
              'text': '${currency}90.00',
              'series': <num?>[120.5, 0, null],
            },
        ],
        'stock': <String, int>{'plenty': 61, 'low': 7, 'sold_out': 7},
      };
}

class _Briefings extends Fake implements ControlTowerServiceInterface {
  bool wasAsked = false;
  bool isRefused = false;

  @override
  Future<ApiResponse> getBriefing() async {
    wasAsked = true;

    return isRefused
        ? ApiResponse.withError('server_error')
        : _answered(<String, dynamic>{
            'today': <String, dynamic>{'orders': 5, 'revenue': 640},
            'currency': 'SAR',
          });
  }
}

ApiResponse _answered(Map<String, dynamic> body) =>
    ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(), statusCode: 200, data: body));
