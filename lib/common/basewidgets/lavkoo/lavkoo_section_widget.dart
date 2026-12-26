import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
                      style: robotoBold.copyWith(
                          fontSize: 18, color: palette.text)),
                ),
                if (note != null)
                  Text(note!,
                      style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: palette.mutedText)),
              ]),
        ),
        if (trailing != null) trailing!,
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
                foregroundColor: palette.primary,
                minimumSize: const Size(LavkooShape.touch, LavkooShape.touch)),
            child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
              Text(getTranslated('view_all', context) ?? '',
                  style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeSmall)),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, size: 16),
            ]),
          ),
      ]),
    );
  }
}
