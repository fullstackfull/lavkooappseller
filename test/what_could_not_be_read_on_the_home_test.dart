import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_road_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_waiting_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/services/control_tower_service_interface.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/services/seller_analytics_service_interface.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/orders_road_widget.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/waiting_work_widget.dart';

import 'support/a_page_with_words.dart';

/// A part of the home whose answer was refused says so in its place and is asked for again there: it
/// neither waits for ever nor keeps the figures of another period.
void main() {
  late _Server server;
  late SellerAnalyticsController analytics;

  setUp(() {
    server = _Server();
    analytics =
        SellerAnalyticsController(sellerAnalyticsServiceInterface: server);
  });

  Future<void> openHome(WidgetTester tester) => openWithWords(
        tester,
        const Scaffold(
          body: SingleChildScrollView(
            child: Column(children: <Widget>[
              WaitingWorkWidget(onOpenOrders: null),
              OrdersRoadWidget(onOpenOrders: null),
            ]),
          ),
        ),
        locale: const Locale('en', 'US'),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SellerAnalyticsController>.value(
              value: analytics),
          ChangeNotifierProvider<ShopFiguresController>(
              create: (_) => ShopFiguresController(
                  analytics: server, controlTower: _NoBriefing())),
        ],
      );

  testWidgets('orders that could not be counted are asked for once more',
      (WidgetTester tester) async {
    await openHome(tester);
    expect(find.byType(LavkooBonesWidget), findsNWidgets(2));

    unawaited(analytics.getAnalyticsFilterData('overall'));
    server.refuse('overall');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LavkooBonesWidget), findsNothing);
    expect(find.byType(LavkooRoadWidget), findsNothing);

    await tester.tap(find.byTooltip('Retry'));
    await tester.pump();
    expect(find.byType(LavkooBonesWidget), findsNWidgets(2));
    server.answer('overall', _counts(pending: 4));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(LavkooRoadWidget), findsOneWidget);
    expect(find.byType(LavkooWaitingWidget), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  test('of two periods asked for the last is shown, whichever answers first',
      () async {
    final Future<void> all = analytics.getAnalyticsFilterData('overall');
    final Future<void> today = analytics.getAnalyticsFilterData('today');
    server.answer('today', _counts(pending: 1));
    server.answer('overall', _counts(pending: 9));
    await Future.wait(<Future<void>>[all, today]);

    expect(analytics.businessAnalyticsFilterData!.pending, 1);
    expect(analytics.standing!.pending, 9);
  });

  test('what was earned in a year does not stand under the name of a month',
      () async {
    final Future<void> year = analytics.getDashboardRevenueData('yearEarn');
    server.answer('yearEarn', _earned(120));
    await year;
    expect(analytics.userEarnings, <double?>[120]);

    analytics
      ..setRevenueFilterName('this_month')
      ..setRevenueFilterType(1);
    expect(analytics.userEarnings, isNull);

    server.refuse('MonthEarn');
    await pumpEventQueue();
    expect(analytics.userEarnings, isNull);
    expect(analytics.isEarningStatisticsLoading, isFalse);
  });
}

Map<String, dynamic> _counts({required int pending}) => <String, dynamic>{
      'pending': pending,
      'confirmed': 0,
      'processing': 0,
      'out_for_delivery': 0,
      'delivered': 0,
      'canceled': 0,
      'returned': 0,
      'failed': 0,
    };

Map<String, dynamic> _earned(double amount) => <String, dynamic>{
      'seller_earn': <double>[amount],
      'commission_earn': <double>[0],
    };

class _Server implements SellerAnalyticsServiceInterface {
  final Map<String, Completer<ApiResponse>> _asked =
      <String, Completer<ApiResponse>>{};

  void answer(String type, Map<String, dynamic> body) =>
      _asked.remove(type)!.complete(answered(body));

  void refuse(String type) => _asked
      .remove(type)!
      .complete(ApiResponse.withError('something_went_wrong'));

  Future<ApiResponse> _ask(String? type) =>
      (_asked[type!] = Completer<ApiResponse>()).future;

  @override
  Future<dynamic> getEarningStatistics(String? type) => _ask(type);

  @override
  Future<dynamic> getOrderStatistics(String? type) => _ask(type);

  @override
  Future<dynamic> getFigures(Map<String, String> period) async =>
      ApiResponse.withError('something_went_wrong');
}

class _NoBriefing implements ControlTowerServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
