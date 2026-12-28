import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/market_flag_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// An arch with its sill of brass, and light in it for the one that is meant.
class PlatformDoorway extends StatelessWidget {
  const PlatformDoorway(
      {super.key, required this.child, this.isLit = false, this.width = 50});

  /// The door of one market, dark while nothing is sold there yet.
  PlatformDoorway.of(String market,
      {super.key, this.isLit = false, this.width = 44})
      : child = MarketFlagWidget(code: market, width: width * .54);

  final Widget child;
  final bool isLit;
  final double width;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final Duration duration = LavkooMotion.of(context).duration;

    return SizedBox(
      width: width + 8,
      child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        AnimatedContainer(
          duration: duration,
          curve: LavkooMotion.curve,
          width: width,
          height: width * 1.08,
          alignment: const Alignment(0, .45),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(width / 2),
                bottom: const Radius.circular(5)),
            gradient: isLit ? light.lampGradient : _shade(palette),
            border: Border.all(color: isLit ? light.lampEdge : palette.border),
            boxShadow: <BoxShadow>[
              BoxShadow(
                  color: palette.accent.withValues(alpha: isLit ? .35 : 0),
                  blurRadius: 14,
                  offset: const Offset(0, 5)),
            ],
          ),
          child: child,
        ),
        AnimatedContainer(
          duration: duration,
          curve: LavkooMotion.curve,
          width: isLit ? width + 8 : width,
          height: 3,
          decoration: BoxDecoration(
            color: isLit ? palette.accent : palette.strongBorder,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ]),
    );
  }

  static LinearGradient _shade(LavkooPalette palette) => LavkooLight.lampOf(
      <Color>[palette.surfaceAlt, palette.surface, palette.surface]);
}
