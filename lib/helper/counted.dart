import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Things that are counted in a sentence: "17 orders". A language may have one word for one of them,
/// another for two, for a few and for many.
enum Counted {
  days('days_one', 'days_two', 'days_few', 'days_many', 'days_other'),
  orders(
      'orders_one', 'orders_two', 'orders_few', 'orders_many', 'orders_other'),
  products('products_one', 'products_two', 'products_few', 'products_many',
      'products_other');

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
      .replaceFirst('{count}', '$count');
}
