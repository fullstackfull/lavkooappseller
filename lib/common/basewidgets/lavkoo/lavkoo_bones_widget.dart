import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The shape of what is still on its way, so the page does not jump when it arrives.
class LavkooBonesWidget extends StatelessWidget {
  const LavkooBonesWidget({
    super.key,
    this.height = 72,
    this.count = 1,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final double height;
  final int count;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: Shimmer.fromColors(
          enabled: !LavkooMotion.isReducedByDevice(context),
          baseColor: palette.surfaceAlt,
          highlightColor: palette.surface,
          child: Column(children: <Widget>[
            for (int index = 0; index < count; index++)
              Container(
                height: height,
                margin: EdgeInsets.only(bottom: index == count - 1 ? 0 : 12),
                decoration: BoxDecoration(
                    color: palette.surfaceAlt,
                    borderRadius: BorderRadius.circular(LavkooShape.card)),
              ),
          ]),
        ),
      ),
    );
  }
}
