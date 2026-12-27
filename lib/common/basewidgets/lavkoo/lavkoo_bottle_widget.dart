import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_outline.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The five bottles of the shelf. A product keeps the same one everywhere, so that it is known again by
/// its shape; the shape says nothing about what is in it.
enum LavkooBottle {
  square(
    'M7 37a4 4 0 0 1 4-4h22a4 4 0 0 1 4 4v48a5 5 0 0 1-5 5H12a5 5 0 0 1-5-5Z',
    'M10.5 38a1.5 1.5 0 0 1 1.5-1.5h20a1.5 1.5 0 0 1 1.5 1.5v46a2.5 2.5 0 0 1-2.5 2.5H13a2.5 2.5 0 0 1-2.5-2.5Z',
    'M17 26h10v7H17Z',
    'M14 9.5a2.5 2.5 0 0 1 2.5-2.5h11a2.5 2.5 0 0 1 2.5 2.5V26H14Z',
    'M14 42v30',
    top: 36.5,
  ),
  round(
    'M22 50a20 20 0 0 1 11.6 36.3A9 9 0 0 1 28 90H16a9 9 0 0 1-5.6-3.7A20 20 0 0 1 22 50Z',
    'M22 53.5a16.5 16.5 0 0 1 9.6 29.9 6 6 0 0 1-4.1 3.1H16.5a6 6 0 0 1-4.1-3.1A16.5 16.5 0 0 1 22 53.5Z',
    'M18 42h8v9h-8Z',
    'M22 24a9 9 0 0 1 4.5 16.8V43h-9v-2.2A9 9 0 0 1 22 24Z',
    'M10 66a13 13 0 0 0-.5 9',
    top: 53.5,
  ),
  drop(
    'M12 45a8 8 0 0 1 5-7h10a8 8 0 0 1 5 7v40a5 5 0 0 1-5 5H17a5 5 0 0 1-5-5Z',
    'M15.5 46a5 5 0 0 1 2.5-4.5h8a5 5 0 0 1 2.5 4.5v38a2.5 2.5 0 0 1-2.5 2.5h-8a2.5 2.5 0 0 1-2.5-2.5Z',
    'M16 30h12v8H16Z',
    'M19 8.5a3 3 0 0 1 6 0L26.5 22H28v8H16v-8h1.5Z',
    'M18.5 48v26',
    top: 41.5,
  ),
  jar(
    'M5 67a3 3 0 0 1 3-3h28a3 3 0 0 1 3 3v17a6 6 0 0 1-6 6H11a6 6 0 0 1-6-6Z',
    'M8.5 67.5h27V83.5a3 3 0 0 1-3 3h-21a3 3 0 0 1-3-3Z',
    '',
    'M4 55a3 3 0 0 1 3-3h30a3 3 0 0 1 3 3v9H4Z',
    'M12 70v10',
    top: 67.5,
  ),
  pump(
    'M9 46a8 8 0 0 1 8-8h10a8 8 0 0 1 8 8v39a5 5 0 0 1-5 5H14a5 5 0 0 1-5-5Z',
    'M12.5 47a5.5 5.5 0 0 1 5.5-5.5h8a5.5 5.5 0 0 1 5.5 5.5v37a2.5 2.5 0 0 1-2.5 2.5H15a2.5 2.5 0 0 1-2.5-2.5Z',
    'M16 31h12v7H16Z',
    'M7 17a3 3 0 0 1 3-3h15a2 2 0 0 1 2 2v3h-3v12h-4V20H7Z',
    'M16 50v24',
    top: 41.5,
  );

  const LavkooBottle(
      this._glass, this._hollow, this._neck, this._cap, this._shine,
      {required this.top});

  final String _glass;
  final String _hollow;
  final String _neck;
  final String _cap;
  final String _shine;

  /// Where the hollow begins. Every hollow ends at [foot].
  final double top;

  static const double foot = 86.5;
  static const Size box = Size(44, 96);

  double get hollow => foot - top;

  static LavkooBottle ofProduct(int? id) =>
      values[(id ?? 0).abs() % values.length];
}

/// One bottle, and the light in it stands as high as the stock.
class LavkooBottleWidget extends StatelessWidget {
  const LavkooBottleWidget({
    super.key,
    required this.bottle,
    required this.level,
    required this.state,
    this.height = 97,
    this.follow,
  });

  final LavkooBottle bottle;

  /// From 0, empty, to 1, as much as a full shelf holds.
  final double level;
  final LavkooLevel state;
  final double height;

  /// Set while a finger holds the liquid: the level then is what this says, at once.
  final Animation<double>? follow;

  @override
  Widget build(BuildContext context) {
    final LavkooLight light = LavkooLight.of(context);
    final LavkooPalette palette = LavkooPalette.of(context);
    final Size size =
        Size(height * LavkooBottle.box.width / LavkooBottle.box.height, height);
    CustomPaint drawn(Animation<double> at) => CustomPaint(
        size: size,
        painter: LavkooBottlePainter(
            bottle: bottle,
            state: state,
            level: at,
            light: light,
            palette: palette));

    return ExcludeSemantics(
      child: follow != null
          ? drawn(follow!)
          : TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: level.clamp(0, 1)),
              duration: LavkooMotion.isReducedByDevice(context)
                  ? Duration.zero
                  : LavkooMotion.grow,
              curve: LavkooMotion.travel,
              builder: (BuildContext context, double at, Widget? child) =>
                  drawn(AlwaysStoppedAnimation<double>(at)),
            ),
    );
  }
}

