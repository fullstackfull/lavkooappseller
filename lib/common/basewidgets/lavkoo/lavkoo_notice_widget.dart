import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Something the reader has to know before going on, in the colour of how pressing it is.
class LavkooNoticeWidget extends StatelessWidget {
  const LavkooNoticeWidget({
    super.key,
    required this.icon,
    required this.child,
    this.title,
    this.color,
    this.action,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final IconData icon;
  final String? title;
  final Widget child;
  final Color? color;
  final Widget? action;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color tone = color ?? palette.warning;

    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(tone.withValues(alpha: .07), palette.surface),
        borderRadius: BorderRadius.circular(LavkooShape.inner),
        border: Border.all(color: tone.withValues(alpha: .32)),
      ),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Icon(icon, size: 20, color: tone),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title != null)
                  Text(title!,
                      style: robotoBold.copyWith(fontSize: 14.5, color: tone)),
                DefaultTextStyle.merge(
                  style: robotoRegular.copyWith(
                      fontSize: 13.5, height: 1.55, color: palette.text),
                  child: child,
                ),
                if (action != null) ...<Widget>[
                  const SizedBox(height: 10),
                  action!,
                ],
              ]),
        ),
      ]),
    );
  }
}
