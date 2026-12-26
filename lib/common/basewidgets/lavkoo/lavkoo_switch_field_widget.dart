import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
                        style: (isStrong ? robotoBold : robotoMedium).copyWith(
                            fontSize: isStrong ? 16 : 14.5,
                            color: palette.text)),
                    if (note != null)
                      Text(note!,
                          style: robotoRegular.copyWith(
                              fontSize: 12.5,
                              height: 1.5,
                              color: palette.mutedText)),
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
