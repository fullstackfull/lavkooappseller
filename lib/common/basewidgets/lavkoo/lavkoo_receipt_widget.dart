import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What adds up to what: the sums of an order, of a refund, of a payout, on a strip of paper that comes
/// out of its slot the first time it is seen. The lines are `LavkooFactWidget`s, and so is the [total].
class LavkooReceiptWidget extends StatefulWidget {
  const LavkooReceiptWidget({
    super.key,
    required this.lines,
    this.head,
    this.total,
    this.foot,
    this.margin = EdgeInsets.zero,
  });

  final List<Widget> lines;

  /// What the paper is for, over the lines.
  final Widget? head;

  /// Under a dotted line, as the last word.
  final Widget? total;

  /// What became of it, under everything else: how it was paid, with a stamp.
  final Widget? foot;
  final EdgeInsetsGeometry margin;

  @override
  State<LavkooReceiptWidget> createState() => _LavkooReceiptWidgetState();
}

class _LavkooReceiptWidgetState extends State<LavkooReceiptWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _printed =
      AnimationController(vsync: this, duration: LavkooMotion.grow);
  bool _isFirst = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isFirst) return;
    _isFirst = false;
    LavkooMotion.isReducedByDevice(context)
        ? _printed.value = 1
        : _printed.forward();
  }

  @override
  void dispose() {
    _printed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget? head = widget.head;
    final Widget? total = widget.total;
    final Widget? foot = widget.foot;
    const EdgeInsets inset = EdgeInsets.symmetric(horizontal: 10);

    return Padding(
      padding: widget.margin,
      child: Stack(children: <Widget>[
        Padding(
          padding: inset + const EdgeInsets.only(top: 5),
          child: ClipRect(
            clipper: const _BelowTheSlot(),
            child: AnimatedBuilder(
              animation: _printed,
              builder: (BuildContext context, Widget? paper) =>
                  FractionalTranslation(
                translation: Offset(
                    0, LavkooMotion.travel.transform(_printed.value) - 1),
                child: paper,
              ),
              child: LavkooPaneWidget(
                corner: 4,
                outline: const LavkooReceiptBorder(),
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (head != null) ...<Widget>[
                      head,
                      const SizedBox(height: 10),
                    ],
                    ...widget.lines,
                    if (total != null) ...<Widget>[
                      const LavkooDottedLineWidget(),
                      total,
                    ],
                    if (foot != null) ...<Widget>[
                      const SizedBox(height: 8),
                      foot,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        const LavkooPaperSlotWidget(),
      ]),
    );
  }
}

/// What a paper comes out of, or stands in until it is torn off.
class LavkooPaperSlotWidget extends StatelessWidget {
  const LavkooPaperSlotWidget({super.key});

  static const double height = 10;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: palette.surfaceOver,
        border: Border.all(color: palette.strongBorder),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }
}

/// Everything under the slot is seen, with the shadow of the paper to its sides.
class _BelowTheSlot extends CustomClipper<Rect> {
  const _BelowTheSlot();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-60, 0, size.width + 60, size.height + 60);

  @override
  bool shouldReclip(_BelowTheSlot old) => false;
}

/// Where a paper is folded or a sum is drawn.
class LavkooDottedLineWidget extends StatelessWidget {
  const LavkooDottedLineWidget({super.key, this.height = 21, this.color});

  final double height;

  /// For a paper that is printed, in the ink of its letters.
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
            painter: _Dots(color ?? LavkooPalette.of(context).strongBorder)),
      );
}

class _Dots extends CustomPainter {
  const _Dots(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dot = Paint()..color = colour;
    for (double x = 2; x < size.width; x += 7) {
      canvas.drawCircle(Offset(x, size.height / 2), 1.3, dot);
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.colour != colour;
}

/// A strip of paper that hangs from its slot: straight above, torn off along small holes below.
class LavkooReceiptBorder extends OutlinedBorder {
  const LavkooReceiptBorder({super.side, this.isTornAbove = false});

  /// It stands in its slot instead, and still shows where the one before it was torn off.
  final bool isTornAbove;

  static const double _hole = 4;
  static const double _step = 13;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final Path hanging = _hanging(rect);

    return isTornAbove
        ? hanging.transform((Matrix4.identity()
              ..translateByDouble(0, rect.top + rect.bottom, 0, 1)
              ..scaleByDouble(1, -1, 1, 1))
            .storage)
        : hanging;
  }

  Path _hanging(Rect rect) {
    final int holes = math.max((rect.width / _step).floor(), 1);
    final double step = rect.width / holes;
    final Path paper = Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom);
    for (int hole = 0; hole < holes; hole++) {
      final double middle = rect.right - (hole + .5) * step;
      paper
        ..lineTo(middle + _hole, rect.bottom)
        ..arcToPoint(Offset(middle - _hole, rect.bottom),
            radius: const Radius.circular(_hole), clockwise: false);
    }
    return paper
      ..lineTo(rect.left, rect.bottom)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  LavkooReceiptBorder copyWith({BorderSide? side}) =>
      LavkooReceiptBorder(side: side ?? this.side, isTornAbove: isTornAbove);

  @override
  LavkooReceiptBorder scale(double t) =>
      LavkooReceiptBorder(side: side.scale(t), isTornAbove: isTornAbove);

  @override
  bool operator ==(Object other) =>
      other is LavkooReceiptBorder &&
      other.side == side &&
      other.isTornAbove == isTornAbove;

  @override
  int get hashCode => Object.hash(side, isTornAbove);
}
