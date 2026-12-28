import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';

import '../support/a_part_of_the_kit.dart';

const TextStyle _tenWide = TextStyle(fontSize: 10, height: 1);

/// Every letter is ten wide, so a line of 300 holds thirty of them, twelve of its width being the gap.
Widget _line(String words, String figure, {double heightOfFigure = 10}) =>
    SizedBox(
      width: 300,
      child: LavkooFairLineWidget(
        words: Text(words, style: _tenWide),
        figure:
            Text(figure, style: TextStyle(fontSize: heightOfFigure, height: 1)),
      ),
    );

void main() {
  testWidgets('long words beside a short figure stay on one line',
      (WidgetTester tester) async {
    await showPart(tester, _line('what is left of the', '1234'));

    expect(tester.getSize(find.text('what is left of the')).height, 10);
    expect(tester.getSize(find.text('1234')).width, 40);
  });

  testWidgets('a long figure beside a short word stays on one line too',
      (WidgetTester tester) async {
    await showPart(tester, _line('Name', '1234567890123456789'));

    expect(tester.getSize(find.text('1234567890123456789')).height, 10);
  });

  testWidgets('two long ones have half of the line each',
      (WidgetTester tester) async {
    await showPart(
        tester, _line('a b c d e f g h i j k l', 'm n o p q r s t u v w x'));

    for (final String text in <String>[
      'a b c d e f g h i j k l',
      'm n o p q r s t u v w x'
    ]) {
      expect(tester.getSize(find.text(text)).width, lessThanOrEqualTo(144));
      expect(tester.getSize(find.text(text)).height, 20);
    }
  });

  testWidgets('words and a larger figure stand on one line of writing',
      (WidgetTester tester) async {
    await showPart(tester, _line('Name', '12', heightOfFigure: 30));

    double lineOf(String text) {
      final RenderBox box = tester.renderObject(find.text(text));
      return box.localToGlobal(Offset.zero).dy +
          box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
    }

    expect(lineOf('Name'), closeTo(lineOf('12'), .01));
  });

  testWidgets('in Arabic the words begin at the right',
      (WidgetTester tester) async {
    await showPart(tester, _line('Name', '12'), language: 'ar');

    final Rect line = tester.getRect(find.byType(LavkooFairLineWidget));
    expect(tester.getRect(find.text('Name')).right, line.right);
    expect(tester.getRect(find.text('12')).left, line.left);
  });

  testWidgets('a fact can be measured by what is around it, and pressed',
      (WidgetTester tester) async {
    int pressed = 0;
    await showPart(
        tester,
        IntrinsicHeight(
          child: LavkooFactWidget(
              name: 'Paid',
              valueWidget: IconButton(
                  onPressed: () => pressed++, icon: const Icon(Icons.add))),
        ));
    await tester.tap(find.byType(IconButton));

    expect(pressed, 1);
    expect(tester.takeException(), isNull);
  });
}
