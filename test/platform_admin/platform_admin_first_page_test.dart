import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_lamp_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_waiting_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_rows.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_trends_stage.dart';

import 'support/harness.dart';
import 'support/management_shell.dart';
import 'support/markets_over_time.dart';

/// The first page of the platform, over the shell and the services of the app and answers in the shape of the server's.
void main() {
  Future<ManagementShell> open(
    WidgetTester tester, {
    String market = PlatformMarketCode.all,
    int days = 7,
    Set<PlatformCapability> without = const <PlatformCapability>{},
    ServerAnswer? figures,
    Size size = PlatformAdminHarness.tallPhone,
    double textScale = 1,
  }) async {
    final ManagementShell shell = await ManagementShell.signIn(
        without: without, market: market, addedMarkets: <String>['EG', 'SY']);
    final MarketsOverTime markets = MarketsOverTime(
        days: days, only: market == PlatformMarketCode.all ? null : market);
    shell
      ..answer('GET /markets', <ServerAnswer>[markets.markets])
      ..answer('GET /overview', <ServerAnswer>[markets.overview])
      ..answer('GET /figures', <ServerAnswer>[figures ?? markets.figures]);
    await shell.pump(tester, size: size, textScale: textScale);
    return shell;
  }

  Finder inTheStage(Finder what) =>
      find.descendant(of: find.byType(PlatformTrendsStage), matching: what);

  List<String> textsOf(WidgetTester tester, Finder part) => tester
      .widgetList<Text>(find.descendant(of: part, matching: find.byType(Text)))
      .map((Text text) => text.data ?? text.textSpan!.toPlainText())
      .toList();

  final Finder daysOfTheOrders = find.byType(LavkooReadableBars);

  group('over all markets', () {
    testWidgets('leads with their orders and adds no amounts of theirs',
        (WidgetTester tester) async {
      await open(tester);

      final List<String> stage =
          textsOf(tester, find.byType(PlatformTrendsStage));
      expect(stage, contains('231'));
      expect(stage, contains('11 November – 17 November 2026'));
      expect(
          stage.where((String text) =>
              RegExp('[A-Z]{3}').hasMatch(text) && text.contains('.')),
          isEmpty);
    });

    testWidgets(
        'tells how each did in its own currencies, and opens the one that is chosen',
        (WidgetTester tester) async {
      final ManagementShell shell = await open(tester);

      final List<String> rows =
          textsOf(tester, find.byType(PlatformMarketRows));
      expect(rows, containsAll(<String>['Kuwait', 'Syria']));
      expect(rows.where((String text) => text.startsWith('KWD')), hasLength(2),
          reason: 'one of Kuwait, and one of Saudi Arabia beside its riyals');

      shell.adapter.requests.clear();
      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byType(PlatformMarketRows),
              matching: find.text('Kuwait')));
      expect(shell.sent('GET /figures').single.uri.queryParameters['market'],
          'KW');
      expect(shell.sent('GET /overview').single.uri.queryParameters['market'],
          'KW');
    });

    testWidgets('names the days once', (WidgetTester tester) async {
      await open(tester);

      expect(find.textContaining('17 Nov 2026, 7 days'), findsNothing);
      expect(find.textContaining('Updated'), findsOneWidget);
    });
  });

  group('of one market', () {
    testWidgets(
        'leads with the sales in its own currency, and another is a touch away',
        (WidgetTester tester) async {
      await open(tester, market: 'SA');

      expect(inTheStage(find.text('Sales')), findsOneWidget);
      expect(textsOf(tester, find.byType(PlatformTrendsStage)),
          contains('SAR 412.35'));

      await ManagementShell.press(tester, inTheStage(find.text('KWD')));

      final List<String> stage =
          textsOf(tester, find.byType(PlatformTrendsStage));
      expect(stage, contains('KWD 34.36'));
      expect(stage, isNot(contains('SAR 412.35')));
    });

    testWidgets('without an order draws no empty chart',
        (WidgetTester tester) async {
      await open(tester, market: 'OM');

      expect(inTheStage(find.text('No orders on these days')), findsOneWidget);
      expect(daysOfTheOrders, findsNothing);
      expect(find.text('Nothing is waiting for you here'), findsOneWidget);
    });
  });

  group('the days', () {
    testWidgets(
        'are read by a finger, and the whole window comes back when it leaves',
        (WidgetTester tester) async {
      await open(tester);
      expect(inTheStage(find.text('Orders')), findsWidgets);

      final Rect chart = tester.getRect(daysOfTheOrders);
      final TestGesture finger =
          await tester.startGesture(chart.centerLeft + const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 200));
      await finger.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 700));

      expect(inTheStage(find.text('11 November')), findsWidgets);
      expect(textsOf(tester, find.byType(PlatformTrendsStage)),
          isNot(contains('231')));

      await finger.up();
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
      expect(
          textsOf(tester, find.byType(PlatformTrendsStage)), contains('231'));
    });

    testWidgets('are walked through by a screen reader',
        (WidgetTester tester) async {
      final SemanticsHandle hearing = tester.ensureSemantics();
      await open(tester);

      final SemanticsNode days =
          tester.getSemantics(find.bySemanticsLabel('Orders day by day').first);
      expect(days.value, startsWith('17 November: '));
      expect(days.decreasedValue, startsWith('16 November: '));
      hearing.dispose();
    });

    testWidgets('stand in a list too, the latest first',
        (WidgetTester tester) async {
      await open(tester);

      await ManagementShell.press(tester, find.byTooltip('Orders day by day'));

      final List<String> list = textsOf(tester, find.byType(BottomSheet));
      expect(list, contains('Latest first'));
      expect(
          list.indexOf('17 November'), lessThan(list.indexOf('11 November')));
    });
  });

  group('what waits', () {
    testWidgets(
        'is lit once, and beside it stand the critical alerts and the warnings',
        (WidgetTester tester) async {
      await open(tester);

      expect(find.byType(LavkooLampCardWidget), findsOneWidget);
      expect(
          tester
              .widget<LavkooLampCardWidget>(find.byType(LavkooLampCardWidget))
              .figure,
          '13');
      expect(
          tester
              .widgetList<LavkooCountPillWidget>(
                  find.byType(LavkooCountPillWidget))
              .map((LavkooCountPillWidget pill) =>
                  '${pill.figure} ${pill.words}'),
          <String>['1 Critical', '5 Warning']);
    });

    testWidgets('opens the critical alerts alone', (WidgetTester tester) async {
      final ManagementShell shell = await open(tester);

      await ManagementShell.press(tester, find.text('Critical').first);

      expect(shell.sent('GET /alerts').last.uri.queryParameters['severity'],
          'critical');
    });

    testWidgets('in one market opens the list the count was made of',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await open(tester, market: 'SA', without: <PlatformCapability>{
        PlatformCapability.orders,
        PlatformCapability.returns,
      });

      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byType(LavkooWaitingWidget),
              matching: find.text('Products out of stock')));

      final Map<String, String> asked =
          shell.sent('GET /products').last.uri.queryParameters;
      expect(asked['market'], 'SA');
      expect(asked['condition'], 'zero_stock');
    });

    testWidgets('names nothing the grant cannot open',
        (WidgetTester tester) async {
      await open(tester, market: 'SA', without: <PlatformCapability>{
        PlatformCapability.alerts,
        PlatformCapability.orders,
        PlatformCapability.returns,
        PlatformCapability.products,
      });

      expect(find.byType(LavkooWaitingWidget), findsNothing);
      expect(find.byType(LavkooNothingWaitsWidget), findsNothing);
    });
  });

  group('a server that does not know the days', () {
    testWidgets('leaves the page as it was, and is asked once',
        (WidgetTester tester) async {
      final ManagementShell shell = await open(tester,
          figures: (status: 404, body: const <String, Object?>{}));

      expect(find.byType(PlatformTrendsStage), findsNothing);
      expect(find.byType(PlatformMarketRows), findsNothing);
      expect(find.byType(PlatformMarketCard), findsWidgets);
      expect(find.textContaining('17 Nov 2026, 7 days'), findsOneWidget);

      await PlatformAdminHarness.chooseMarket(tester, 'Kuwait');
      await ManagementShell.settle(tester);
      expect(shell.sent('GET /figures'), hasLength(1));
      expect(shell.sent('GET /overview'), hasLength(2));
    });
  });

  testWidgets('it fits the narrowest phone in letters twice their size',
      (WidgetTester tester) async {
    for (final String market in <String>[PlatformMarketCode.all, 'SY']) {
      await open(tester,
          market: market,
          days: 30,
          size: PlatformAdminHarness.narrowPhone,
          textScale: 2);
      await ManagementShell.reach(tester, find.byType(PlatformMarketCard));

      expect(tester.takeException(), isNull, reason: market);
    }
  });
}
