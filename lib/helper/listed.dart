import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';

/// Several facts in one line, with the comma of the language they are read in. A fact that is not known is left out, and one
/// written in letters of the other direction stands apart, so that it does not pull its neighbours out of their order.
String listed(BuildContext context, Iterable<String?> facts) {
  final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
  final RegExp otherWay = RegExp(isArabic ? '[A-Za-z]' : r'[\u0600-\u06FF]');

  return facts.nonNulls
      .where((String fact) => fact.trim().isNotEmpty)
      .map((String fact) => otherWay.hasMatch(fact) ? lavkooApart(fact) : fact)
      .join(isArabic ? '، ' : ', ');
}
