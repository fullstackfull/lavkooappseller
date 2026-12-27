import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Several small texts as one sentence for whoever hears the page, with the comma of its language.
String lavkooSpoken(Iterable<String?> parts) => parts
    .where((String? part) => part != null && part.isNotEmpty)
    .join(LavkooType.languageCode == 'ar' ? '، ' : ', ');
