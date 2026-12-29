import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// How the parts of a page come in: the light comes on over them, one a little after the other, and
/// nothing changes its place. Someone who asked their phone for less motion finds them already there.
extension AppAnimateExtension on Widget {
  Widget animateScreenEntrance() => _Entrance(child: this);

  Widget animateSectionEntrance({int index = 0}) =>
      _Entrance(index: index, child: this);

  Widget animateCardEntrance() => _Entrance(child: this);

  Widget animateListEntrance(int index) => _Entrance(index: index, child: this);

  Widget animateHorizontalListEntrance(int index) =>
      _Entrance(index: index, child: this);

  Widget animateEmptyState() => _Entrance(child: this);
}

class _Entrance extends StatelessWidget {
  const _Entrance({required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    final LavkooMotion motion = LavkooMotion.of(context);
    if (motion.duration == Duration.zero) return child;

    return child
        .animate(delay: motion.startOf(index))
        .fadeIn(duration: motion.duration, curve: Curves.easeOut);
  }
}
