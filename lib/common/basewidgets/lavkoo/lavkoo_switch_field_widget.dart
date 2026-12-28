import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Something that is on or off within a form, flush with the fields around it, with what that means under its name.
class LavkooSwitchFieldWidget extends StatelessWidget {
  const LavkooSwitchFieldWidget({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.note,
    this.isStrong = false,
  });

  final String title;
  final String? note;
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// The name of a whole part of the page rather than of one setting in it.
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: LavkooShape.touch),
          child: Row(children: <Widget>[
            Expanded(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title,
                        style: LavkooType.words(
                            isStrong ? 16 : 14.5,
                            isStrong ? FontWeight.w700 : FontWeight.w600,
                            palette.text)),
                    if (note != null)
                      Text(note!,
                          style: LavkooType.words(
                                  13, FontWeight.w500, palette.mutedText)
                              .copyWith(height: 1.5)),
                  ]),
            ),
            const SizedBox(width: 12),
            Switch(value: value, onChanged: onChanged),
          ]),
        ),
      ),
    );
  }
}
