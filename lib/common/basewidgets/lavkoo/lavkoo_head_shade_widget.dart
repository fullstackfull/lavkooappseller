import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The ground behind the head of a page once something has scrolled under it, so that neither the clock
/// of the phone nor the name of the page lies on a row. For the `flexibleSpace` of a title bar.
class LavkooHeadShadeWidget extends StatelessWidget {
  const LavkooHeadShadeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final Color ground = LavkooLight.of(context).ground.first;
    final bool isOverSomething = context
            .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()
            ?.isScrolledUnder ??
        false;

    return AnimatedOpacity(
      opacity: isOverSomething ? 1 : 0,
      duration: LavkooMotion.isReducedByDevice(context)
          ? Duration.zero
          : LavkooMotion.lightIn,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const <double>[0, .74, 1],
            colors: <Color>[
              ground,
              ground.withValues(alpha: .96),
              ground.withValues(alpha: 0),
            ],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
