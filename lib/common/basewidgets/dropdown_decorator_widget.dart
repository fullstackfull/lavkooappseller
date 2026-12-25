import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A field that opens something to choose from: its name above it, and what was chosen in it.
class DropdownDecoratorWidget extends StatelessWidget {
  final String? title;
  final Widget child;
  final bool isRequired;
  final bool isTitleTransparent;
  const DropdownDecoratorWidget({super.key, this.title, required this.child, this.isRequired = false, this.isTitleTransparent = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        if (title?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
            child: Text.rich(
              TextSpan(text: getTranslated(title, context), children: [
                if (isRequired) TextSpan(text: ' *', style: TextStyle(color: palette.error)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(fontSize: 13, color: isTitleTransparent ? palette.mutedText : palette.text),
            ),
          ),
        Container(
          constraints: const BoxConstraints(minHeight: LavkooShape.touch),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(LavkooShape.input),
            border: Border.all(color: palette.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      ]),
    );
  }
}
