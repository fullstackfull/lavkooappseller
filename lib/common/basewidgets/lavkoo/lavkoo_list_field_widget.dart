import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A field that is filled from a list, drawn as the fields that are written into.
class LavkooListFieldWidget<T> extends StatelessWidget {
  const LavkooListFieldWidget({
    super.key,
    required this.choices,
    required this.chosen,
    required this.onChosen,
    this.hint,
    this.leadingOf,
  });

  /// Each choice and the words it is offered with.
  final Map<T, String> choices;
  final T? chosen;
  final ValueChanged<T?>? onChosen;
  final String? hint;

  /// A mark before the words of a choice, such as the flag of a market.
  final Widget Function(T choice)? leadingOf;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle style =
        LavkooType.words(15, FontWeight.w500, palette.text);

    return DecoratedBox(
      decoration: ShapeDecoration(
          color: palette.surface, shape: LavkooShape.field(palette.border)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: DropdownButton<T>(
          value: chosen,
          isExpanded: true,
          underline: const SizedBox(),
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          icon: Icon(Icons.expand_more_rounded, color: palette.mutedText),
          hint: hint == null
              ? null
              : Text(hint!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: palette.mutedText)),
          items: <DropdownMenuItem<T>>[
            for (final MapEntry<T, String> choice in choices.entries)
              DropdownMenuItem<T>(
                value: choice.key,
                child: Row(spacing: 10, children: <Widget>[
                  if (leadingOf != null) leadingOf!(choice.key),
                  Expanded(
                    child: Text(choice.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style),
                  ),
                ]),
              ),
          ],
          onChanged: onChosen,
        ),
      ),
    );
  }
}
