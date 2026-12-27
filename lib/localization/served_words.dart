import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The words the server's settings send in one language only: a language of the product form and a unit of sale. What the app has no
/// word for is written as it came.
abstract final class ServedWords {
  static String ofLanguage(String name, BuildContext context) =>
      _of(name.trim().toLowerCase(), context) ?? name;

  static String ofUnit(String unit, BuildContext context) =>
      _of('unit_of_sale_${unit.trim().toLowerCase()}', context) ?? unit;

  static String? _of(String key, BuildContext context) {
    final String? word = getTranslated(key, context);

    return word == null || word.isEmpty || word == key ? null : word;
  }
}
