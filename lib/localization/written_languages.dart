import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The languages a shop writes in, by the codes its server uses for them.
abstract final class WrittenLanguages {
  /// Codes of this platform that are not the codes of their language: Arabic is also kept under the country it is written for.
  static const Set<String> _alsoArabic = <String>{'sa', 'ae', 'sy'};
  static const String _kurdish = 'ks';

  static String name(BuildContext context, String locale) =>
      switch (locale.toLowerCase()) {
        'en' => getTranslated('english', context)!,
        'ar' || 'sa' || 'ae' || 'sy' => getTranslated('arabic', context)!,
        _ => locale.toUpperCase(),
      };

  static TextDirection directionOf(String locale) {
    final String code = locale.toLowerCase();

    return _alsoArabic.contains(code) ||
            code == _kurdish ||
            intl.Bidi.isRtlLanguage(code)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }
}
