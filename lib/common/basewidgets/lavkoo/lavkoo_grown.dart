import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Lets the marks of a drawing grow from their line, one a little after the other, the first time they
/// are seen and whenever [data] is not the same any more. [painted] is asked for every step of the way.
class LavkooGrown extends StatefulWidget {
  const LavkooGrown({
    super.key,
    required this.data,
    required this.painted,
    this.child,
  });

  final Object data;
  final CustomPainter Function(LavkooGrowth growth) painted;
  final Widget? child;

  @override
  State<LavkooGrown> createState() => _LavkooGrownState();
}

/// How far the marks have grown. Listen to it to be painted again.
class LavkooGrowth {
  const LavkooGrowth(this.way);

  final Animation<double> way;

  static final int _total = LavkooMotion.grow.inMilliseconds +
      22 * LavkooMotion.elegant.stagger.inMilliseconds;

  /// How much of itself the [index]th mark has, from 0 to 1.
  double of(int index) {
    final double begins = math.min(index, 22) *
        LavkooMotion.elegant.stagger.inMilliseconds /
        _total;
    final double lasts = LavkooMotion.grow.inMilliseconds / _total;
    final double way = ((this.way.value - begins) / lasts).clamp(0.0, 1.0);

    return 1 - math.pow(1 - way, 3).toDouble();
  }
}

class _LavkooGrownState extends State<LavkooGrown>
    with SingleTickerProviderStateMixin {
  late final AnimationController _way = AnimationController(
      vsync: this, duration: Duration(milliseconds: LavkooGrowth._total));
  late final LavkooGrowth _growth = LavkooGrowth(_way);
  bool _isFirst = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isFirst) return;
    _isFirst = false;
    _grow();
  }

  @override
  void didUpdateWidget(LavkooGrown old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) _grow();
  }

  void _grow() => LavkooMotion.isReducedByDevice(context)
      ? _way.value = 1
      : _way.forward(from: 0);

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: widget.painted(_growth), child: widget.child);
}
