import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/services/restock_service_interface.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/restock_calender_widget.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';

import 'support/a_page_with_words.dart';

class _Restock implements RestockServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'a date holds no English word, no hyphen and no Latin comma in Arabic',
      (WidgetTester tester) async {
    late BuildContext page;
    await openWithWords(tester, Builder(builder: (BuildContext context) {
      page = context;
      return const SizedBox();
    }));
    final DateTime moment = DateTime(2026, 12, 26, 15, 5);
    final String iso = moment.toIso8601String();

    for (final String written in <String>[
      DateConverter.isoStringToLocalDateAndTime(iso),
      DateConverter.localDateToIsoStringAMPMOrder(moment),
      DateConverter.localDateToIsoStringAMPM(moment),
      DateConverter.localDateToIsoStringDate(moment),
      DateConverter.convertStringTimeToDate(moment),
      DateConverter.convertStringTimeToDateChatting(moment),
      DateConverter.formatTimeDateShort(moment),
      DateConverter.formatDateWithCommaAnd24Hour(moment),
      DateConverter.dateStringMonthYear(moment),
      DateConverter.dateTimeStringToMonthAndTime(iso),
      DayNames.ofTheServer(page, 'Dec'),
      DayNames.ofTheServer(page, '7 Dec'),
      DayNames.ofTheServer(page, 'Saturday'),
    ]) {
      expect(written, isNot(matches(RegExp('[A-Za-z,-]'))), reason: written);
    }
    expect(DayNames.ofTheServer(page, '7 Dec'), '7 ديسمبر');
    expect(DayNames.ofTheServer(page, 'Saturday'), 'السبت');
    expect(DayNames.ofTheServer(page, '15:00'), '15:00');
  });

  testWidgets('the plus of a dial code stands before its digits in Arabic',
      (WidgetTester tester) async {
    await openWithWords(
        tester,
        const Scaffold(
            body: CodePickerWidget(
                initialSelection: 'SA',
                favorite: <String>['SA'],
                showFlag: false)));

    expect(tester.widget<Text>(find.text('+966')).textDirection,
        TextDirection.ltr);

    await tester.tap(find.text('+966'));
    await tester.pumpAndSettle();

    expect(find.textContaining('\u2066+966\u2069'), findsWidgets);
  });

  testWidgets('the restock calendar opens with no days of its own choosing',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold(body: RestockCalenderWidget()),
        providers: <ChangeNotifierProvider<dynamic>>[
          ChangeNotifierProvider<RestockController>(
              create: (_) =>
                  RestockController(restockServiceInterface: _Restock())),
        ]);

    expect(
        tester
            .widget<SfDateRangePicker>(find.byType(SfDateRangePicker))
            .initialSelectedRange,
        isNull);

    await tester.tap(find.text('حسنًا'));
    await tester.pump();

    expect(find.text('اختر التاريخ'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
