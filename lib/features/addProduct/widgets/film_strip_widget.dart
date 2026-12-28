import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A strip of film: dark while there is none, lit in the middle once a film can be played from it.
class FilmStripWidget extends StatelessWidget {
  const FilmStripWidget({super.key, required this.isWound});

  final bool isWound;

  static const double _height = 92;

  @override
  Widget build(BuildContext context) {
    const LavkooPalette night = LavkooPalette.dark;

    return Semantics(
      label:
          getTranslated(isWound ? 'a_film_is_linked' : 'no_film_yet', context),
      excludeSemantics: true,
      child: SizedBox(
        height: _height,
        child: CustomPaint(
          painter:
              _Strip(ground: const Color(0xFF0A1F17), hole: night.strongBorder),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 17),
            child: Row(children: <Widget>[
              const SizedBox(width: 6),
              Expanded(flex: 2, child: _frame(night, false)),
              const SizedBox(width: 6),
              Expanded(flex: 5, child: _middle(context, night)),
              const SizedBox(width: 6),
              Expanded(flex: 2, child: _frame(night, false)),
              const SizedBox(width: 6),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _frame(LavkooPalette night, bool isLit) => AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        decoration: BoxDecoration(
          color: isLit ? const Color(0xFF17483A) : night.fill,
          borderRadius: BorderRadius.circular(7),
        ),
        child: const SizedBox.expand(),
      );

  Widget _middle(BuildContext context, LavkooPalette night) => Stack(
        alignment: Alignment.center,
        children: <Widget>[
          _frame(night, isWound),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: AnimatedSwitcher(
              duration: LavkooMotion.of(context).duration,
              child: Row(
                key: ValueKey<bool>(isWound),
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (isWound) ...<Widget>[
                    Icon(Icons.play_arrow_rounded,
                        size: 24, color: night.accentBright),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                        getTranslated(
                            isWound ? 'a_film_is_linked' : 'no_film_yet',
                            context)!,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: LavkooType.small.copyWith(
                            color: isWound ? night.text : night.secondText)),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class _Strip extends CustomPainter {
  const _Strip({required this.ground, required this.hole});

  final Color ground;
  final Color hole;

  static const double _step = 15;
  static const Size _hole = Size(8, 6);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
        Paint()..color = ground);

    final Paint light = Paint()..color = hole;
    final int count = (size.width - _step) ~/ _step;
    final double first = (size.width - (count - 1) * _step) / 2;
    for (int place = 0; place < count; place++) {
      for (final double line in <double>[9, size.height - 9]) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(
                    center: Offset(first + place * _step, line),
                    width: _hole.width,
                    height: _hole.height),
                const Radius.circular(2)),
            light);
      }
    }
  }

  @override
  bool shouldRepaint(_Strip old) => old.ground != ground || old.hole != hole;
}
