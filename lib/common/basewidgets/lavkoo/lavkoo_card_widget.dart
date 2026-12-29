import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A pane whose content may reach to its very edge, such as a table or a photograph.
class LavkooCardWidget extends StatelessWidget {
  const LavkooCardWidget({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.color,
    this.borderColor,
    this.corner = LavkooShape.card,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final Color? borderColor;
  final double corner;

  @override
  Widget build(BuildContext context) => LavkooPaneWidget(
        onTap: onTap,
        padding: padding,
        margin: margin,
        corner: corner,
        colour: color,
        edge: borderColor,
        isClipped: true,
        child: child,
      );
}
