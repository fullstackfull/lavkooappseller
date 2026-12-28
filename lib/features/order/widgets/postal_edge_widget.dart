import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The striped edge by which one knows a letter.
class PostalEdgeWidget extends StatelessWidget {
  const PostalEdgeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: SizedBox(
        height: 9,
        child: CustomPaint(
            painter:
                _Stripes(first: palette.accent, second: palette.successMark)),
      ),
    );
  }
}

class _Stripes extends CustomPainter {
  const _Stripes({required this.first, required this.second});

  final Color first;
  final Color second;

  static const double _wide = 15;
  static const double _gap = 9;

  @override
  void paint(Canvas canvas, Size size) {
    bool isFirst = true;
    for (double x = -size.height; x < size.width; x += _wide + _gap) {
      canvas.drawPath(
          Path()
            ..moveTo(x + size.height, 0)
            ..lineTo(x + size.height + _wide, 0)
            ..lineTo(x + _wide, size.height)
            ..lineTo(x, size.height)
            ..close(),
          Paint()..color = isFirst ? first : second);
      isFirst = !isFirst;
    }
  }

  @override
  bool shouldRepaint(_Stripes old) =>
      old.first != first || old.second != second;
}
