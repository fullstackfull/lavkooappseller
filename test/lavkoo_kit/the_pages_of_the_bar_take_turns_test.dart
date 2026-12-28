import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pages_widget.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  Future<void> show(WidgetTester tester, int page, {bool isStill = false}) =>
      showPart(
        tester,
        SizedBox(
          height: 300,
          child: LavkooPagesWidget(shown: page, pages: <Widget>[
            const TextField(),
            TextButton(onPressed: () {}, child: const Text('Orders')),
          ]),
        ),
        isStill: isStill,
      );

  testWidgets(
      'the page before is seen on the way, and only the chosen one after',
      (WidgetTester tester) async {
    await show(tester, 0);
    await show(tester, 1);
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Orders').hitTestable(), findsOneWidget);
  });

  testWidgets('what was written on a page is there when one comes back',
      (WidgetTester tester) async {
    await show(tester, 0);
    await tester.enterText(find.byType(TextField), 'serum');
    await show(tester, 1);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);

    await show(tester, 0);
    await tester.pumpAndSettle();
    expect(find.text('serum'), findsOneWidget);
  });

  testWidgets('with reduced motion the chosen page is there at once',
      (WidgetTester tester) async {
    await show(tester, 0, isStill: true);
    await show(tester, 1, isStill: true);

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Orders').hitTestable(), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
