import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ring_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  const Rect paper = Rect.fromLTWH(0, 0, 300, 100);

  test('a ticket is bitten where it is torn, on the side its line begins', () {
    const LavkooTicketBorder ticket = LavkooTicketBorder(stub: 100);

    final Path left =
        ticket.getOuterPath(paper, textDirection: TextDirection.ltr);
    expect(left.contains(const Offset(100, 4)), isFalse);
    expect(left.contains(const Offset(200, 4)), isTrue);

    final Path right =
        ticket.getOuterPath(paper, textDirection: TextDirection.rtl);
    expect(right.contains(const Offset(200, 4)), isFalse);
    expect(right.contains(const Offset(100, 4)), isTrue);
  });

  test('a receipt is torn along small holes at its foot and whole above', () {
    final Path receipt = const LavkooReceiptBorder().getOuterPath(paper);

    final Iterable<double> places =
        Iterable<double>.generate(296, (int x) => x + 2);
    bool isPaper(double x, double y) => receipt.contains(Offset(x, y));
    expect(places.where((double x) => !isPaper(x, 98.5)), isNotEmpty);
    expect(places.every((double x) => isPaper(x, 3)), isTrue);
  });

  test(
      'a paper that comes from under something is torn above and whole at its foot',
      () {
    final Path paperAbove =
        const LavkooReceiptBorder(isTornAbove: true).getOuterPath(paper);

    final Iterable<double> places =
        Iterable<double>.generate(296, (int x) => x + 2);
    bool isPaper(double x, double y) => paperAbove.contains(Offset(x, y));
    expect(places.where((double x) => !isPaper(x, 1.5)), isNotEmpty);
    expect(places.every((double x) => isPaper(x, 97)), isTrue);
  });

  testWidgets('a receipt is there at once where nothing may move',
      (WidgetTester tester) async {
    const Widget receipt = LavkooReceiptWidget(
      lines: <Widget>[LavkooFactWidget(name: 'Goods', value: '310.00 SAR')],
      total:
          LavkooFactWidget(name: 'Total', value: '310.00 SAR', isStrong: true),
    );
    await showPart(tester, receipt, isStill: true);
    expect(tester.hasRunningAnimations, isFalse);

    final double height =
        tester.getSize(find.byType(LavkooReceiptWidget)).height;
    await showPart(tester, const SizedBox());
    await showPart(tester, receipt);
    expect(tester.getSize(find.byType(LavkooReceiptWidget)).height, height,
        reason: 'nothing under it moves while it comes out of its slot');
    await tester.pumpAndSettle();
  });

  testWidgets('a ring says its share once', (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(
        tester,
        const LavkooRingWidget(
            part: .92, spoken: '92% went out in time', child: Text('92%')));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('92% went out in time'), findsOneWidget);
    expect(find.bySemanticsLabel('92%'), findsNothing);
    hearing.dispose();
  });

  testWidgets('a stamp that lands is felt once and lies still afterwards',
      (WidgetTester tester) async {
    final List<String> felt = feltSince(tester);
    await showPart(tester, const LavkooStampWidget(words: 'Paid', lands: true));
    await tester.pumpAndSettle();
    expect(felt, hasLength(1));

    await showPart(tester, const LavkooStampWidget(words: 'Paid', size: 60));
    await tester.pumpAndSettle();
    expect(felt, hasLength(1));
  });

  testWidgets('a ticket fits the narrowest phone in letters twice their size',
      (WidgetTester tester) async {
    await showPart(
        tester,
        const LavkooTicketWidget(
          worth: FittedBox(child: Text('1,250.500 KWD')),
          child: Text('RAMADAN15, until 28 February, used 214 times'),
        ),
        width: 320,
        textScale: 2,
        language: 'ar');
    expect(tester.takeException(), isNull);
  });
}
