import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class PlatformChipOption<T> {
  final T value;
  final String label;

  const PlatformChipOption({required this.value, required this.label});
}

/// A row of pills of which one is chosen, with the look of the period chips of the
/// reports. They wrap onto more lines instead of scrolling, so that at a large text
/// size no choice is hidden off the edge of the screen.
class PlatformChipRow<T> extends StatelessWidget {
  final List<PlatformChipOption<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  const PlatformChipRow({super.key, required this.options, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = options.map((PlatformChipOption<T> option) => _chip(context, option)).toList();

    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }

  Widget _chip(BuildContext context, PlatformChipOption<T> option) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isSelected = option.value == selected;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => onSelected(option.value),
        borderRadius: BorderRadius.circular(LavkooShape.button),
        child: AnimatedContainer(
          duration: LavkooMotion.of(context).duration,
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected ? palette.primary : palette.surface,
            borderRadius: BorderRadius.circular(LavkooShape.button),
            border: Border.all(color: isSelected ? palette.primary : palette.border),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              option.label,
              style: (isSelected ? robotoBold : robotoMedium).copyWith(
                fontSize: 13,
                color: isSelected ? palette.onPrimary : palette.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
