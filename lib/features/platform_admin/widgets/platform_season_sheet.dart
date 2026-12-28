import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The weeks of a campaign on the calendar, with a ribbon laid across its days. What is longer than the sheet runs on
/// past its foot.
class PlatformSeasonSheet extends StatelessWidget {
  const PlatformSeasonSheet(
      {super.key,
      required this.from,
      required this.until,
      this.isQuiet = true});

  final DateTime from;
  final DateTime until;

  /// Whether it is only planned: its ribbon is then woven and does not shine.
  final bool isQuiet;

  static const int _most = 6;
  static const int _week = DateTime.daysPerWeek;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime start = DateUtils.dateOnly(from);
    final DateTime end = DateUtils.dateOnly(until);
    final int firstOfWeek =
        MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final int before = (start.weekday - firstOfWeek) % _week;
    final DateTime monday = DateUtils.addDaysToDate(start, -before);
    final int length = DateUtils.dateOnly(end).difference(monday).inDays + 1;
    final int weeks = (length / _week).ceil().clamp(1, _most);
    final List<String> names = MaterialLocalizations.of(context).narrowWeekdays;

    return Semantics(
      label: DayNames.range(context, start, end),
      excludeSemantics: true,
      child: Column(children: <Widget>[
        Row(children: <Widget>[
          for (int day = 0; day < _week; day++)
            Expanded(
              child: Text(names[(firstOfWeek + day) % _week],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style:
                      LavkooType.words(12, FontWeight.w600, palette.mutedText)),
            ),
        ]),
        const SizedBox(height: 4),
        for (int week = 0; week < weeks; week++)
          Row(children: <Widget>[
            for (int day = 0; day < _week; day++)
              Expanded(
                child: _Day(
                  day: DateUtils.addDaysToDate(monday, week * _week + day),
                  start: start,
                  end: end,
                  isQuiet: isQuiet,
                ),
              ),
          ]),
      ]),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(
      {required this.day,
      required this.start,
      required this.end,
      required this.isQuiet});

  final DateTime day;
  final DateTime start;
  final DateTime end;
  final bool isQuiet;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isIn = !day.isBefore(start) && !day.isAfter(end);
    final bool isFirst = day == start;
    final bool isLast = day == end;
    const Radius round = Radius.circular(13);

    return Container(
      height: 27,
      margin: EdgeInsetsDirectional.only(
          top: 2, bottom: 2, start: isFirst ? 3 : 0, end: isLast ? 3 : 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isIn ? palette.badge.withValues(alpha: isQuiet ? .28 : 1) : null,
        borderRadius: BorderRadiusDirectional.horizontal(
            start: isFirst ? round : Radius.zero,
            end: isLast ? round : Radius.zero),
      ),
      child: Text('${day.day}',
          textScaler:
              MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
          style: LavkooType.figure(13,
              weight: isFirst || isLast ? 700 : 450,
              color: isIn
                  ? isQuiet
                      ? palette.text
                      : palette.onBadge
                  : palette.mutedText)),
    );
  }
}
