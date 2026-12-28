import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_theme_colours.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A corner of the shop in the colours of the draft: a product on its card, its price and the button that buys it. It is
/// painted again with every colour that is changed, before anything is saved.
class PlatformThemeSample extends StatelessWidget {
  const PlatformThemeSample({super.key, required this.colourOf});

  /// The colour the draft gives to a part of the page, by the name the server gives that part.
  final String? Function(String part) colourOf;

  Color _of(String part, Color otherwise) =>
      PlatformThemeColour.parse(colourOf(part) ?? '') ?? otherwise;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color page = _of('background', palette.background);
    final Color card = _of('surface', palette.surface);
    final Color shade = _of('surface_alt', palette.surfaceAlt);
    final Color words = _of('text', palette.text);
    final Color quiet = _of('muted_text', palette.mutedText);
    final Color button = _of('primary', palette.primary);
    final Color onButton = _of('on_primary', palette.onPrimary);
    final Color accent = _of('accent', palette.accent);
    final Color edge = _of('border', palette.border);

    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: LavkooMotion.of(context).duration,
        height: 176,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: page,
          borderRadius: BorderRadius.circular(LavkooShape.card),
          border: Border.all(color: palette.strongBorder),
        ),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                width: 116,
                decoration: BoxDecoration(
                  color: shade,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(58), bottom: Radius.circular(12)),
                  border: Border.all(color: edge),
                ),
                child: CustomPaint(
                    painter: _Bottle(glass: button, cap: accent, floor: edge)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(LavkooShape.inner),
                    border: Border.all(color: edge),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _Line(colour: words, part: .82, thick: 9),
                        const SizedBox(height: 8),
                        _Line(colour: quiet, part: .58, thick: 6),
                        const Spacer(),
                        Text('189',
                            textScaler: TextScaler.noScaling,
                            style: LavkooType.figure(26, color: words)
                                .copyWith(height: 1)),
                        const Spacer(),
                        Container(
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: button,
                              borderRadius: BorderRadius.circular(17)),
                          child: _Line(colour: onButton, part: .4, thick: 7),
                        ),
                      ]),
                ),
              ),
            ]),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.colour, required this.part, required this.thick});

  final Color colour;
  final double part;
  final double thick;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
        widthFactor: part,
        child: Container(
          height: thick,
          decoration: BoxDecoration(
              color: colour, borderRadius: BorderRadius.circular(thick / 2)),
        ),
      );
}

class _Bottle extends CustomPainter {
  const _Bottle({required this.glass, required this.cap, required this.floor});

  final Color glass;
  final Color cap;
  final Color floor;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    final double ground = size.height - 18;
    final RRect body = RRect.fromRectAndRadius(
        Rect.fromLTRB(middle - 22, ground - 62, middle + 22, ground),
        const Radius.circular(10));
    canvas
      ..drawLine(
          Offset(14, ground),
          Offset(size.width - 14, ground),
          Paint()
            ..color = floor
            ..strokeWidth = 2)
      ..drawRRect(body, Paint()..color = glass)
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTRB(middle - 12, ground - 40, middle + 12, ground - 18),
              const Radius.circular(3)),
          Paint()..color = cap.withValues(alpha: .55))
      ..drawRect(
          Rect.fromLTRB(middle - 7, ground - 70, middle + 7, ground - 62),
          Paint()..color = glass)
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTRB(middle - 11, ground - 90, middle + 11, ground - 70),
              const Radius.circular(4)),
          Paint()..color = cap);
  }

  @override
  bool shouldRepaint(_Bottle old) =>
      old.glass != glass || old.cap != cap || old.floor != floor;
}
