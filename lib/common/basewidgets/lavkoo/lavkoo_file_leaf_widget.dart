import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A file as a sheet of paper with a folded corner, which bears what kind it is.
class LavkooFileLeafWidget extends StatelessWidget {
  const LavkooFileLeafWidget({super.key, required this.name});

  /// What the file is called; its ending is written on the sheet.
  final String name;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int dot = name.lastIndexOf('.');

    return CustomPaint(
      painter: _Leaf(
          paper: palette.surfaceAlt,
          fold: palette.accent,
          line: palette.strongBorder),
      child: SizedBox(
        width: 40,
        height: 50,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(dot < 0 ? '···' : name.substring(dot + 1).toUpperCase(),
                textDirection: TextDirection.ltr,
                style: LavkooType.words(12, FontWeight.w800, palette.text)),
          ),
        ),
      ),
    );
  }
}

class _Leaf extends CustomPainter {
  const _Leaf({required this.paper, required this.fold, required this.line});

  final Color paper;
  final Color fold;
  final Color line;

  static const double _corner = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final Path sheet = Path()
      ..moveTo(5, .5)
      ..lineTo(size.width - _corner, .5)
      ..lineTo(size.width - .5, _corner)
      ..lineTo(size.width - .5, size.height - 5)
      ..arcToPoint(Offset(size.width - 5, size.height - .5),
          radius: const Radius.circular(5))
      ..lineTo(5, size.height - .5)
      ..arcToPoint(Offset(.5, size.height - 5),
          radius: const Radius.circular(5))
      ..lineTo(.5, 5)
      ..arcToPoint(const Offset(5, .5), radius: const Radius.circular(5));
    canvas
      ..drawPath(sheet, Paint()..color = paper)
      ..drawPath(
          sheet,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = line)
      ..drawPath(
          Path()
            ..moveTo(size.width - _corner, .5)
            ..lineTo(size.width - _corner, _corner)
            ..lineTo(size.width - .5, _corner)
            ..close(),
          Paint()..color = fold);
  }

  @override
  bool shouldRepaint(_Leaf old) =>
      old.paper != paper || old.fold != fold || old.line != line;
}
