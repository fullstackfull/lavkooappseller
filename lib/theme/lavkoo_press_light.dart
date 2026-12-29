import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What answers a finger: a pool of lamplight under it, there at once and going slowly.
class LavkooPressLight extends InteractiveInkFeatureFactory {
  const LavkooPressLight();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) =>
      _PoolOfLight(
        controller: controller,
        referenceBox: referenceBox,
        position: position,
        color: color,
        textDirection: textDirection,
        isContained: containedInkWell,
        rectCallback: rectCallback,
        borderRadius: borderRadius,
        customBorder: customBorder,
        onRemoved: onRemoved,
      );
}

class _PoolOfLight extends InteractiveInkFeature {
  _PoolOfLight({
    required super.controller,
    required super.referenceBox,
    required this.position,
    required super.color,
    required this.textDirection,
    required this.isContained,
    required this.rectCallback,
    required this.borderRadius,
    super.customBorder,
    super.onRemoved,
  }) {
    _light = AnimationController(
      duration: LavkooMotion.lightIn,
      reverseDuration: LavkooMotion.lightOut,
      vsync: controller.vsync,
    )
      ..addListener(controller.markNeedsPaint)
      ..addStatusListener(_onStatus)
      ..forward();
    controller.addInkFeature(this);
  }

  final Offset position;
  final TextDirection textDirection;
  final bool isContained;
  final RectCallback? rectCallback;
  final BorderRadius? borderRadius;
  late final AnimationController _light;
  bool _isLeaving = false;

  @override
  void confirm() => _leave();

  @override
  void cancel() => _leave();

  void _leave() {
    _isLeaving = true;
    if (_light.isCompleted) _light.reverse();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _isLeaving) _light.reverse();
    if (status == AnimationStatus.dismissed) dispose();
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {
    final Rect box = rectCallback?.call() ?? Offset.zero & referenceBox.size;
    final double reach = math.max(box.longestSide * .62, 72);

    canvas
      ..save()
      ..transform(transform.storage);
    if (customBorder != null) {
      canvas.clipPath(
          customBorder!.getOuterPath(box, textDirection: textDirection));
    } else if (borderRadius != null) {
      canvas.clipRRect(borderRadius!.toRRect(box));
    } else if (isContained) {
      canvas.clipRect(box);
    }
    canvas
      ..drawCircle(
        position,
        reach,
        Paint()
          ..shader = RadialGradient(colors: <Color>[
            color.withValues(alpha: color.a * _light.value),
            color.withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: position, radius: reach)),
      )
      ..restore();
  }
}
