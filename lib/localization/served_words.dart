import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The words the server sends in one language only: a language of the product form, a unit of sale, a shade, a kind of account.
/// What the app has no word for is written as it came.
abstract final class ServedWords {
  static String ofLanguage(String name, BuildContext context) =>
      _of(name.trim().toLowerCase(), context) ?? name;

  static String ofUnit(String unit, BuildContext context) =>
      _of('unit_of_sale_${unit.trim().toLowerCase()}', context) ?? unit;

  /// A shade, as the list of colours of the platform calls it.
  static String ofShade(String shade, BuildContext context) =>
      _of('shade_${shade.trim().toLowerCase().replaceAll(' ', '_')}',
          context) ??
      shade;

  /// The kind of a product that was taken: its shade and its size with a line between them, as the server writes them.
  static String ofKind(String kind, BuildContext context) =>
      kind.split('-').map((String part) => ofShade(part, context)).join('-');

  /// Who did something, where the server names the kind of account and not a person.
  static String? ofActor(String? name, BuildContext context) =>
      switch (name?.trim().toLowerCase()) {
        final String kind when _accounts.contains(kind) => _of(kind, context),
        _ => name,
      };

  static const Set<String> _accounts = <String>{'owner', 'system'};

  static String? _of(String key, BuildContext context) {
    final String? word = getTranslated(key, context);

    return word == null || word.isEmpty || word == key ? null : word;
  }
}
