import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One way an order reaches its customer, drawn as the road it goes: from the shop to the door, how long it
/// takes on the road, and what it costs.
class WayOfDeliveryWidget extends StatelessWidget {
  const WayOfDeliveryWidget({
    super.key,
    required this.name,
    required this.takes,
    required this.price,
    this.isOffered = true,
    this.trailing,
  });

  final String name;
  final String takes;

  /// As finished text.
  final String price;

  /// Whether customers find it when they pay: the road is lit only then.
  final bool isOffered;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          Expanded(
            child: LavkooNameText(name,
                maxLines: 2,
                style: LavkooType.title.copyWith(color: palette.text)),
          ),
          const SizedBox(width: 12),
          LavkooFigureText(price,
              size: 25,
              weight: 320,
              color: isOffered ? palette.text : palette.mutedText),
          if (trailing != null) trailing!,
        ]),
        const SizedBox(height: 12),
        Row(children: <Widget>[
          _end(palette, Icons.storefront_outlined, isLit: false),
          Expanded(child: _road(context, palette)),
          _end(palette, Icons.home_outlined, isLit: isOffered),
        ]),
      ],
    );
  }

  Widget _end(LavkooPalette palette, IconData icon, {required bool isLit}) =>
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isLit ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
          color: isLit ? null : palette.fill,
          border: Border.all(
              color: isLit ? Colors.transparent : palette.strongBorder),
        ),
        child: Icon(icon,
            size: 19, color: isLit ? LavkooLight.onSandLamp : palette.text),
      );

  Widget _road(BuildContext context, LavkooPalette palette) => CustomPaint(
        painter: _Road(
          color: isOffered ? palette.accent : palette.mutedText,
          isTravelled: isOffered,
        ),
        child: Center(
          child: AnimatedContainer(
            duration: LavkooMotion.of(context).duration,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: Color.alphaBlend(palette.fill, palette.surface),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: <Widget>[
                Icon(Icons.local_shipping_outlined,
                    size: 18, color: palette.secondText),
                Flexible(
                  child: Text(lavkooApart(takes),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: LavkooType.small.copyWith(color: palette.text)),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The line behind what is said about the way, dotted while nobody can choose it.
class _Road extends CustomPainter {
  const _Road({required this.color, required this.isTravelled});

  final Color color;
  final bool isTravelled;

  @override
  void paint(Canvas canvas, Size size) {
    final double height = size.height / 2;
    final Paint line = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    if (isTravelled) {
      canvas.drawLine(Offset(0, height), Offset(size.width, height), line);
      return;
    }
    for (double x = 6; x < size.width; x += 9) {
      canvas.drawCircle(Offset(x, height), 1.4, line);
    }
  }

  @override
  bool shouldRepaint(_Road old) =>
      old.color != color || old.isTravelled != isTravelled;
}
