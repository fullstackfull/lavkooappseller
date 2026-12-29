import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/key_ring_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A key of the house and the paper tag that hangs from it, which says whose it is.
class PlatformKeyTag extends StatelessWidget {
  const PlatformKeyTag({super.key, required this.child, this.isLit = false});

  final Widget child;

  /// Whether it is the key of this very phone.
  final bool isLit;

  static const double _key = 74;

  /// How far the ring of the key reaches over the edge of the tag, and where the hole of the tag is.
  static const double _over = 16;
  static const double _hole = 22;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);

    return Stack(children: <Widget>[
      Padding(
        padding: const EdgeInsetsDirectional.only(start: _key - _over),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: _key + 20),
          decoration: ShapeDecoration(
            gradient: light.paperGradient,
            shadows: light.paneShadow,
            shape: PlatformTagBorder(
              hole: _hole,
              side: BorderSide(
                  color: isLit ? palette.accent : palette.border,
                  width: isLit ? 1.6 : 1),
            ),
          ),
          padding: const EdgeInsetsDirectional.fromSTEB(38, 14, 16, 14),
          child: child,
        ),
      ),
      const PositionedDirectional(
        start: 0,
        top: 8,
        child: KeyRingWidget(keys: 1, size: _key),
      ),
    ]);
  }
}

/// The outline of a paper tag: two corners cut where it hangs, and the hole its ring goes through.
class PlatformTagBorder extends OutlinedBorder {
  const PlatformTagBorder({super.side, required this.hole});

  /// How far under the top the hole is.
  final double hole;

  static const double _cut = 16;
  static const double _round = 14;
  static const double _holeRadius = 5;

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      PlatformTagBorder(side: side ?? this.side, hole: hole);

  @override
  ShapeBorder scale(double t) =>
      PlatformTagBorder(side: side.scale(t), hole: hole * t);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width), textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect, textDirection);

  Path _path(Rect rect, TextDirection? textDirection) {
    final Path tag = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(rect.left + _cut, rect.top)
      ..lineTo(rect.right - _round, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + _round),
          radius: const Radius.circular(_round))
      ..lineTo(rect.right, rect.bottom - _round)
      ..arcToPoint(Offset(rect.right - _round, rect.bottom),
          radius: const Radius.circular(_round))
      ..lineTo(rect.left + _cut, rect.bottom)
      ..lineTo(rect.left, rect.bottom - _cut)
      ..lineTo(rect.left, rect.top + _cut)
      ..close()
      ..addOval(Rect.fromCircle(
          center: Offset(rect.left + _cut + 1, rect.top + hole),
          radius: _holeRadius));
    if (textDirection != TextDirection.rtl) return tag;

    return tag.transform((Matrix4.diagonal3Values(-1, 1, 1)
          ..setTranslationRaw(rect.left + rect.right, 0, 0))
        .storage);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
        getOuterPath(rect.deflate(side.width / 2),
            textDirection: textDirection),
        side.toPaint());
  }
}
