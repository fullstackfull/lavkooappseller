import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';

/// The language the fields below are written in. A shop of one language needs no choice.
class LanguageOfTheWordsWidget extends StatelessWidget {
  const LanguageOfTheWordsWidget(
      {super.key,
      required this.languages,
      required this.chosen,
      required this.onChosen});

  final List<OwnLanguage> languages;
  final OwnLanguage chosen;
  final ValueChanged<OwnLanguage> onChosen;

  static const int _besideEachOther = 3;

  @override
  Widget build(BuildContext context) {
    if (languages.length < 2) return const SizedBox.shrink();
    final Map<OwnLanguage, String> names = <OwnLanguage, String>{
      for (final OwnLanguage language in languages) language: language.name
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: languages.length > _besideEachOther
          ? LavkooChoicesWidget<OwnLanguage>(
              choices: names,
              chosen: chosen,
              onChosen: onChosen,
              padding: EdgeInsets.zero,
              clipBehavior: Clip.none)
          : LavkooSegmentsWidget<OwnLanguage>(
              segments: names, chosen: chosen, onChosen: onChosen),
    );
  }
}
