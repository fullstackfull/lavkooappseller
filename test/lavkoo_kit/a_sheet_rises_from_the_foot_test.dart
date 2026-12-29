import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_shell.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

import '../support/a_part_of_the_kit.dart';

void main() {
  final Finder sheet = find.byType(LavkooSheetShell);

  Future<void> openOver(WidgetTester tester,
      {required int lines,
      bool isStill = false,
      Brightness brightness = Brightness.dark,
      bool isFromTheStage = false}) async {
    final Widget button = Builder(
      builder: (BuildContext context) => TextButton(
        onPressed: () => showLavkooSheet<void>(
          context,
          (BuildContext context) => LavkooSheetWidget(
            title: 'What was sold',
            actions: <Widget>[
              TextButton(onPressed: () {}, child: const Text('Save')),
            ],
            child: Column(children: <Widget>[
              for (int line = 0; line < lines; line++)
                SizedBox(height: 48, child: Text('Line $line')),
            ]),
          ),
        ),
        child: const Text('Open'),
      ),
    );
    await showPart(
        tester, isFromTheStage ? LavkooStageWidget(child: button) : button,
        isStill: isStill, brightness: brightness);
    await tester.tap(find.text('Open'));
    await tester.pump();
  }

  testWidgets('is as high as what is in it, and lies inside the screen',
      (WidgetTester tester) async {
    await openOver(tester, lines: 3);
    await tester.pumpAndSettle();

    final Rect glass = tester.getRect(find.byType(LavkooSheetWidget));
    expect(glass.left, LavkooSheetShell.inset);
    expect(glass.right, 390 - LavkooSheetShell.inset);
    expect(glass.bottom, 844 - LavkooSheetShell.inset);
    expect(glass.height, lessThan(844 * .5));
  });

  testWidgets(
      'a long one opens at two thirds, rises when it is read, and keeps its button in sight',
      (WidgetTester tester) async {
    await openOver(tester, lines: 40);
    await tester.pumpAndSettle();
    final double first = tester.getSize(find.byType(LavkooSheetWidget)).height;
    expect(first, closeTo(844 * .66, 2));
    expect(tester.getRect(find.text('Save')).bottom, lessThan(844));

    await tester.drag(find.text('Line 3'), const Offset(0, -160));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(LavkooSheetWidget)).height,
        greaterThan(first + 100));
    expect(tester.getRect(find.text('Save')).bottom, lessThan(844));
  });

  testWidgets('goes away when it is pulled down', (WidgetTester tester) async {
    await openOver(tester, lines: 3);
    await tester.pumpAndSettle();

    await tester.fling(find.text('What was sold'), const Offset(0, 260), 1200);
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
  });

  testWidgets('is there at once where the phone asks for less movement',
      (WidgetTester tester) async {
    await openOver(tester, lines: 3, isStill: true);
    await tester.pump();

    expect(tester.getRect(find.byType(LavkooSheetWidget)).bottom,
        844 - LavkooSheetShell.inset);
  });

  testWidgets('wears the light of the day when it is opened from the stage',
      (WidgetTester tester) async {
    await openOver(tester,
        lines: 1, brightness: Brightness.light, isFromTheStage: true);
    await tester.pumpAndSettle();

    expect(LavkooPalette.of(tester.element(find.text('Open'))).text,
        LavkooPalette.dark.text,
        reason: 'the stage wears the night by day as well');
    expect(LavkooPalette.of(tester.element(find.text('Line 0'))).text,
        LavkooPalette.light.text);
  });
}
