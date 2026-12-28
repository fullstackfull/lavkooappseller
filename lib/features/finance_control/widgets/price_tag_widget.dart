import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The writing of a field on a price tag or beside the floor: its name over what is typed, on a line.
InputDecoration writtenOnTheTag(BuildContext context, String label,
    {String? note}) {
  final LavkooPalette palette = LavkooPalette.of(context);
  UnderlineInputBorder line(Color colour, double width) =>
      UnderlineInputBorder(borderSide: BorderSide(color: colour, width: width));

  return InputDecoration(
    labelText: getTranslated(label, context) ?? label,
    labelStyle: LavkooType.note.copyWith(color: palette.secondText),
    floatingLabelStyle:
        LavkooType.nameOnTheEdge.copyWith(color: palette.secondText),
    helperText: note == null ? null : getTranslated(note, context),
    helperMaxLines: 3,
    helperStyle:
        LavkooType.note.copyWith(fontSize: 13, color: palette.mutedText),
    filled: false,
    contentPadding: const EdgeInsets.symmetric(vertical: 8),
    enabledBorder: line(palette.strongBorder, 1),
    focusedBorder: line(palette.accent, 1.6),
    border: line(palette.strongBorder, 1),
  );
}

/// A price tag on its string, for a price that is only being thought of.
class PriceTagWidget extends StatelessWidget {
  const PriceTagWidget({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return CustomPaint(
      foregroundPainter:
          _StringPainter(string: palette.accent, ring: palette.strongBorder),
      child: LavkooPaneWidget(
        outline: const _TagBorder(),
        margin: const EdgeInsets.only(top: 26),
        padding: const EdgeInsets.fromLTRB(22, 46, 22, 24),
        child: child,
      ),
    );
  }
}

/// A sheet whose two upper corners are cut off, with the hole for the string between them.
class _TagBorder extends OutlinedBorder {
  const _TagBorder({super.side});

  static const double cut = 34;
  static const double hole = 7;
  static const double holeAt = 22;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    const Radius round = Radius.circular(LavkooShape.card);
    final Path sheet = Path()
      ..moveTo(rect.left + cut, rect.top)
      ..lineTo(rect.right - cut, rect.top)
      ..lineTo(rect.right, rect.top + cut)
      ..lineTo(rect.right, rect.bottom - round.y)
      ..arcToPoint(Offset(rect.right - round.x, rect.bottom), radius: round)
      ..lineTo(rect.left + round.x, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - round.y), radius: round)
      ..lineTo(rect.left, rect.top + cut)
      ..close();

    return Path.combine(
        PathOperation.difference,
        sheet,
        Path()
          ..addOval(Rect.fromCircle(
              center: Offset(rect.center.dx, rect.top + holeAt),
              radius: hole)));
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  _TagBorder copyWith({BorderSide? side}) =>
      _TagBorder(side: side ?? this.side);

  @override
  ShapeBorder scale(double t) => _TagBorder(side: side.scale(t));
}

class _StringPainter extends CustomPainter {
  const _StringPainter({required this.string, required this.ring});

  final Color string;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset hole = Offset(size.width / 2, 26 + _TagBorder.holeAt);
    canvas
      ..drawCircle(
          hole,
          _TagBorder.hole + 2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = ring)
      ..drawPath(
          Path()
            ..moveTo(hole.dx, hole.dy)
            ..cubicTo(
                hole.dx - 34, hole.dy - 34, hole.dx - 18, 0, hole.dx + 6, 6)
            ..cubicTo(
                hole.dx + 34, 12, hole.dx + 16, hole.dy - 14, hole.dx, hole.dy),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 1.6
            ..color = string);
  }

  @override
  bool shouldRepaint(_StringPainter old) =>
      old.string != string || old.ring != ring;
}
