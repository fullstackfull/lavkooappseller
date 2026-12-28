import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Reads and writes a colour as the server keeps it: a sign and six figures.
abstract final class PlatformThemeColour {
  static final RegExp _shape = RegExp(r'^#[0-9A-Fa-f]{6}$');

  static Color? parse(String typed) => _shape.hasMatch(typed)
      ? Color(0xFF000000 | int.parse(typed.substring(1), radix: 16))
      : null;

  static String of(Color colour) =>
      '#${(colour.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// How far two colours stand apart for the eye that reads one on the other.
  static double between(Color one, Color other) {
    final double first = one.computeLuminance() + .05;
    final double second = other.computeLuminance() + .05;

    return first > second ? first / second : second / first;
  }
}

/// A pot of colour seen from above, with the light of the lamp on it.
class PlatformColourPot extends StatelessWidget {
  const PlatformColourPot({super.key, required this.colour, this.size = 56});

  final Color? colour;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AnimatedContainer(
      duration: LavkooMotion.of(context).duration,
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .09),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: palette.surface,
        border: Border.all(color: palette.strongBorder, width: 1.2),
      ),
      child: colour == null
          ? CustomPaint(painter: _Nothing(palette.mutedText))
          : DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colour,
                border: Border.all(color: Colors.black.withValues(alpha: .08)),
              ),
              child: CustomPaint(painter: _Shine(colour!)),
            ),
    );
  }
}

class _Nothing extends CustomPainter {
  const _Nothing(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
      Offset(size.width * .2, size.height * .8),
      Offset(size.width * .8, size.height * .2),
      Paint()
        ..color = colour
        ..strokeWidth = 1.5);

  @override
  bool shouldRepaint(_Nothing old) => old.colour != colour;
}

class _Shine extends CustomPainter {
  const _Shine(this.under);

  final Color under;

  @override
  void paint(Canvas canvas, Size size) {
    final bool isLight = under.computeLuminance() > .6;
    canvas.drawArc(
        (Offset.zero & size).deflate(size.width * .2),
        3.5,
        1.3,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * .07
          ..strokeCap = StrokeCap.round
          ..color = (isLight ? Colors.black : Colors.white)
              .withValues(alpha: isLight ? .1 : .32));
  }

  @override
  bool shouldRepaint(_Shine old) => old.under != under;
}

/// A band one moves a knob along, by the finger or by the keys of a reader: a number between two ends, or one of the three
/// things a colour is mixed of, whose band shows what each place on it would give.
class PlatformBandWidget extends StatelessWidget {
  const PlatformBandWidget({
    super.key,
    required this.name,
    required this.value,
    required this.least,
    required this.most,
    required this.step,
    required this.written,
    required this.onChanged,
    this.colours,
    this.knob,
  });

  final String name;
  final double value;
  final double least;
  final double most;
  final double step;
  final String Function(double value) written;
  final ValueChanged<double>? onChanged;

  /// What the band is painted with, from its beginning to its end. A band without colours is filled up to the knob.
  final List<Color>? colours;
  final Color? knob;

  double get _part =>
      most <= least ? 0 : ((value - least) / (most - least)).clamp(0, 1);

  double _stepped(double wanted) =>
      (least + ((wanted - least) / step).round() * step).clamp(least, most);

  void _moveTo(double value) {
    final double to = _stepped(value);
    if (to != this.value) onChanged?.call(to);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isFromTheRight = Directionality.of(context) == TextDirection.rtl;

    return Semantics(
      slider: true,
      enabled: onChanged != null,
      label: name,
      value: written(value),
      increasedValue: written(_stepped(value + step)),
      decreasedValue: written(_stepped(value - step)),
      onIncrease: onChanged == null ? null : () => _moveTo(value + step),
      onDecrease: onChanged == null ? null : () => _moveTo(value - step),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          void at(Offset place) {
            const double edge = _BandPainter.knobSize / 2;
            final double part =
                ((place.dx - edge) / (room.maxWidth - edge * 2)).clamp(0, 1);
            _moveTo(
                least + (isFromTheRight ? 1 - part : part) * (most - least));
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: onChanged == null
                ? null
                : (TapUpDetails tap) => at(tap.localPosition),
            onHorizontalDragUpdate: onChanged == null
                ? null
                : (DragUpdateDetails drag) => at(drag.localPosition),
            child: SizedBox(
              height: LavkooShape.touch,
              width: double.infinity,
              child: CustomPaint(
                painter: _BandPainter(
                  part: isFromTheRight ? 1 - _part : _part,
                  isFromTheRight: isFromTheRight,
                  colours:
                      isFromTheRight ? colours?.reversed.toList() : colours,
                  rest: palette.border,
                  full: palette.accent,
                  knob: knob ?? palette.surface,
                  edge: palette.strongBorder,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The name of a band with what it stands at, and the band under it.
class PlatformNamedBand extends StatelessWidget {
  const PlatformNamedBand({super.key, required this.band});

  final PlatformBandWidget band;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ExcludeSemantics(
            child: Row(children: <Widget>[
              Expanded(
                  child: Text(band.name,
                      style:
                          LavkooType.small.copyWith(color: palette.mutedText))),
              Text(band.written(band.value),
                  textDirection: TextDirection.ltr,
                  style: LavkooType.figure(17, color: palette.text)),
            ]),
          ),
          band,
        ]);
  }
}

class _BandPainter extends CustomPainter {
  const _BandPainter({
    required this.part,
    required this.isFromTheRight,
    required this.colours,
    required this.rest,
    required this.full,
    required this.knob,
    required this.edge,
  });

  static const double knobSize = 28;

  final double part;
  final bool isFromTheRight;
  final List<Color>? colours;
  final Color rest;
  final Color full;
  final Color knob;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.height / 2;
    final double x = knobSize / 2 + part * (size.width - knobSize);
    final double thick = colours == null ? 6 : 16;
    final Rect all =
        Rect.fromLTRB(0, middle - thick / 2, size.width, middle + thick / 2);
    final Radius round = Radius.circular(thick / 2);
    if (colours case final List<Color> colours) {
      canvas.drawRRect(RRect.fromRectAndRadius(all, round),
          Paint()..shader = LinearGradient(colors: colours).createShader(all));
    } else {
      canvas
        ..drawRRect(RRect.fromRectAndRadius(all, round), Paint()..color = rest)
        ..drawRRect(
            RRect.fromRectAndRadius(
                isFromTheRight
                    ? Rect.fromLTRB(x, all.top, all.right, all.bottom)
                    : Rect.fromLTRB(all.left, all.top, x, all.bottom),
                round),
            Paint()..color = full);
    }
    final Offset at = Offset(x, middle);
    canvas
      ..drawCircle(at, knobSize / 2, Paint()..color = Colors.white)
      ..drawCircle(at, knobSize / 2 - 4, Paint()..color = knob)
      ..drawCircle(
          at,
          knobSize / 2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = edge);
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.part != part ||
      old.colours != colours ||
      old.knob != knob ||
      old.full != full ||
      old.rest != rest;
}
