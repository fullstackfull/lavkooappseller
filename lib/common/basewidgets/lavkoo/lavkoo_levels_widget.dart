import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// How a part of the stock stands, told by a texture as well as by a colour.
enum LavkooLevel { plenty, low, gone }

/// One part of the bar.
@immutable
class LavkooLevelPart {
  const LavkooLevelPart({
    required this.level,
    required this.count,
    required this.figure,
    required this.name,
    this.onTap,
  });

  final LavkooLevel level;
  final int count;

  /// [count] as it is written.
  final String figure;
  final String name;
  final VoidCallback? onTap;
}

/// The whole stock in one bar: plenty, nearly gone, gone. The parts share the width by how many products
/// are in them, and a part that has any never disappears.
class LavkooLevelsWidget extends StatelessWidget {
  const LavkooLevelsWidget({super.key, required this.parts, this.height = 44});

  final List<LavkooLevelPart> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: LavkooGrown(
            data:
                Object.hashAll(parts.map((LavkooLevelPart part) => part.count)),
            painted: (LavkooGrowth growth) => _Levels(
              parts: parts,
              palette: palette,
              light: LavkooLight.of(context),
              isRtl: Directionality.of(context) == TextDirection.rtl,
              growth: growth,
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Row(children: <Widget>[
        for (final (int index, LavkooLevelPart part) in parts.indexed)
          Expanded(
            flex: index == 0 ? 8 : 6,
            child: _Part(part: part, isFirst: index == 0),
          ),
      ]),
    ]);
  }
}

class _Part extends StatelessWidget {
  const _Part({required this.part, required this.isFirst});

  final LavkooLevelPart part;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color ink = switch (part.level) {
      LavkooLevel.plenty => palette.success,
      LavkooLevel.low => palette.warning,
      LavkooLevel.gone => palette.error,
    };

    return Semantics(
      button: part.onTap != null,
      label: '${part.name}: ${part.figure}',
      excludeSemantics: true,
      onTap: part.onTap,
      child: Material(
        type: MaterialType.transparency,
        child: Builder(
          builder: (BuildContext pressed) => InkWell(
            borderRadius: BorderRadius.circular(LavkooShape.inner),
            highlightColor: Colors.transparent,
            onTap: part.onTap == null
                ? null
                : () {
                    LavkooHaptics.light();
                    LavkooOpening.touched(pressed);
                    part.onTap!();
                  },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Column(
                crossAxisAlignment:
                    isFirst ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                children: <Widget>[
                  LavkooCountWidget(part.figure,
                      size: 26,
                      align: isFirst
                          ? AlignmentDirectional.centerStart
                          : AlignmentDirectional.centerEnd),
                  Text(part.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LavkooType.label
                          .copyWith(fontSize: 13.5, color: ink)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Levels extends CustomPainter {
  _Levels({
    required this.parts,
    required this.palette,
    required this.light,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final List<LavkooLevelPart> parts;
  final LavkooPalette palette;
  final LavkooLight light;
  final bool isRtl;
  final LavkooGrowth growth;

  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    final Radius round = Radius.circular(size.height / 2);
    canvas
      ..drawRRect(
          RRect.fromRectAndRadius(box, round), Paint()..color = palette.fill)
      ..drawRRect(
          RRect.fromRectAndRadius(box.deflate(.5), round),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = palette.border);

    final List<LavkooLevelPart> shown =
        parts.where((LavkooLevelPart part) => part.count > 0).toList();
    final int whole =
        shown.fold(0, (int sum, LavkooLevelPart part) => sum + part.count);
    if (whole == 0) return;
    final Rect hollow = box.deflate(5);
    final double least = hollow.height * .72;
    final double free =
        hollow.width - _gap * (shown.length - 1) - least * shown.length;

    double along = 0;
    for (final (int index, LavkooLevelPart part) in shown.indexed) {
      final double width =
          (least + free * part.count / whole) * growth.of(index * 4);
      final double left =
          isRtl ? hollow.right - along - width : hollow.left + along;
      _part(
          canvas,
          Rect.fromLTWH(left, hollow.top, math.max(width, 0), hollow.height),
          part.level);
      along += least + free * part.count / whole + _gap;
    }
  }

  void _part(Canvas canvas, Rect box, LavkooLevel level) {
    final RRect shape = RRect.fromRectAndRadius(
        box, Radius.circular(math.min(box.width, box.height) / 2));
    switch (level) {
      case LavkooLevel.plenty:
        canvas.drawRRect(
            shape,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: light.liquid.sublist(1),
              ).createShader(box));
      case LavkooLevel.low:
        canvas.drawRRect(shape, Paint()..color = palette.accent);
      case LavkooLevel.gone:
        canvas
          ..drawRRect(
              shape, LavkooTexture.hatch(palette.errorMark, line: 2, step: 6))
          ..drawRRect(
              shape.deflate(.75),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.5
                ..color = palette.errorMark);
    }
  }

  @override
  bool shouldRepaint(_Levels old) =>
      old.parts != parts || old.palette != palette || old.isRtl != isRtl;
}
