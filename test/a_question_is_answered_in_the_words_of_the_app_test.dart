import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';

void main() {
  testWidgets('a question of the app is answered with نعم and لا in Arabic',
      (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar', 'SA'),
      supportedLocales: const <Locale>[Locale('ar', 'SA')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalization.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: CustomConfirmationDialogWidget(
          title: 'x', description: 'y', onYesPressed: () {}),
    ));
    for (int turn = 0;
        turn < 100 &&
            find.byType(CustomConfirmationDialogWidget).evaluate().isEmpty;
        turn++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('نعم'), findsOneWidget);
    expect(find.text('لا'), findsOneWidget);
    expect(find.text('Yes'), findsNothing);
  });
}
