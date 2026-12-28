import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Dates the way they are said in the language of the page: "23 December 2026", "today", "3:40 PM".
/// Every one of them takes what the server sent as it is and answers nothing for what is not a date.
abstract final class DayNames {
  static DateTime? _read(Object? moment) => moment is DateTime
      ? moment.toLocal()
      : DateTime.tryParse('${moment ?? ''}')?.toLocal();

  /// English under the name by which its words are at hand before the languages of the app have been read.
  static String _language(BuildContext context) {
    final String language = Localizations.localeOf(context).languageCode;
    return language == 'en' ? 'en_US' : language;
  }

  static String day(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    return read == null
        ? ''
        : DateFormat('d MMMM yyyy', _language(context)).format(read);
  }

  /// The day by its name and its date, for the head of a page and for a day of a chart.
  static String named(BuildContext context, DateTime day) =>
      DateFormat('EEEE d MMMM', _language(context)).format(day);

  static String weekday(BuildContext context, DateTime day) =>
      DateFormat('EEEE', _language(context)).format(day);

  static String month(BuildContext context, DateTime day) =>
      DateFormat.yMMMM(_language(context)).format(day);

  static String hour(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    return read == null ? '' : DateFormat.jm(_language(context)).format(read);
  }

  static String dayAndHour(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    return read == null
        ? ''
        : '${DateFormat('d MMM yyyy', _language(context)).format(read)}'
            '${_language(context) == 'ar' ? '،' : ','} ${hour(context, read)}';
  }

  /// How many days lie between two dates, also where one of them has an hour less or more than a day.
  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays;

  static DateTime? dateOnly(Object? moment) {
    final DateTime? read = _read(moment);
    return read == null ? null : DateUtils.dateOnly(read);
  }

  /// Today, yesterday, or the day by its name: what a list that goes by day writes over each of them.
  static String near(BuildContext context, DateTime day) {
    final int daysAgo = daysBetween(day, DateTime.now());
    if (daysAgo == 0) return getTranslated('today', context) ?? '';
    if (daysAgo == 1) return getTranslated('yesterday', context) ?? '';
    return DateFormat(
            daysAgo < 300 ? 'EEEE d MMMM' : 'd MMMM yyyy', _language(context))
        .format(day);
  }

  /// The least that says when: the hour of today, yesterday, the day of the week, then the date.
  static String moment(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    if (read == null) return '';
    final int daysAgo = daysBetween(read, DateTime.now());
    if (daysAgo <= 0) return hour(context, read);
    if (daysAgo == 1) return getTranslated('yesterday', context) ?? '';
    return DateFormat(
            daysAgo < 7
                ? 'EEEE'
                : daysAgo < 300
                    ? 'd MMMM'
                    : 'd MMM yyyy',
            _language(context))
        .format(read);
  }

  /// How long something takes or has taken: hours, days and hours, and whole days once a week is full.
  static String span(BuildContext context, double hours) {
    final int whole = hours.abs().round();
    final int days = whole ~/ 24;
    if (days == 0) return Counted.hours.inWords(context, whole);

    final String inDays = Counted.days.inWords(context, days);
    if (days >= 7 || whole % 24 == 0) return inDays;
    return getTranslated('days_and_hours', context)!
        .replaceFirst('{days}', inDays)
        .replaceFirst(
            '{hours}', Counted.hours.inWords(context, whole % 24));
  }

  /// How long ago, for what waits: minutes, hours, days, and the date once a week has gone by.
  static String ago(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    if (read == null) return '';
    final Duration passed = DateTime.now().difference(read);
    if (passed.inMinutes < 1) return getTranslated('just_now', context) ?? '';
    if (passed.inHours < 1) {
      return Counted.minutesAgo.inWords(context, passed.inMinutes);
    }
    if (passed.inDays < 1) {
      return Counted.hoursAgo.inWords(context, passed.inHours);
    }
    return passed.inDays < 7
        ? Counted.daysAgo.inWords(context, passed.inDays)
        : DayNames.moment(context, read);
  }

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];

  /// A place on the calendar the server named in English ("Dec", "7 Dec", "Monday"), in the language of the page.
  static String ofTheServer(BuildContext context, String name) =>
      name.split(' ').map((String word) {
        if (_months.contains(word)) {
          return DateFormat('MMM', _language(context))
              .format(DateTime(2024, _months.indexOf(word) + 1));
        }
        if (_weekdays.contains(word)) {
          return DateFormat('EEEE', _language(context))
              .format(DateTime(2024, 1, _weekdays.indexOf(word) + 1));
        }
        return word;
      }).join(' ');

  /// From one day to another; the month and the year are said once where both have the same.
  static String range(BuildContext context, DateTime from, DateTime to) {
    final String first = from.year != to.year
        ? 'd MMM yyyy'
        : from.month != to.month
            ? 'd MMM'
            : 'd';
    return '${DateFormat(first, _language(context)).format(from)} – '
        '${DateFormat('d MMM yyyy', _language(context)).format(to)}';
  }
}
