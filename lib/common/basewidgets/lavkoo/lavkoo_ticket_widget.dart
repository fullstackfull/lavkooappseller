import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A ticket: what it is worth stands on the part that is torn off, whom it is for and until when on the
/// other. What can no longer be used is hatched, and its [worth] wants a quiet colour.
class LavkooTicketWidget extends StatelessWidget {
  const LavkooTicketWidget({
    super.key,
    required this.worth,
    required this.child,
    this.onTap,
    this.isSpent = false,
    this.stub = 112,
    this.margin = EdgeInsets.zero,
  });

  final Widget worth;
  final Widget child;
  final VoidCallback? onTap;
  final bool isSpent;

  /// How wide the part is that is torn off, in letters of the usual size.
  final double stub;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double stub =
        this.stub * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);

    return LavkooPaneWidget(
      onTap: onTap,
      margin: margin,
      padding: EdgeInsets.zero,
      isClipped: true,
      outline: LavkooTicketBorder(stub: stub),
      child: CustomPaint(
        painter: _Stub(
          width: stub,
          isRtl: Directionality.of(context) == TextDirection.rtl,
          ground:
              isSpent ? palette.fill : palette.accent.withValues(alpha: .14),
          hatch: isSpent ? palette.border : null,
          line: palette.strongBorder,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 104),
          child: Row(children: <Widget>[
            SizedBox(
              width: stub,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(child: worth),
              ),
            ),
            Expanded(
              child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 16, 16),
                  child: child),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Stub extends CustomPainter {
  const _Stub({
    required this.width,
    required this.isRtl,
    required this.ground,
    required this.hatch,
    required this.line,
  });

  final double width;
  final bool isRtl;
  final Color ground;
  final Color? hatch;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final double tear = isRtl ? size.width - width : width;
    final Rect stub = isRtl
        ? Rect.fromLTRB(tear, 0, size.width, size.height)
        : Rect.fromLTRB(0, 0, tear, size.height);
    canvas.drawRect(stub, Paint()..color = ground);
    if (hatch != null) {
      canvas.drawRect(stub, LavkooTexture.hatch(hatch!, line: 1.5, step: 9));
    }

    final Paint dot = Paint()..color = line;
    const double from = LavkooTicketBorder.bite + 7;
    for (double y = from; y < size.height - from + 4; y += 7) {
      canvas.drawCircle(Offset(tear, y), 1.4, dot);
    }
  }

  @override
  bool shouldRepaint(_Stub old) =>
      old.width != width ||
      old.isRtl != isRtl ||
      old.ground != ground ||
      old.hatch != hatch ||
      old.line != line;
}

/// Four round corners, and a half-round bite above and below where the ticket is torn.
class LavkooTicketBorder extends OutlinedBorder {
  const LavkooTicketBorder({required this.stub, super.side});

  /// How far from the beginning of the line it is torn.
  final double stub;

  static const double bite = 9;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final double tear = textDirection == TextDirection.rtl
        ? rect.right - stub
        : rect.left + stub;
    Rect biteAt(double y) =>
        Rect.fromCircle(center: Offset(tear, y), radius: bite);

    return Path.combine(
      PathOperation.difference,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
            rect, const Radius.circular(LavkooShape.card))),
      Path()
        ..addArc(biteAt(rect.top), 0, 2 * math.pi)
        ..addArc(biteAt(rect.bottom), 0, 2 * math.pi),
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
        getOuterPath(rect, textDirection: textDirection), side.toPaint());
  }

  @override
  LavkooTicketBorder copyWith({BorderSide? side}) =>
      LavkooTicketBorder(stub: stub, side: side ?? this.side);

  @override
  LavkooTicketBorder scale(double t) =>
      LavkooTicketBorder(stub: stub * t, side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is LavkooTicketBorder && other.stub == stub && other.side == side;

  @override
  int get hashCode => Object.hash(stub, side);
}
