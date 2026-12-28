import 'package:flutter/widgets.dart';

/// Several facts in one line, with the comma of the language they are read in. A fact that is not known is left out.
String listed(BuildContext context, Iterable<String?> facts) => facts.nonNulls
    .where((String fact) => fact.trim().isNotEmpty)
    .join(Localizations.localeOf(context).languageCode == 'ar' ? '، ' : ', ');
