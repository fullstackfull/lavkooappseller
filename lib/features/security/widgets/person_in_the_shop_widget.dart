import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Somebody who works in the shop, standing in their niche: lit while their session is open, a shadow while
/// it is not. Of whoever was taken away only the empty niche is left.
class PersonInTheShopWidget extends StatelessWidget {
  const PersonInTheShopWidget({
    super.key,
    required this.name,
    required this.isIn,
    this.isGone = false,
    this.width = 64,
  });

  final String name;
  final bool isIn;
  final bool isGone;
  final double width;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String called = name.trim().split(RegExp(r'\s+')).first;

    return Semantics(
      label: '$name، '
          '${getTranslated(isIn ? 'signed_in' : 'not_signed_in', context)}',
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: Column(spacing: 6, children: <Widget>[
          LavkooNicheWidget(
            width: width,
            height: width * 1.3,
            foot: 12,
            glow: isIn ? LavkooPalette.dark.accent : Colors.transparent,
            child: AnimatedOpacity(
              duration: LavkooMotion.of(context).duration,
              opacity: isGone ? 0 : 1,
              child: CustomPaint(
                size: Size(width, width * 1.3),
                painter: _Bust(
                  body: isIn
                      ? LavkooLight.lampOf(LavkooLight.sandLamp)
                      : LinearGradient(
                          colors: <Color>[palette.strongFill, palette.fill]),
                  edge: isIn ? null : palette.strongBorder,
                ),
                child: SizedBox(
                  width: width,
                  height: width * 1.3,
                  child: Align(
                    alignment: const Alignment(0, .82),
                    child: Text(
                      called.isEmpty ? '' : called.characters.first,
                      style: LavkooType.words(width * .27, FontWeight.w800,
                          isIn ? LavkooLight.onSandLamp : palette.secondText),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (called.isNotEmpty)
            Text(called,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: LavkooType.small
                    .copyWith(color: isIn ? palette.text : palette.secondText)),
        ]),
      ),
    );
  }
}

/// Head and shoulders.
class _Bust extends CustomPainter {
  const _Bust({required this.body, required this.edge});

  final Gradient body;
  final Color? edge;

  @override
  void paint(Canvas canvas, Size size) {
    final double wide = size.width;
    final double tall = size.height;
    final Paint fill = Paint()..shader = body.createShader(Offset.zero & size);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = edge ?? Colors.transparent;

    final Rect head = Rect.fromCircle(
        center: Offset(wide / 2, tall * .4), radius: wide * .17);
    final RRect shoulders = RRect.fromLTRBAndCorners(
        wide * .17, tall * .6, wide * .83, tall + 4,
        topLeft: Radius.circular(wide * .3),
        topRight: Radius.circular(wide * .3));

    canvas
      ..drawOval(head, fill)
      ..drawRRect(shoulders, fill);
    if (edge != null) {
      canvas
        ..drawOval(head, line)
        ..drawRRect(shoulders, line);
    }
  }

  @override
  bool shouldRepaint(_Bust old) => old.body != body || old.edge != edge;
}
