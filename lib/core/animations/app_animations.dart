import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// How the parts of a page come in: a fade and a short rise, one after the other. Someone who asked
/// their phone for less motion finds them already there.
extension AppAnimateExtension on Widget {
  Widget animateScreenEntrance() => _Entrance(child: this);

  Widget animateSectionEntrance({int index = 0}) =>
      _Entrance(index: index, child: this);

  Widget animateCardEntrance() => _Entrance(child: this);

  Widget animateListEntrance(int index) => _Entrance(index: index, child: this);

  Widget animateHorizontalListEntrance(int index) =>
      _Entrance(index: index, isSideways: true, child: this);

  Widget animateEmptyState() => _Entrance(child: this);
}

class _Entrance extends StatelessWidget {
  const _Entrance(
      {required this.child, this.index = 0, this.isSideways = false});

  final Widget child;
  final int index;
  final bool isSideways;

  @override
  Widget build(BuildContext context) {
    final LavkooMotion motion = LavkooMotion.of(context);
    if (motion.distance == 0) return child;

    final double way =
        isSideways && Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final double from = motion.distance * way;

    return child
        .animate(delay: motion.startOf(index))
        .fadeIn(duration: motion.duration, curve: Curves.easeOut)
        .move(
          begin: isSideways ? Offset(from, 0) : Offset(0, from),
          duration: motion.duration,
          curve: LavkooMotion.curve,
        );
  }
}
