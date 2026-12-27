import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_toast.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/messages_above_all_widget.dart';

void main() {
  testWidgets(
      'the button at the foot of a page can be pressed while a message is read',
      (WidgetTester tester) async {
    int pressed = 0;
    late BuildContext page;
    await tester.pumpWidget(MaterialApp(
      builder: (_, Widget? child) => MessagesAboveAllWidget(child: child!),
      home: Scaffold(
        body: Builder(builder: (BuildContext context) {
          page = context;
          return const SizedBox.expand();
        }),
        bottomNavigationBar: SizedBox(
            height: 76,
            child: TextButton(
                onPressed: () => pressed++, child: const Text('send'))),
      ),
    ));
    showCustomSnackBarWidget('a reason of before', page);
    await tester.pump(const Duration(milliseconds: 300));
    showCustomSnackBarWidget('refused', page);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('a reason of before'), findsNothing,
        reason: 'the last message is the one that is read');
    expect(find.text('refused'), findsOneWidget);

    await tester.tap(find.text('send'));
    expect(pressed, 1);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'a message about a sheet is drawn over the sheet, and over the keyboard',
      (WidgetTester tester) async {
    late BuildContext ofTheSheet;
    await tester.pumpWidget(MaterialApp(
      builder: (_, Widget? child) => MessagesAboveAllWidget(child: child!),
      home: Scaffold(
        body: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (BuildContext context) {
                ofTheSheet = context;
                return const SizedBox(height: 500, width: double.infinity);
              },
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    showCustomSnackBarWidget('a name is required', ofTheSheet);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final Finder message = find.text('a name is required');
    final HitTestResult touched =
        tester.hitTestOnBinding(tester.getCenter(message));
    expect(
        touched.path
            .map((HitTestEntry entry) => entry.target)
            .whereType<RenderParagraph>()
            .firstOrNull
            ?.text
            .toPlainText(),
        'a name is required',
        reason: 'nothing lies over the words');
    expect(find.descendant(of: find.byType(CustomToast), matching: message),
        findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    showCustomSnackBarWidget('a name is required', ofTheSheet);
    await tester.pumpAndSettle();
    expect(
        tester.getBottomLeft(message).dy,
        lessThan(
            tester.view.physicalSize.height / tester.view.devicePixelRatio -
                300));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
