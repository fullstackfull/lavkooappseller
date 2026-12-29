import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';

import 'support/a_page_with_words.dart';

void main() {
  late List<String> names;

  Future<void> open(WidgetTester tester) {
    names = <String>[];
    return openWithWords(
      tester,
      Scaffold(
        body: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) =>
              Column(children: <Widget>[
            ProductNamesFieldWidget(
              label: 'author',
              known: const <String>['Huda Writer'],
              names: names,
              onAdded: (String name) => setState(() => names.add(name)),
              onRemoved: (int at) => setState(() => names.removeAt(at)),
            ),
            const TextField(key: ValueKey<String>('next')),
          ]),
        ),
      ),
    );
  }

  testWidgets('a known name is added by choosing it',
      (WidgetTester tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'hu');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(LavkooChipWidget, 'Huda Writer'));
    await tester.pumpAndSettle();

    expect(names, <String>['Huda Writer']);
    expect(
        find.widgetWithText(LavkooChipWidget, 'Huda Writer'), findsOneWidget);
    expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty);
  });

  testWidgets('a name that was typed is not lost by going on',
      (WidgetTester tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, ' Sami ');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('next')));
    await tester.pumpAndSettle();

    expect(names, <String>['Sami']);
  });
}
