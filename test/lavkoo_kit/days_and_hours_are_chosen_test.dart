import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_calendar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wheel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';

import '../support/a_page_with_words.dart';
import '../support/a_part_of_the_kit.dart';

void main() {
  final DateTime today = DateUtils.dateOnly(DateTime.now());

  LavkooCalendarWidget december({
    DateTime? from,
    DateTime? to,
    bool isSpan = true,
    void Function(DateTime, DateTime?)? onChosen,
  }) =>
      LavkooCalendarWidget(
        first: DateTime(2026, 12, 5),
        last: DateTime(2026, 12, 28),
        from: from,
        to: to,
        isSpan: isSpan,
        onChosen: onChosen ?? (_, __) {},
      );

  Future<T? Function()> ask<T>(WidgetTester tester,
      Future<T?> Function(BuildContext page) question) async {
    T? answer;
    await openWithWords(
        tester,
        Builder(
          builder: (BuildContext page) => TextButton(
            onPressed: () async => answer = await question(page),
            child: const Text('?'),
          ),
        ),
        locale: const Locale('en', 'US'));
    await tester.tap(find.text('?'));
    await tester.pumpAndSettle();
    return () => answer;
  }

  Future<void> tap(WidgetTester tester, String words) async {
    await tester.ensureVisible(find.text(words).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(words).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a span has a first day and then a last one, and each is felt',
      (WidgetTester tester) async {
    final List<String> felt = feltSince(tester);
    final List<(DateTime, DateTime?)> chosen = <(DateTime, DateTime?)>[];
    void keep(DateTime from, DateTime? to) => chosen.add((from, to));

    await showPart(tester, december(onChosen: keep));
    await tester.tap(find.text('9'));
    await showPart(
        tester, december(from: DateTime(2026, 12, 9), onChosen: keep));
    await tester.tap(find.text('22'));
    await tester.tap(find.text('6'));

    expect(chosen, <(DateTime, DateTime?)>[
      (DateTime(2026, 12, 9), null),
      (DateTime(2026, 12, 9), DateTime(2026, 12, 22)),
      (DateTime(2026, 12, 6), null),
    ]);
    expect(felt, hasLength(3));
  });

  testWidgets('a day outside the two ends cannot be chosen',
      (WidgetTester tester) async {
    int chosen = 0;
    await showPart(tester, december(onChosen: (_, __) => chosen++));

    await tester.tap(find.text('4'));
    await tester.tap(find.text('29'));
    expect(chosen, 0);
  });

  testWidgets('the ribbon is there at once where nothing may move',
      (WidgetTester tester) async {
    await showPart(tester, december(from: DateTime(2026, 12, 9)),
        isStill: true);
    await showPart(tester,
        december(from: DateTime(2026, 12, 9), to: DateTime(2026, 12, 22)),
        isStill: true);
    await tester.pump();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a screen reader is told each day by its name and which are lit',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    await showPart(
        tester, december(from: DateTime(2026, 12, 9), isSpan: false));

    final SemanticsNode ninth =
        tester.getSemantics(find.bySemanticsLabel('Wednesday 9 December'));
    expect(ninth.flagsCollection.isSelected, Tristate.isTrue);
    expect(ninth.flagsCollection.isButton, isTrue);
    expect(
        tester
            .getSemantics(find.bySemanticsLabel('Friday 4 December'))
            .flagsCollection
            .isEnabled,
        Tristate.isFalse);
    hearing.dispose();
  });

  testWidgets('the months are turned by the name of the month',
      (WidgetTester tester) async {
    await showPart(
        tester,
        LavkooCalendarWidget(
            first: DateTime(1950),
            last: DateTime(2101),
            from: DateTime(2026, 12, 9),
            onChosen: (_, __) {}));

    await tester.tap(find.text('December 2026'));
    await tester.pumpAndSettle();
    final Finder months = find.byType(LavkooWheelWidget).first;
    await tester.drag(months, const Offset(0, 52 * 3));
    await tester.pumpAndSettle();
    expect(find.text('September 2026'), findsOneWidget);
  });

  testWidgets(
      'a sheet asks for days, offers the near spans and gives them back',
      (WidgetTester tester) async {
    final DateTimeRange? Function() answer = await ask(
        tester,
        (BuildContext page) =>
            pickLavkooDays(page, first: DateTime(2020), last: today));

    await tap(tester, 'Select');
    expect(answer(), isNull, reason: 'nothing is chosen yet');
    expect(find.byType(LavkooCalendarWidget), findsOneWidget);

    await tap(tester, 'Last 7 days');
    expect(find.text('7 days'), findsOneWidget);
    await tap(tester, 'Select');
    expect(answer()!.end, today);
    expect(DayNames.daysBetween(answer()!.start, today), 6);
  });

  testWidgets('a sheet asks for one day, and opens for one that is over',
      (WidgetTester tester) async {
    final DateTime? Function() answer = await ask(
        tester,
        (BuildContext page) => pickLavkooDay(page,
            first: today,
            last: DateTime(today.year + 1),
            day: DateTime(2020, 1, 5)));

    expect(
        tester
            .widget<LavkooCalendarWidget>(find.byType(LavkooCalendarWidget))
            .from,
        isNull);
    await tap(tester, '${today.day}');
    await tap(tester, 'Select');
    expect(answer(), today);
  });

  testWidgets('an hour is turned to, and its half of the day is chosen',
      (WidgetTester tester) async {
    final TimeOfDay? Function() answer = await ask(
        tester,
        (BuildContext page) =>
            pickLavkooHour(page, hour: const TimeOfDay(hour: 10, minute: 30)));

    await tester.drag(
        find.byType(LavkooWheelWidget).last, const Offset(0, -52 * 2));
    await tester.pumpAndSettle();
    await tap(tester, 'PM');
    await tap(tester, 'Select');
    expect(answer(), const TimeOfDay(hour: 22, minute: 32));
  });

  testWidgets('a wheel is one slider for a screen reader',
      (WidgetTester tester) async {
    final SemanticsHandle hearing = tester.ensureSemantics();
    int hour = 0;
    await showPart(
        tester,
        LavkooWheelWidget(
            label: 'Hour',
            values: const <String>['12', '1', '2'],
            chosen: 0,
            onChosen: (int place) => hour = place));

    final SemanticsNode wheel =
        tester.getSemantics(find.bySemanticsLabel('Hour'));
    expect(wheel.value, '12');
    expect(wheel.increasedValue, '1');
    expect(wheel.decreasedValue, isEmpty);
    tester.semantics.increase(find.semantics.byLabel('Hour'));
    await tester.pumpAndSettle();
    expect(hour, 1);
    hearing.dispose();
  });

  test('days are counted by their dates and not by their hours', () {
    expect(
        DayNames.daysBetween(
            DateTime(2026, 4, 23, 23, 50), DateTime(2026, 4, 24, 0, 10)),
        1);
  });
}
