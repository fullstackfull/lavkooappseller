import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stepper_widget.dart';

import '../support/a_part_of_the_kit.dart';

class _ALine extends StatefulWidget {
  const _ALine(this.quantity, {this.most});

  final int quantity;
  final int? most;

  @override
  State<_ALine> createState() => _ALineState();
}

class _ALineState extends State<_ALine> {
  late int quantity = widget.quantity;

  @override
  Widget build(BuildContext context) => LavkooStepperWidget(
        quantity: quantity,
        most: widget.most,
        onChanged: (int now) => setState(() => quantity = now),
      );
}

void main() {
  Future<void> press(WidgetTester tester, IconData sign) async {
    await tester.tap(find.byIcon(sign), warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  testWidgets('a line has never less than one piece nor more than there are',
      (WidgetTester tester) async {
    final List<String> felt = feltSince(tester);
    await showPart(tester, const _ALine(1, most: 3));

    await press(tester, Icons.remove_rounded);
    expect(find.text('1'), findsOneWidget);

    await press(tester, Icons.add_rounded);
    await press(tester, Icons.add_rounded);
    expect(find.text('3'), findsOneWidget);
    felt.clear();

    await press(tester, Icons.add_rounded);
    expect(find.text('3'), findsOneWidget, reason: 'there are only three');
    expect(felt, isEmpty, reason: 'a button that is out does nothing');
  });

  testWidgets('a chip says that it is chosen, or what a touch takes away',
      (WidgetTester tester) async {
    final SemanticsHandle spoken = tester.ensureSemantics();
    int touched = 0;
    await showPart(
      tester,
      Column(children: <Widget>[
        LavkooChipWidget(label: 'Rose', isChosen: true, onTap: () => touched++),
        LavkooChipWidget(
            label: 'This week',
            icon: Icons.close_rounded,
            does: 'All days',
            isChosen: null,
            onTap: () => touched++),
      ]),
    );

    expect(tester.getSemantics(find.byType(LavkooChipWidget).first),
        isSemantics(label: 'Rose', isSelected: true, isButton: true));
    final SemanticsNode inForce =
        tester.getSemantics(find.byType(LavkooChipWidget).last);
    expect(inForce.label, contains('All days'));
    expect(tester.getSize(find.byType(LavkooChipWidget).first).height,
        greaterThanOrEqualTo(44));

    await tester.tap(find.text('Rose'));
    await tester.tap(find.text('This week'));
    expect(touched, 2);
    spoken.dispose();
  });

  testWidgets('a round button waits for its answer and is not touched twice',
      (WidgetTester tester) async {
    int touched = 0;
    await showPart(
      tester,
      LavkooRoundButtonWidget(
          icon: Icons.receipt_long_outlined,
          label: 'Invoice',
          isBusy: true,
          onTap: () => touched++),
    );

    expect(find.byType(LavkooBusyMarkWidget), findsOneWidget);
    await tester.tap(find.byType(LavkooRoundButtonWidget), warnIfMissed: false);
    expect(touched, 0);
  });
}
