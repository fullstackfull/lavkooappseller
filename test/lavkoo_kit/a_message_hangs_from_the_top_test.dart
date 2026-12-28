import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_toast_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

import '../support/a_page_with_words.dart';
import '../support/a_part_of_the_kit.dart';

void main() {
  int undone = 0;
  final Finder message = find.byType(LavkooToastWidget);

  Future<void> tellOf(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844)
      ..viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);
    undone = 0;
    await openWithWords(
      tester,
      locale: const Locale('en', 'US'),
      Scaffold(
        body: Builder(
          builder: (BuildContext context) => Center(
            child: TextButton(
              onPressed: () => showLavkooUndo(context,
                  message: 'Taken off the list', onUndo: () => undone++),
              child: const Text('Take it off'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Take it off'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('under the clock, over no row and no button at the foot',
      (WidgetTester tester) async {
    await tellOf(tester);

    final Rect hung = tester.getRect(message);
    expect(hung.top, greaterThanOrEqualTo(47));
    expect(hung.bottom, lessThan(844 / 4));
  });

  testWidgets('offers the way back for a while and then leaves',
      (WidgetTester tester) async {
    await tellOf(tester);
    final List<String> felt = feltSince(tester);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(felt, <String>['lightImpact']);
    expect(message, findsNothing);

    await tester.tap(find.text('Take it off'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(message, findsOneWidget);
    await tester.pump(LavkooMotion.undo);
    await tester.pumpAndSettle();
    expect(message, findsNothing);
    expect(undone, 1);
  });

  testWidgets('can be pushed away upwards', (WidgetTester tester) async {
    await tellOf(tester);

    await tester.drag(message, const Offset(0, -80));
    await tester.pumpAndSettle();

    expect(message, findsNothing);
    expect(undone, 0);
  });

  testWidgets('is told to a screen reader as it comes',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await tellOf(tester);

    expect(tester.getSemantics(message), isSemantics(isLiveRegion: true));
    hearing.dispose();
  });

  testWidgets('goes along when the page it was told on closes',
      (WidgetTester tester) async {
    Widget page(String name, void Function(BuildContext) then) => Scaffold(
          body: Builder(
            builder: (BuildContext context) =>
                TextButton(onPressed: () => then(context), child: Text(name)),
          ),
        );
    await openWithWords(
      tester,
      locale: const Locale('en', 'US'),
      page(
        'Open',
        (BuildContext context) => Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (_) => page('Close', (BuildContext context) {
              showLavkooUndo(context, message: 'Sent', onUndo: () {});
              Navigator.pop(context);
            }),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    for (int frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(tester.takeException(), isNull);
    expect(message, findsOneWidget);
  });
}
