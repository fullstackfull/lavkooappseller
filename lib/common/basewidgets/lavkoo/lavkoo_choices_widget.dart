import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One of a few choices, all of them in sight: the period of a figure, the state of a list.
class LavkooChoicesWidget<T> extends StatelessWidget {
  const LavkooChoicesWidget({
    super.key,
    required this.choices,
    required this.chosen,
    required this.onChosen,
    this.counts = const <Never, int>{},
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  /// Each choice and the words it is offered with.
  final Map<T, String> choices;
  final T? chosen;
  final ValueChanged<T> onChosen;

  /// How many things wait behind a choice, where that is known.
  final Map<T, int> counts;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(children: <Widget>[
        for (final MapEntry<T, String> choice in choices.entries)
          Padding(
            padding: EdgeInsetsDirectional.only(
                end: choice.key == choices.keys.last ? 0 : 8),
            child: _Choice(
              label: choice.value,
              count: counts[choice.key],
              isChosen: choice.key == chosen,
              onTap: () => onChosen(choice.key),
            ),
          ),
      ]),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.count,
    required this.isChosen,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color words = isChosen ? palette.onPrimary : palette.text;

    return Semantics(
      selected: isChosen,
      button: true,
      child: AnimatedContainer(
        duration: LavkooMotion.of(context).duration * .5,
        curve: LavkooMotion.curve,
        constraints: const BoxConstraints(minHeight: 44),
        decoration: BoxDecoration(
          color: isChosen ? palette.primary : palette.surface,
          borderRadius: BorderRadius.circular(LavkooShape.button),
          border:
              Border.all(color: isChosen ? palette.primary : palette.border),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                Text(label,
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault, color: words)),
                if (count != null) ...<Widget>[
                  const SizedBox(width: 8),
                  Text('$count',
                      style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: isChosen
                              ? palette.onPrimary
                              : palette.mutedText)),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
