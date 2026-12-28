import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A leaf of the notebook that lies at the counter: ruled, with the holes it hangs by and the line of its margin.
///
/// The first [margin] of the leaf, from where one begins to read, belongs to the day and the name of whoever wrote.
class PlatformNotebookLeaf extends StatelessWidget {
  const PlatformNotebookLeaf(
      {super.key, required this.child, this.hasMargin = true});

  final Widget child;
  final bool hasMargin;

  static const double margin = 78;

  /// How far apart the lines are, for letters of the usual size.
  static const double _ruled = 30;

  static double rowOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(_ruled);

  /// Letters that stand on the lines.
  static TextStyle handOf(BuildContext context) =>
      LavkooType.words(15, FontWeight.w500, LavkooPalette.of(context).text)
          .copyWith(height: _ruled / 15);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaperWidget(
      child: CustomPaint(
        painter: _Leaf(
          row: rowOf(context),
          margin: hasMargin ? margin : null,
          isRtl: Directionality.of(context) == TextDirection.rtl,
          line: palette.border,
          edge: palette.accent,
        ),
        child: child,
      ),
    );
  }
}

class _Leaf extends CustomPainter {
  const _Leaf({
    required this.row,
    required this.margin,
    required this.isRtl,
    required this.line,
    required this.edge,
  });

  final double row;
  final double? margin;
  final bool isRtl;
  final Color line;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final Paint rule = Paint()
      ..strokeWidth = 1
      ..color = line;
    for (double at = row * 2; at < size.height - 6; at += row) {
      canvas.drawLine(Offset(12, at), Offset(size.width - 12, at), rule);
    }
    if (margin != null) {
      canvas.drawLine(
          Offset(margin!, 0),
          Offset(margin!, size.height),
          Paint()
            ..strokeWidth = 1.2
            ..color = edge.withValues(alpha: .7));
    }
  }

  @override
  bool shouldRepaint(_Leaf old) =>
      old.row != row ||
      old.margin != margin ||
      old.isRtl != isRtl ||
      old.line != line;
}
