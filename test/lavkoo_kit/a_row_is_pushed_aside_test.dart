import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/di_container.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  final List<String> done = <String>[];

  setUp(() async {
    done.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    if (sl.isRegistered<SharedPreferences>()) {
      await sl.unregister<SharedPreferences>();
    }
    sl.registerSingleton<SharedPreferences>(
        await SharedPreferences.getInstance());
  });
  tearDown(() => sl.unregister<SharedPreferences>());

  Widget anOrder() => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        const LavkooSwipeHintWidget(list: 'orders', words: 'Swipe an order'),
        LavkooSwipeRowWidget(
          list: 'orders',
          towardsEnd: LavkooSwipeAct(
              icon: Icons.check_rounded,
              label: 'Confirm',
              onDone: () => done.add('confirmed')),
          towardsStart: LavkooSwipeAct(
              icon: Icons.call,
              label: 'Call',
              isForward: false,
              onDone: () => done.add('called')),
          child: Container(
              key: const ValueKey<String>('row'),
              height: 84,
              color: const Color(0xFF123322)),
        ),
      ]);

  final Finder row = find.byKey(const ValueKey<String>('row'));

  testWidgets('does its act only beyond the threshold, and is felt there once',
      (WidgetTester tester) async {
    final List<String> felt = feltSince(tester);
    await showPart(tester, anOrder());

    await tester.drag(row, const Offset(90, 0));
    await tester.pumpAndSettle();
    expect(done, isEmpty);
    expect(felt, isEmpty);

    await tester.drag(row, const Offset(190, 0));
    await tester.pumpAndSettle();
    expect(done, <String>['confirmed']);
    expect(felt, <String>['mediumImpact']);
    expect(tester.getTopLeft(row).dx, 0, reason: 'it is back in its place');
  });

  testWidgets('goes on in the direction of the reader',
      (WidgetTester tester) async {
    await showPart(tester, anOrder(), language: 'ar');

    await tester.drag(row, const Offset(-190, 0));
    await tester.pumpAndSettle();
    await tester.drag(row, const Offset(190, 0));
    await tester.pumpAndSettle();

    expect(done, <String>['confirmed', 'called']);
  });

  testWidgets('that is brought back under the finger does nothing',
      (WidgetTester tester) async {
    await showPart(tester, anOrder());

    final TestGesture finger = await tester.startGesture(tester.getCenter(row));
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(160, 0));
    await tester.pump();
    await finger.moveBy(const Offset(-120, 0));
    await finger.up();
    await tester.pumpAndSettle();

    expect(done, isEmpty);
  });

  testWidgets('is caught on its way back where it lies',
      (WidgetTester tester) async {
    await showPart(tester, anOrder());
    await tester.drag(row, const Offset(90, 0));
    await tester.pump(const Duration(milliseconds: 40));
    final double lies = tester.getTopLeft(row).dx;
    expect(lies, greaterThan(10));

    final TestGesture finger = await tester.startGesture(tester.getCenter(row));
    await finger.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(tester.getTopLeft(row).dx, closeTo(lies, 22));

    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(row).dx, 0);
  });

  testWidgets('offers the same acts by name to a screen reader',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(tester, anOrder());

    final SemanticsNode node = tester.getSemantics(row);
    final List<String?> acts = <String?>[
      for (final int id
          in node.getSemanticsData().customSemanticsActionIds ?? <int>[])
        CustomSemanticsAction.getAction(id)!.label,
    ];
    expect(acts, unorderedEquals(<String>['Confirm', 'Call']));
    hearing.dispose();
  });

  testWidgets('goes back at once where the phone asks for less movement',
      (WidgetTester tester) async {
    await showPart(tester, anOrder(), isStill: true);
    await tester.drag(row, const Offset(90, 0));
    await tester.pump();

    expect(tester.getTopLeft(row).dx, 0);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the sentence over the list leaves once both ways were used',
      (WidgetTester tester) async {
    await showPart(tester, anOrder());
    expect(find.text('Swipe an order'), findsOneWidget);

    await tester.drag(row, const Offset(190, 0));
    await tester.pumpAndSettle();
    expect(find.text('Swipe an order'), findsOneWidget);

    await tester.drag(row, const Offset(-190, 0));
    await tester.pumpAndSettle();
    expect(find.text('Swipe an order'), findsNothing);

    await showPart(tester, KeyedSubtree(key: UniqueKey(), child: anOrder()));
    expect(find.text('Swipe an order'), findsNothing,
        reason: 'this phone has learnt it');
  });

  for (final Brightness brightness in Brightness.values) {
    testWidgets(
        'the paper of a list lets nothing shine through and opens at a touch, in ${brightness.name} mode',
        (WidgetTester tester) async {
      final List<String> felt = feltSince(tester);
      await showPart(
          tester,
          LavkooPaperWidget(
              onTap: () => done.add('opened'), child: const Text('An order')),
          brightness: brightness);

      final BoxDecoration paper = tester
          .widget<DecoratedBox>(find
              .descendant(
                  of: find.byType(LavkooPaperWidget),
                  matching: find.byType(DecoratedBox))
              .first)
          .decoration as BoxDecoration;
      for (final Color colour in <Color>[
        if (paper.color != null) paper.color!,
        ...?paper.gradient?.colors,
      ]) {
        expect(colour.a, 1);
      }

      await tester.tap(find.text('An order'));
      expect(done, <String>['opened']);
      expect(felt, <String>['lightImpact']);
    });
  }
}
