import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The last word about a paper: paid, approved, settled, or refused. It lies a little askew, and where
/// it [lands] in front of the reader it comes down on the page and is felt.
class LavkooStampWidget extends StatefulWidget {
  const LavkooStampWidget({
    super.key,
    required this.words,
    this.icon = Icons.check_rounded,
    this.color,
    this.size = 92,
    this.lands = false,
  });

  final String words;
  final IconData icon;

  /// The emerald of what is done, unless another is given.
  final Color? color;
  final double size;
  final bool lands;

  @override
  State<LavkooStampWidget> createState() => _LavkooStampWidgetState();
}

class _LavkooStampWidgetState extends State<LavkooStampWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _height =
      AnimationController.unbounded(vsync: this);
  bool _isFirst = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isFirst) return;
    _isFirst = false;
    if (!widget.lands) return;
    LavkooHaptics.success();
    if (LavkooMotion.isReducedByDevice(context)) return;
    _height
      ..value = 1
      ..animateWith(SpringSimulation(LavkooMotion.tight, 1, 0, 0));
  }

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color colour = widget.color ?? LavkooPalette.of(context).successMark;
    final double lean =
        Directionality.of(context) == TextDirection.rtl ? 1 : -1;

    return AnimatedBuilder(
      animation: _height,
      builder: (BuildContext context, Widget? stamp) => Opacity(
        opacity: (1 - _height.value * .8).clamp(0, 1),
        child: Transform.scale(scale: 1 + _height.value * .6, child: stamp),
      ),
      child: Transform.rotate(
        angle: lean * 11 * math.pi / 180,
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _Rim(colour),
            child: Padding(
              padding: EdgeInsets.all(widget.size * .16),
              child: FittedBox(
                child:
                    Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Icon(widget.icon, size: 20, color: colour),
                  Text(widget.words,
                      style: LavkooType.words(15, FontWeight.w800, colour)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Rim extends CustomPainter {
  const _Rim(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset middle = size.center(Offset.zero);
    final double rim = size.shortestSide / 2 - 1;
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..color = colour;
    canvas
      ..drawCircle(middle, rim, line..strokeWidth = 2)
      ..drawCircle(middle, rim * .8, line..strokeWidth = 1);

    final Paint dot = Paint()..color = colour;
    const int dots = 32;
    for (int index = 0; index < dots; index++) {
      final double angle = index / dots * 2 * math.pi;
      canvas.drawCircle(
          middle + Offset.fromDirection(angle, rim * .9), rim * .022, dot);
    }
  }

  @override
  bool shouldRepaint(_Rim old) => old.colour != colour;
}
