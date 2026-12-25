import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Behind the login: the page's own colour, two still pools of light and the mark, very faint.
class LoginBackground extends StatelessWidget {
  const LoginBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return ExcludeSemantics(
      child: ColoredBox(
        color: palette.background,
        child: Stack(children: <Widget>[
          Positioned(
              top: -150,
              right: -130,
              child: _Light(size: 420, color: palette.accent)),
          Positioned(
              bottom: -170,
              left: -140,
              child: _Light(size: 440, color: palette.success)),
          Positioned(
            bottom: -46,
            right: -54,
            child: Opacity(
              opacity: .06,
              child: SvgPicture.asset(
                'assets/svg/lavkoo-monogram-${isDark ? 'ivory' : 'green'}.svg',
                width: 260,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Light extends StatelessWidget {
  const _Light({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(colors: <Color>[
            color.withValues(alpha: .22),
            color.withValues(alpha: 0),
          ]),
        ),
        child: SizedBox.square(dimension: size),
      );
}
