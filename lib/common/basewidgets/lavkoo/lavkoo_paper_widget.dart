import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// One of many in a list, on a paper that nothing shines through: under a card that is pushed aside there
/// is light, and a hundred glass panes over each other would be slow. The page it opens grows out of it.
class LavkooPaperWidget extends StatelessWidget {
  const LavkooPaperWidget({
    super.key,
    required this.child,
    this.onTap,
    this.corner = LavkooShape.card,
    this.margin = EdgeInsets.zero,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double corner;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin,
        child: DecoratedBox(
          decoration: LavkooShape.paper(context, corner: corner),
          child: Material(
            type: MaterialType.transparency,
            child: Builder(
              builder: (BuildContext paper) => InkWell(
                borderRadius: BorderRadius.circular(corner),
                highlightColor: Colors.transparent,
                onTap: onTap == null
                    ? null
                    : () {
                        LavkooHaptics.light();
                        LavkooOpening.touched(paper);
                        onTap!();
                      },
                child: Padding(padding: padding, child: child),
              ),
            ),
          ),
        ),
      );
}