class LavkooBottlePainter extends CustomPainter {
  LavkooBottlePainter({
    required this.bottle,
    required this.state,
    required this.level,
    required this.light,
    required this.palette,
  }) : super(repaint: level);

  final LavkooBottle bottle;
  final LavkooLevel state;
  final Animation<double> level;
  final LavkooLight light;
  final LavkooPalette palette;

  static final Map<String, Path> _drawn = <String, Path>{};

  static Path _path(String drawing) =>
      _drawn[drawing] ??= lavkooOutline(drawing);

  static const List<Color> _brass = <Color>[
    Color(0xFF9C7440),
    Color(0xFFF3D7A5),
    Color(0xFFC99B5C),
    Color(0xFF8A6433),
  ];

  bool get _isNight => identical(light, LavkooLight.night);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / LavkooBottle.box.width,
          size.height / LavkooBottle.box.height);
    if (state == LavkooLevel.gone) {
      _paintEmpty(canvas);
    } else {
      _paintPool(canvas);
      _paintGlass(canvas);
      _paintLiquid(canvas);
      _paintCap(canvas);
    }
    canvas.restore();
  }

  Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width
    ..color = color;

  /// The light that falls through the glass on the shelf.
  void _paintPool(Canvas canvas) {
    final Color colour = state == LavkooLevel.low
        ? palette.accent.withValues(alpha: .4)
        : palette.successMark.withValues(alpha: _isNight ? .3 : .22);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(22, 91), width: 50, height: 9),
        Paint()
          ..color = colour
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
  }

  void _paintGlass(Canvas canvas) {
    final Path glass = _path(bottle._glass);
    canvas
      ..drawPath(glass, Paint()..color = palette.text.withValues(alpha: .06))
      ..drawPath(
          glass,
          _line(state == LavkooLevel.low ? palette.accent : palette.mutedText,
              1.1));
  }

  void _paintLiquid(Canvas canvas) {
    final double height = bottle.hollow * level.value;
    if (height <= 0) return;
    final Rect liquid = Rect.fromLTRB(0, LavkooBottle.foot - height,
        LavkooBottle.box.width, LavkooBottle.foot + 1);

    canvas
      ..save()
      ..clipPath(_path(bottle._hollow))
      ..drawRect(
          liquid,
          Paint()
            ..shader = LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: state == LavkooLevel.low
                        ? <Color>[palette.accentBright, palette.accent]
                        : light.liquid)
                .createShader(liquid))
      ..drawRect(
          Rect.fromLTWH(0, liquid.top, LavkooBottle.box.width, 1.8),
          Paint()
            ..color =
                (_isNight ? const Color(0xFFEAFFF6) : const Color(0xFF8FD8BD))
                    .withValues(alpha: .85))
      ..restore();
  }

  void _paintCap(Canvas canvas) {
    if (bottle._neck.isNotEmpty) {
      final Path neck = _path(bottle._neck);
      canvas
        ..drawPath(neck, Paint()..color = palette.text.withValues(alpha: .1))
        ..drawPath(neck, _line(palette.mutedText, 1));
    }
    final Path cap = _path(bottle._cap);
    canvas
      ..drawPath(
          cap,
          Paint()
            ..shader = const LinearGradient(
                    stops: <double>[0, .3, .55, 1], colors: _brass)
                .createShader(cap.getBounds()))
      ..drawPath(_path(bottle._shine), _line(const Color(0x8CFFFFFF), 1.6));
  }

  void _paintEmpty(Canvas canvas) {
    final Path hollow = _path(bottle._hollow);
    canvas
      ..save()
      ..clipPath(hollow)
      ..drawRect(
          hollow.getBounds(),
          LavkooTexture.hatch(palette.errorMark.withValues(alpha: .5),
              line: 1.8, step: 5.6))
      ..restore();
    final Paint line = _line(palette.errorMark, 1.2)
      ..strokeCap = StrokeCap.butt;
    for (final String part in <String>[
      bottle._glass,
      bottle._neck,
      bottle._cap,
    ]) {
      if (part.isNotEmpty) canvas.drawPath(_dashed(part), line);
    }
  }

  static Path _dashed(String drawing) =>
      _drawn['- - $drawing'] ??= _cut(_path(drawing));

  static Path _cut(Path whole) {
    final Path pieces = Path();
    for (final metric in whole.computeMetrics()) {
      for (double at = 0; at < metric.length; at += 6) {
        pieces.addPath(metric.extractPath(at, at + 3), Offset.zero);
      }
    }
    return pieces;
  }

  @override
  bool shouldRepaint(LavkooBottlePainter old) =>
      old.bottle != bottle ||
      old.state != state ||
      old.level != level ||
      old.light != light;
}
