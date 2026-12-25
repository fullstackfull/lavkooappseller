import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Dates the way they are said in the language of the page: "23 December 2026", "today", "3:40 PM".
/// Every one of them takes what the server sent as it is and answers nothing for what is not a date.
abstract final class DayNames {
  static DateTime? _read(Object? moment) => moment is DateTime
      ? moment.toLocal()
      : DateTime.tryParse('${moment ?? ''}')?.toLocal();

  static String _language(BuildContext context) =>
      Localizations.localeOf(context).languageCode;

  static String day(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    return read == null
        ? ''
        : DateFormat('d MMMM yyyy', _language(context)).format(read);
  }

  static String hour(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    return read == null ? '' : DateFormat.jm(_language(context)).format(read);
  }

  static String dayAndHour(BuildContext context, Object? moment) {
    final DateTime? read = _read(moment);
    return read == null
        ? ''
        : '${DateFormat('d MMM yyyy', _language(context)).format(read)} · ${hour(context, read)}';
  }

  static DateTime? dateOnly(Object? moment) {
    final DateTime? read = _read(moment);
    return read == null ? null : DateUtils.dateOnly(read);
  }

  /// Today, yesterday, or the day by its name: what a list that goes by day writes over each of them.
  static String near(BuildContext context, DateTime day) {
    final int daysAgo =
        DateUtils.dateOnly(DateTime.now()).difference(day).inDays;
    if (daysAgo == 0) return getTranslated('today', context) ?? '';
    if (daysAgo == 1) return getTranslated('yesterday', context) ?? '';
    return DateFormat(
            daysAgo < 300 ? 'EEEE d MMMM' : 'd MMMM yyyy', _language(context))
        .format(day);
  }

  static String range(BuildContext context, DateTime from, DateTime to) {
    final DateFormat format = DateFormat('d MMM yyyy', _language(context));
    return '${format.format(from)} – ${format.format(to)}';
  }
}
