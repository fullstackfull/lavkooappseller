import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_actions_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stock_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  Widget shelf(int left,
          {int limit = 10, VoidCallback? onTap, VoidCallback? onMore}) =>
      LavkooStockNicheWidget(
          product: 2,
          left: left,
          limit: limit,
          name: 'Rose water',
          brand: 'Amberleaf',
          onTap: onTap,
          onMore: onMore);
  LavkooBottleWidget bottle(WidgetTester tester) =>
      tester.widget<LavkooBottleWidget>(find.byType(LavkooBottleWidget));

  testWidgets('a bottle is as full as its shelf', (WidgetTester tester) async {
    await showPart(tester, shelf(10));
    expect(bottle(tester).level, .25);
    expect(bottle(tester).state, LavkooLevel.low);

    await showPart(tester, shelf(30));
    expect(bottle(tester).level, .75);
    expect(bottle(tester).state, LavkooLevel.plenty);

    await showPart(tester, shelf(0));
    expect(bottle(tester).level, 0);
    expect(bottle(tester).state, LavkooLevel.gone);

    await showPart(tester, shelf(3, limit: 0));
    expect(bottle(tester).level, .25);
    expect(bottle(tester).state, LavkooLevel.low);
  });

  testWidgets('a bottle that stands alone is as full as the stock of it',
      (WidgetTester tester) async {
    await showPart(
        tester, const LavkooVesselWidget(product: 2, left: 10, limit: 10));
    expect(bottle(tester).level, .25);
    expect(bottle(tester).state, LavkooLevel.low);

    await showPart(tester, const LavkooVesselWidget(product: 2, left: 30));
    expect(bottle(tester).level, .75);
    expect(bottle(tester).state, LavkooLevel.plenty,
        reason: 'a shop that named no number does not call thirty few');

    await showPart(tester,
        const LavkooVesselWidget(product: 2, left: 30, isRunningLow: true));
    expect(bottle(tester).state, LavkooLevel.low,
        reason: 'the server knows it better');

    await showPart(tester, const LavkooVesselWidget(product: 2, left: 0));
    expect(bottle(tester).level, 0);
    expect(bottle(tester).state, LavkooLevel.gone);
  });

  testWidgets('a page that knows better says itself whether a product runs low',
      (WidgetTester tester) async {
    await showPart(
        tester,
        const LavkooStockNicheWidget(
            product: 2,
            left: 30,
            limit: 0,
            name: 'Rose water',
            isRunningLow: false));
    expect(bottle(tester).state, LavkooLevel.plenty);
    expect(bottle(tester).level, .75);
  });

  testWidgets('the product and what else can be done with it are two buttons',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    int opened = 0;
    int more = 0;
    await showPart(
        tester, shelf(4, onTap: () => opened++, onMore: () => more++));

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    expect((opened, more), (0, 1));
    await tester.tap(find.byType(LavkooBottleWidget));
    await tester.pumpAndSettle();
    expect((opened, more), (1, 1));

    expect(
        find.bySemanticsLabel(RegExp('actions, Rose water')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('4(.|\n)*Rose water(.|\n)*Amberleaf')),
        findsOneWidget);
    hearing.dispose();
  });

  testWidgets('what cannot be taken back stands under the other actions',
      (WidgetTester tester) async {
    final List<String> done = <String>[];
    LavkooAction action(String name, {bool isDanger = false}) => LavkooAction(
        icon: Icons.edit_outlined,
        name: name,
        isDanger: isDanger,
        onTap: () => done.add(name));
    await showPart(
        tester,
        LavkooActionsWidget(actions: <LavkooAction>[
          action('Delete', isDanger: true),
          action('Edit'),
          action('Print the labels of this product'),
        ]),
        width: 320,
        textScale: 1.6);

    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(find.text('Delete')).dy,
        greaterThan(tester.getBottomLeft(find.text('Edit')).dy + 14));
    for (final String name in <String>['Edit', 'Delete']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }
    expect(done, <String>['Edit', 'Delete']);
  });
}
