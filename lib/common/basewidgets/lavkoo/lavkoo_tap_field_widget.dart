import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A field of a form that is answered elsewhere: touching it opens a calendar, a list or a page.
class LavkooTapFieldWidget extends StatelessWidget {
  const LavkooTapFieldWidget({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.icon = Icons.keyboard_arrow_down_rounded,
    this.isRequired = false,
  });

  /// Already in the words of the reader, as are [value] and [placeholder].
  final String label;
  final String? value;
  final String? placeholder;
  final VoidCallback? onTap;
  final IconData icon;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isEmpty = value == null || value!.isEmpty;

    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        onTap: onTap,
        child: InputDecorator(
          isEmpty: isEmpty && placeholder == null,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 13, 0, 13),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 44, minHeight: 24),
            suffixIcon: Icon(icon, size: 22, color: palette.mutedText),
            label: Text.rich(TextSpan(children: <InlineSpan>[
              TextSpan(text: label),
              if (isRequired)
                TextSpan(text: ' *', style: TextStyle(color: palette.warning)),
            ])),
          ),
          child: Text(isEmpty ? placeholder ?? '' : value!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(
                  fontSize: 14.5,
                  height: 1.4,
                  color: isEmpty ? palette.mutedText : palette.text)),
        ),
      ),
    );
  }
}
