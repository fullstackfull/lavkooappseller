import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/widgets/rule_machine_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What a rule can watch, or what it can do: every possibility in its niche, two beside each other.
class RuleChoiceWidget extends StatelessWidget {
  const RuleChoiceWidget({
    super.key,
    required this.question,
    required this.options,
    required this.prefix,
    required this.chosen,
    required this.onChosen,
    this.fault,
  });

  /// The key of the question the choice answers.
  final String question;
  final List<String> options;

  /// Before the key of an option in the names of the words.
  final String prefix;
  final String? chosen;
  final ValueChanged<String> onChosen;
  final String? fault;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated(question, context)!,
              style: LavkooType.note.copyWith(color: palette.mutedText)),
          const SizedBox(height: 12),
          LavkooTwoInARowWidget(gap: 10, below: 10, children: <Widget>[
            for (final String option in options)
              _Option(
                name: option,
                words: getTranslated('$prefix$option', context) ?? option,
                isChosen: option == chosen,
                onTap: () => onChosen(option),
              ),
          ]),
          if (fault != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(fault!,
                  style: LavkooType.note.copyWith(color: palette.error)),
            ),
        ]);
  }
}

class _Option extends StatelessWidget {
  const _Option(
      {required this.name,
      required this.words,
      required this.isChosen,
      required this.onTap});

  final String name;
  final String words;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      selected: isChosen,
      inMutuallyExclusiveGroup: true,
      child: LavkooPressWidget(
        onTap: onTap,
        child: AnimatedContainer(
          duration: LavkooMotion.of(context).duration,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          constraints: const BoxConstraints(minHeight: 154),
          decoration: BoxDecoration(
            color: isChosen
                ? palette.surface
                : palette.surface.withValues(alpha: .45),
            borderRadius: BorderRadius.circular(LavkooShape.card),
            border: Border.all(
                color: isChosen ? palette.accent : palette.border,
                width: isChosen ? 2 : 1),
          ),
          child: Column(children: <Widget>[
            RuleNicheWidget(of: name),
            const SizedBox(height: 8),
            Text(words,
                textAlign: TextAlign.center,
                style: LavkooType.label.copyWith(
                    fontSize: 13.5,
                    height: 1.4,
                    color: isChosen ? palette.text : palette.secondText)),
          ]),
        ),
      ),
    );
  }
}
