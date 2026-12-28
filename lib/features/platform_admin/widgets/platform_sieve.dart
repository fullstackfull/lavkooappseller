import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The rules of a set as sieves one under the other, each finer than the one above it: only a product that falls
/// through every one of them lands in the set.
class PlatformSieve extends StatelessWidget {
  const PlatformSieve({super.key, required this.rules, this.none});

  final List<String> rules;

  /// What is said where nothing is sifted.
  final String? none;

  static const double _narrower = 12;
  static const int _narrowest = 4;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (rules.isEmpty && none != null)
            Text(none!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.secondText)),
          for (final (int at, String rule) in rules.indexed)
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: _narrower * (at < _narrowest ? at : _narrowest)),
              child: PlatformSieveTray(
                child: Text(rule,
                    textAlign: TextAlign.center,
                    style: LavkooType.words(14, FontWeight.w600, palette.text)
                        .copyWith(height: 1.45)),
              ),
            ),
        ]);
  }
}

/// One sieve: a rim, and a mesh through which a few drops fall.
class PlatformSieveTray extends StatelessWidget {
  const PlatformSieveTray(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 14)});

  final Widget child;
  final EdgeInsets padding;

  static const double _falling = 16;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return CustomPaint(
      painter: _Tray(
          rim: palette.accent,
          bowl: palette.surfaceAlt,
          mesh: palette.strongBorder,
          drop: palette.success),
      child: Padding(
          padding: padding + const EdgeInsets.only(bottom: _falling),
          child: child),
    );
  }
}

class _Tray extends CustomPainter {
  const _Tray(
      {required this.rim,
      required this.bowl,
      required this.mesh,
      required this.drop});

  final Color rim;
  final Color bowl;
  final Color mesh;
  final Color drop;

  static const double _mesh = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final double foot = size.height - PlatformSieveTray._falling;
    const double lean = 9;
    final Path tray = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - lean, foot)
      ..lineTo(lean, foot)
      ..close();
    canvas
      ..drawPath(tray, Paint()..color = bowl)
      ..save()
      ..clipPath(tray);
    final Paint line = Paint()
      ..color = mesh
      ..strokeWidth = .8;
    for (double at = 0; at < size.width; at += _mesh) {
      canvas
        ..drawLine(Offset(at, foot - _mesh), Offset(at + _mesh, foot), line)
        ..drawLine(Offset(at + _mesh, foot - _mesh), Offset(at, foot), line);
    }
    canvas
      ..restore()
      ..drawLine(
          Offset.zero,
          Offset(size.width, 0),
          Paint()
            ..color = rim
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round);
    for (final (double across, double down) in const <(double, double)>[
      (.32, 5),
      (.5, 10),
      (.67, 6)
    ]) {
      canvas.drawCircle(
          Offset(size.width * across, foot + down), 1.8, Paint()..color = drop);
    }
  }

  @override
  bool shouldRepaint(_Tray old) => old.bowl != bowl || old.rim != rim;
}
