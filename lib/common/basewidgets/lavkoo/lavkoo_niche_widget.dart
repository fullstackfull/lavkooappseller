import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A niche in the wall of the shop, arched above: what is counted or sold stands in it, on a pool of
/// green light.
class LavkooNicheWidget extends StatelessWidget {
  const LavkooNicheWidget({
    super.key,
    required this.child,
    this.height = 107,
    this.width,
    this.foot = 18,
    this.glow,
    this.isChosen = false,
  });

  final Widget child;
  final double height;
  final double? width;

  /// The small corners below.
  final double foot;

  /// Another light from below, for what is nearly gone.
  final Color? glow;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isNight = Theme.of(context).brightness == Brightness.dark;
    final Color light = glow ?? LavkooPalette.dark.successMark;

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final double wide = width ?? room.maxWidth;
      final BorderRadius shape = BorderRadius.vertical(
          top: Radius.circular(wide / 2), bottom: Radius.circular(foot));

      return Container(
        width: wide,
        height: height,
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? const <Color>[Color(0x8002100A), Color(0x990C2E21)]
                : const <Color>[Color(0xFFDFEAE0), Color(0xFFF7FBF6)],
          ),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: shape,
          border: Border.all(
              color: isChosen ? palette.accent : palette.border,
              width: isChosen ? 2 : 1),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.bottomCenter,
              radius: .8,
              colors: <Color>[
                light.withValues(alpha: isNight ? .26 : .2),
                light.withValues(alpha: 0),
              ],
            ),
          ),
          child: SizedBox.expand(
              child: Align(alignment: Alignment.bottomCenter, child: child)),
        ),
      );
    });
  }
}
