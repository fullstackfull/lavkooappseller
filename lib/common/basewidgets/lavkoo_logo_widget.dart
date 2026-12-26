import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The approved mark, green on a pale ground and ivory on a dark one, never any other colour and never
/// turned round for a page read from the right.
class LavkooLogoWidget extends StatelessWidget {
  const LavkooLogoWidget({super.key, required this.height, this.onDark});

  /// The height of the drawing itself, without the clear space around it.
  final double height;

  /// Whether the ground is dark; the page's own brightness says where it is not given.
  final bool? onDark;

  static const Size _drawn = Size(726.61, 234.61);

  static String assetFor({required bool onDark}) =>
      'assets/svg/lavkoo-logo-${onDark ? 'ivory' : 'green'}.svg';

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        assetFor(
            onDark: onDark ?? Theme.of(context).brightness == Brightness.dark),
        height: height,
        width: height * _drawn.aspectRatio,
        matchTextDirection: false,
        semanticsLabel: 'LAVKOO',
      );
}
