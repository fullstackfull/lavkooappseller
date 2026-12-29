import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_quantity_widget.dart';

import '../support/a_part_of_the_kit.dart';

class _AShelf extends StatefulWidget {
  const _AShelf(this.quantity);

  final int quantity;

  @override
  State<_AShelf> createState() => _AShelfState();
}

class _AShelfState extends State<_AShelf> {
  late int quantity = widget.quantity;

  @override
  Widget build(BuildContext context) => LavkooQuantityWidget(
        quantity: quantity,
        words: 'Pieces on the shelf',
        onChanged: (int now) => setState(() => quantity = now),
      );
}

void main() {
  int quantityOf(WidgetTester tester) =>
      tester.state<_AShelfState>(find.byType(_AShelf)).quantity;
  String written(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;
  final Finder bottle = find.byType(LavkooBottleWidget);

  testWidgets('the liquid is drawn up and down, and the number follows',
      (WidgetTester tester) async {
    final List<String> felt = feltSince(tester);
    await showPart(tester, const _AShelf(10));

    await tester.drag(bottle, const Offset(0, -59));
    await tester.pumpAndSettle();
    expect(quantityOf(tester), inInclusiveRange(20, 30));
    expect(written(tester), '${quantityOf(tester)}');
    expect(felt, isNotEmpty);

    await tester.drag(bottle, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(quantityOf(tester), 0, reason: 'a bottle is never less than empty');
  });

  testWidgets('a piece is added and taken, and none is taken from nothing',
      (WidgetTester tester) async {
    await showPart(tester, const _AShelf(1));

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    expect(written(tester), '2');
    for (int time = 0; time < 4; time++) {
      await tester.tap(find.byIcon(Icons.remove_rounded), warnIfMissed: false);
      await tester.pump();
    }
    expect(quantityOf(tester), 0);
  });

  testWidgets('the number is typed, in the digits of an Arabic keyboard too',
      (WidgetTester tester) async {
    await showPart(tester, const _AShelf(3), language: 'ar');

    await tester.enterText(find.byType(TextField), '٢٤');
    await tester.pumpAndSettle();
    expect(quantityOf(tester), 24);
    expect(written(tester), '24');

    await tester.enterText(find.byType(TextField), '');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(quantityOf(tester), 24, reason: 'no number is not nothing');
    expect(written(tester), '24');
  });

  testWidgets('a bottle with more than a full shelf still has room above',
      (WidgetTester tester) async {
    await showPart(tester, const _AShelf(200));

    await tester.drag(bottle, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(quantityOf(tester), 250);
  });

  testWidgets('is one slider and two buttons for a screen reader',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(tester, const _AShelf(12));
    final SemanticsFinder shelf = find.semantics
        .byPredicate((SemanticsNode node) => node.flagsCollection.isSlider);

    expect(shelf.evaluate().single.label, 'Pieces on the shelf');
    expect(shelf.evaluate().single.value, '12');
    tester.semantics.increase(shelf);
    await tester.pump();
    expect(quantityOf(tester), 13);
    hearing.dispose();
  });

  testWidgets('fits the narrowest phone in letters twice their size',
      (WidgetTester tester) async {
    await showPart(tester, const SingleChildScrollView(child: _AShelf(123456)),
        width: 320, textScale: 2);

    expect(tester.takeException(), isNull);
  });
}
