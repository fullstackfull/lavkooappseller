import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Things that are counted in a sentence: "17 orders". A language may have one word for one of them,
/// another for two, for a few and for many.
enum Counted {
  days('days_one', 'days_two', 'days_few', 'days_many', 'days_other'),
  hours('hours_one', 'hours_two', 'hours_few', 'hours_many', 'hours_other'),
  orders(
      'orders_one', 'orders_two', 'orders_few', 'orders_many', 'orders_other'),
  orderLines('order_lines_one', 'order_lines_two', 'order_lines_few',
      'order_lines_many', 'order_lines_other'),
  refunds('refunds_one', 'refunds_two', 'refunds_few', 'refunds_many',
      'refunds_other'),
  returns('returns_one', 'returns_two', 'returns_few', 'returns_many',
      'returns_other'),
  products('products_one', 'products_two', 'products_few', 'products_many',
      'products_other'),
  pieces(
      'pieces_one', 'pieces_two', 'pieces_few', 'pieces_many', 'pieces_other'),
  reviews('reviews_one', 'reviews_two', 'reviews_few', 'reviews_many',
      'reviews_other'),
  choices('choices_one', 'choices_two', 'choices_few', 'choices_many',
      'choices_other'),
  minutesAgo('minutes_ago_one', 'minutes_ago_two', 'minutes_ago_few',
      'minutes_ago_many', 'minutes_ago_other'),
  hoursAgo('hours_ago_one', 'hours_ago_two', 'hours_ago_few', 'hours_ago_many',
      'hours_ago_other'),
  daysAgo('days_ago_one', 'days_ago_two', 'days_ago_few', 'days_ago_many',
      'days_ago_other');

  const Counted(this._one, this._two, this._few, this._many, this._other);

  final String _one;
  final String _two;
  final String _few;
  final String _many;
  final String _other;

  String inWords(BuildContext context, int count) => getTranslated(
          Intl.plural(count,
              locale: Localizations.localeOf(context).languageCode,
              one: _one,
              two: _two,
              few: _few,
              many: _many,
              other: _other),
          context)!
      .replaceFirst('{count}', count.grouped);
}

/// A count as it is read: its thousands set apart, in the digits of the whole app.
extension Grouped on int {
  String get grouped => NumberFormat.decimalPattern('en').format(this);
}
