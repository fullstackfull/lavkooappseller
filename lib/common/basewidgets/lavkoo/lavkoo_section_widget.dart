import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The name of a part of a page, with a line under it when it needs one and what leads further beside
/// it.
class LavkooSectionTitleWidget extends StatelessWidget {
  const LavkooSectionTitleWidget({
    super.key,
    required this.title,
    this.note,
    this.onViewAll,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 12),
  });

  final String title;
  final String? note;
  final VoidCallback? onViewAll;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: padding,
      child: Row(children: <Widget>[
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(title,
                      style:
                          LavkooType.words(19, FontWeight.w800, palette.text)),
                ),
                if (note != null)
                  Text(note!,
                      style: LavkooType.note
                          .copyWith(height: 1.45, color: palette.mutedText)),
              ]),
        ),
        if (trailing != null) trailing!,
        if (onViewAll != null) ...<Widget>[
          const SizedBox(width: 8),
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
                foregroundColor: palette.text,
                backgroundColor: palette.fill,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                minimumSize: const Size(LavkooShape.touch, 36),
                textStyle: LavkooType.words(13, FontWeight.w700)),
            child: Text(getTranslated('view_all', context) ?? ''),
          ),
        ],
      ]),
    );
  }
}
