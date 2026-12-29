import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The name of a field of a way of being paid, which the platform wrote: translated where there is a
/// word for it.
String nameOfField(String field, BuildContext context) {
  final String? word = getTranslated(field, context);

  return word == null || word == field ? formatField(field) : word;
}

/// The name of a way of being paid, which the platform wrote. A name of its own, such as a wallet's, stays as it is.
String nameOfWay(String way, BuildContext context) {
  final String key = way.trim().toLowerCase().replaceAll(' ', '_');
  final String? word = getTranslated(key, context);

  return word == null || word == key ? way : word;
}

/// "account_number" as "Account number".
String formatField(String input) {
  final String words =
      input.split('_').where((String w) => w.isNotEmpty).join(' ');

  return words.isEmpty ? '' : words[0].toUpperCase() + words.substring(1);
}
