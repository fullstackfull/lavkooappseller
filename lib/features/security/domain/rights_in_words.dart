import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What somebody may do, in one line: a kind of work whose every right they hold by its name alone, any
/// other right by its own.
String rightsInWords(BuildContext context, Iterable<String> held,
    Map<String, List<String>> kinds) {
  final Set<String> left = held.toSet();
  final List<String> words = <String>[];

  for (final MapEntry<String, List<String>> kind in kinds.entries) {
    final bool isWhole =
        kind.value.length > 1 && kind.value.every(left.contains);
    if (!isWhole) continue;
    left.removeAll(kind.value);
    words.add(kind.key);
  }

  return listed(
      context,
      <String>[...words, ...left]
          .map((String word) => getTranslated(word, context)));
}
