import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';

import '../support/a_part_of_the_kit.dart';

Widget _barWithTwoButtons(String name) => CustomAppBarWidget(
      title: name,
      isAction: true,
      isFilter: true,
      widget: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        LavkooRoundButtonWidget(
            icon: Icons.ios_share, label: 'Send', size: 44, onTap: () {}),
        LavkooRoundButtonWidget(
            icon: Icons.calendar_month, label: 'Days', size: 44, onTap: () {}),
      ]),
    );

/// A letter of the test engine is as wide as it is high, so how many stand on a line can be counted.
void main() {
  RenderParagraph nameOf(WidgetTester tester, String name) =>
      tester.renderObject<RenderParagraph>(find.text(name));

  testWidgets('a name that fits stands on one line',
      (WidgetTester tester) async {
    await showPart(tester, _barWithTwoButtons('Orders'), width: 360);

    expect(nameOf(tester, 'Orders').size.height, lessThan(30));
  });

  testWidgets('a longer one stands whole on two lines',
      (WidgetTester tester) async {
    await showPart(tester, _barWithTwoButtons('Tax of the month'), width: 360);

    final RenderParagraph name = nameOf(tester, 'Tax of the month');
    expect(name.didExceedMaxLines, isFalse);
    expect(name.size.height, greaterThan(30));
  });

  testWidgets('and still inside the bar in very large letters',
      (WidgetTester tester) async {
    await showPart(tester, _barWithTwoButtons('Tax of a day'),
        width: 360, textScale: 2);

    final RenderParagraph name = nameOf(tester, 'Tax of a day');
    expect(name.didExceedMaxLines, isFalse);
    expect(name.size.height, lessThanOrEqualTo(56));
  });
}
