import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A product in the window of the shop. While customers do not see it the blind is down over it; when it is shown the
/// blind rolls up and the lamp above it is lit.
class PlatformShopWindow extends StatelessWidget {
  const PlatformShopWindow(
      {super.key,
      required this.picture,
      required this.isShown,
      required this.height,
      this.width = double.infinity});

  final String? picture;
  final bool isShown;
  final double height;
  final double width;

  static const double _down = .74;
  static const double _up = .1;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Radius arch = Radius.circular(height * .34);
    final BorderRadius shape = BorderRadius.only(
        topLeft: arch,
        topRight: arch,
        bottomLeft: const Radius.circular(10),
        bottomRight: const Radius.circular(10));

    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius: shape,
          border: Border.all(
              color: isShown ? palette.accent : palette.strongBorder,
              width: 1.2),
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: Stack(fit: StackFit.expand, children: <Widget>[
            PlatformPicture(
                address: picture, size: height, width: width, isBare: true),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: isShown ? _up : _down),
              duration: LavkooMotion.isReducedByDevice(context)
                  ? Duration.zero
                  : LavkooMotion.grow,
              curve: LavkooMotion.travel,
              builder: (BuildContext context, double down, _) => CustomPaint(
                painter: _Blind(
                  down: down,
                  slat: LavkooLight.day.stage.first,
                  gap: LavkooLight.day.stage.last,
                  rail: LavkooPalette.dark.accent,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Blind extends CustomPainter {
  const _Blind(
      {required this.down,
      required this.slat,
      required this.gap,
      required this.rail});

  /// How far it hangs, as a part of the window.
  final double down;
  final Color slat;
  final Color gap;
  final Color rail;

  static const int _slats = 13;

  @override
  void paint(Canvas canvas, Size size) {
    final double hem = size.height * down;
    final double tall = size.height / _slats;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, size.width, hem));
    for (int at = 0; at < _slats; at++) {
      final Rect one = Rect.fromLTWH(0, tall * at, size.width, tall);
      canvas.drawRect(
          one,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color.lerp(slat, Colors.white, .12)!, slat, gap],
              stops: const <double>[0, .7, 1],
            ).createShader(one));
    }
    canvas
      ..restore()
      ..drawRect(
          Rect.fromLTRB(0, hem - 3, size.width, hem), Paint()..color = rail)
      ..drawLine(
          Offset(size.width / 2, hem),
          Offset(size.width / 2, hem + 12),
          Paint()
            ..color = rail
            ..strokeWidth = 1.4)
      ..drawCircle(
          Offset(size.width / 2, hem + 14), 2.6, Paint()..color = rail);
  }

  @override
  bool shouldRepaint(_Blind old) => old.down != down;
}
