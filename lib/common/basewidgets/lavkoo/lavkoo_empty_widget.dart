import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A page or a part of it that has nothing to show yet: what will stand here and what brings it.
class LavkooEmptyWidget extends StatelessWidget {
  const LavkooEmptyWidget({
    super.key,
    required this.icon,
    required this.title,
    this.note,
    this.action,
    this.padding = const EdgeInsets.fromLTRB(32, 40, 32, 40),
  });

  final IconData icon;
  final String title;
  final String? note;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
                color: palette.surfaceAlt.withValues(alpha: .6),
                shape: BoxShape.circle,
                border:
                    Border.all(color: palette.accent.withValues(alpha: .4))),
            child: Icon(icon, size: 34, color: palette.primary),
          ),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
          if (note?.isNotEmpty ?? false) ...<Widget>[
            const SizedBox(height: 6),
            Text(note!,
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(
                    fontSize: 13.5, height: 1.6, color: palette.mutedText)),
          ],
          if (action != null) ...<Widget>[const SizedBox(height: 18), action!],
        ]),
      ),
    );
  }
}
