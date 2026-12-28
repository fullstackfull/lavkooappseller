import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class PlatformChipOption<T> {
  final T value;
  final String label;

  const PlatformChipOption({required this.value, required this.label});
}

/// A row of pills of which one is chosen, drawn like the ones of `LavkooChoicesWidget`.
/// They wrap onto more lines instead of scrolling, so that at a large text size no
/// choice is hidden off the edge of the screen.
class PlatformChipRow<T> extends StatelessWidget {
  final List<PlatformChipOption<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  /// Draws a choice as something else than a pill. The tap and the word for a screen reader stay with the row.
  final Widget Function(PlatformChipOption<T> option, bool isChosen)? drawnAs;

  /// Lays the choices out otherwise than one after the other.
  final Widget Function(List<Widget> choices)? laidOut;

  const PlatformChipRow(
      {super.key,
      required this.options,
      required this.selected,
      required this.onSelected,
      this.drawnAs,
      this.laidOut});

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = options.map((PlatformChipOption<T> option) => _chip(context, option)).toList();

    return laidOut?.call(chips) ??
        Wrap(spacing: 7, runSpacing: 7, children: chips);
  }

  Widget _chip(BuildContext context, PlatformChipOption<T> option) {
    final bool isSelected = option.value == selected;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () {
          if (!isSelected) LavkooHaptics.selection();
          onSelected(option.value);
        },
        borderRadius: BorderRadius.circular(
            drawnAs == null ? LavkooShape.button : LavkooShape.photo),
        child: drawnAs?.call(option, isSelected) ??
            _pill(context, option.label, isSelected),
      ),
    );
  }

  Widget _pill(BuildContext context, String label, bool isSelected) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AnimatedContainer(
          duration: LavkooMotion.of(context).duration,
          curve: LavkooMotion.curve,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? palette.text : palette.fill,
            borderRadius: BorderRadius.circular(LavkooShape.button),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: LavkooType.words(14.5, FontWeight.w700, isSelected ? palette.surface : palette.secondText)
                  .copyWith(height: 1.3),
            ),
          ),
        );
  }
}
