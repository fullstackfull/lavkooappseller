import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_calendar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wheel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks for one day between [first] and [last]. Answers nothing when the sheet is only closed.
Future<DateTime?> pickLavkooDay(
  BuildContext context, {
  required DateTime first,
  required DateTime last,
  DateTime? day,
  String? title,
}) async {
  final DateTimeRange? chosen = await showLavkooSheet<DateTimeRange>(
    context,
    (_) => _DaysSheet(
        first: DateUtils.dateOnly(first),
        last: DateUtils.dateOnly(last),
        from: day == null ? null : DateUtils.dateOnly(day),
        title: title,
        isSpan: false),
  );
  return chosen?.start;
}

/// Asks for a span of days between [first] and [last]; one day alone is a span as well.
Future<DateTimeRange?> pickLavkooDays(
  BuildContext context, {
  required DateTime first,
  required DateTime last,
  DateTime? from,
  DateTime? to,
  String? title,
}) =>
    showLavkooSheet<DateTimeRange>(
      context,
      (_) => _DaysSheet(
          first: DateUtils.dateOnly(first),
          last: DateUtils.dateOnly(last),
          from: from == null ? null : DateUtils.dateOnly(from),
          to: to == null ? null : DateUtils.dateOnly(to),
          title: title,
          isSpan: true),
    );

/// Asks for an hour of the day.
Future<TimeOfDay?> pickLavkooHour(
  BuildContext context, {
  TimeOfDay? hour,
  String? title,
}) =>
    showLavkooSheet<TimeOfDay>(context,
        (_) => _HourSheet(hour: hour ?? TimeOfDay.now(), title: title));

class _DaysSheet extends StatefulWidget {
  const _DaysSheet({
    required this.first,
    required this.last,
    required this.isSpan,
    this.from,
    this.to,
    this.title,
  });

  final DateTime first;
  final DateTime last;
  final DateTime? from;
  final DateTime? to;
  final String? title;
  final bool isSpan;

  @override
  State<_DaysSheet> createState() => _DaysSheetState();
}

class _DaysSheetState extends State<_DaysSheet> {
  late DateTime? _from = _within(widget.from);
  late DateTime? _to = widget.isSpan ? _within(widget.to) : null;

  bool _isWithin(DateTime day) =>
      !day.isBefore(widget.first) && !day.isAfter(widget.last);

  DateTime? _within(DateTime? day) =>
      day != null && _isWithin(day) ? day : null;

  /// The spans that are asked for most, where they lie between the two ends.
  Map<DateTimeRange, String> _nearSpans(BuildContext context) {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    DateTime back(int days) =>
        DateTime(today.year, today.month, today.day - days);
    String words(String key) => getTranslated(key, context)!;

    return <DateTimeRange, String>{
      DateTimeRange(start: today, end: today): words('today'),
      DateTimeRange(start: back(1), end: back(1)): words('yesterday'),
      DateTimeRange(start: back(6), end: today): words('last_seven_days'),
      DateTimeRange(start: back(29), end: today): words('last_thirty_days'),
      if (today.day > 1)
        DateTimeRange(start: DateTime(today.year, today.month), end: today):
            words('this_month'),
    }..removeWhere((DateTimeRange span, _) =>
        !_isWithin(span.start) || !_isWithin(span.end));
  }

  void _choose(DateTime from, DateTime? to) => setState(() {
        _from = from;
        _to = to;
      });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? from = _from;
    final DateTime? to = _to;
    final Map<DateTimeRange, String> near =
        widget.isSpan ? _nearSpans(context) : const <DateTimeRange, String>{};

    return LavkooSheetWidget(
      title: widget.title ??
          getTranslated(widget.isSpan ? 'which_days' : 'which_day', context)!,
      actions: <Widget>[
        CustomButtonWidget(
          btnTxt: getTranslated('select', context),
          onTap: from == null
              ? null
              : () => Navigator.pop(
                  context, DateTimeRange(start: from, end: to ?? from)),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            from == null
                ? getTranslated(
                    widget.isSpan ? 'choose_the_first_day' : 'select_date',
                    context)!
                : to == null || DateUtils.isSameDay(from, to)
                    ? DayNames.named(context, from)
                    : DayNames.range(context, from, to),
            style: LavkooType.words(21, FontWeight.w800,
                from == null ? palette.mutedText : palette.text),
          ),
          if (widget.isSpan)
            Text(
              from == null
                  ? ' '
                  : to == null
                      ? getTranslated('choose_the_last_day_or_keep', context)!
                      : Counted.days
                          .inWords(context, DayNames.daysBetween(from, to) + 1),
              style: LavkooType.note.copyWith(color: palette.secondText),
            ),
          if (near.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            LavkooChoicesWidget<DateTimeRange>(
              choices: near,
              chosen: from == null || to == null
                  ? null
                  : DateTimeRange(start: from, end: to),
              onChosen: (DateTimeRange span) => _choose(span.start, span.end),
              padding: EdgeInsets.zero,
              clipBehavior: Clip.none,
            ),
          ],
          const SizedBox(height: 8),
          LavkooCalendarWidget(
            first: widget.first,
            last: widget.last,
            from: from,
            to: to,
            isSpan: widget.isSpan,
            onChosen: _choose,
          ),
        ],
      ),
    );
  }
}

class _HourSheet extends StatefulWidget {
  const _HourSheet({required this.hour, this.title});

  final TimeOfDay hour;
  final String? title;

  @override
  State<_HourSheet> createState() => _HourSheetState();
}

class _HourSheetState extends State<_HourSheet> {
  late DayPeriod _half = widget.hour.period;
  late int _hour = widget.hour.hour % 12;
  late int _minute = widget.hour.minute;

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations words = MaterialLocalizations.of(context);

    return LavkooSheetWidget(
      title: widget.title ?? getTranslated('which_hour', context)!,
      actions: <Widget>[
        CustomButtonWidget(
          btnTxt: getTranslated('select', context),
          onTap: () => Navigator.pop(
              context,
              TimeOfDay(
                  hour: _hour + (_half == DayPeriod.pm ? 12 : 0),
                  minute: _minute)),
        ),
      ],
      child: Column(children: <Widget>[
        // An hour is read from the left in every language: 10:30.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(spacing: 10, children: <Widget>[
            Expanded(
              child: LavkooWheelWidget(
                label: getTranslated('hour', context)!,
                values: <String>[
                  for (int hour = 0; hour < 12; hour++)
                    '${hour == 0 ? 12 : hour}',
                ],
                chosen: _hour,
                isRound: true,
                onChosen: (int hour) => setState(() => _hour = hour),
              ),
            ),
            Text(':',
                style: LavkooType.figure(27,
                    color: LavkooPalette.of(context).mutedText)),
            Expanded(
              child: LavkooWheelWidget(
                label: getTranslated('minute', context)!,
                values: <String>[
                  for (int minute = 0; minute < 60; minute++)
                    '$minute'.padLeft(2, '0'),
                ],
                chosen: _minute,
                isRound: true,
                onChosen: (int minute) => setState(() => _minute = minute),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        LavkooSegmentsWidget<DayPeriod>(
          segments: <DayPeriod, String>{
            DayPeriod.am: words.anteMeridiemAbbreviation,
            DayPeriod.pm: words.postMeridiemAbbreviation,
          },
          chosen: _half,
          onChosen: (DayPeriod half) => setState(() => _half = half),
        ),
      ]),
    );
  }
}
