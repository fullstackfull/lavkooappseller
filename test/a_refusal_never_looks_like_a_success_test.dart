import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_toast.dart';

/// "Choose the market" and every other refusal that named no kind of its own came with the green mark of a success.
void main() {
  Future<SnackBarType> shown(
      WidgetTester tester, void Function(BuildContext context) show) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          body: Builder(
              builder: (BuildContext context) => TextButton(
                  onPressed: () => show(context), child: const Text('show')))),
    ));
    await tester.tap(find.text('show'));
    await tester.pump();

    return tester.widget<CustomToast>(find.byType(CustomToast)).sanckBarType;
  }

  testWidgets('a message is a refusal unless it says otherwise',
      (WidgetTester tester) async {
    expect(
        await shown(tester,
            (BuildContext context) => showCustomSnackBarWidget('no', context)),
        SnackBarType.error);
  });

  testWidgets('a message that is no error is a success',
      (WidgetTester tester) async {
    expect(
        await shown(
            tester,
            (BuildContext context) =>
                showCustomSnackBarWidget('yes', context, isError: false)),
        SnackBarType.success);
  });

  testWidgets('a message that names its kind keeps it',
      (WidgetTester tester) async {
    expect(
        await shown(
            tester,
            (BuildContext context) => showCustomSnackBarWidget(
                'careful', context,
                sanckBarType: SnackBarType.warning)),
        SnackBarType.warning);
  });
}
