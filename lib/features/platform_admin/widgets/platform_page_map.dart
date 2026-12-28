import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The front page of the shop in a few strokes, with the place that is meant lit in it, or holding its picture.
class PlatformPageMap extends StatelessWidget {
  const PlatformPageMap(
      {super.key, required this.place, this.width = 52, this.picture});

  /// The place of a banner, or the part of a page a campaign dresses, as the server names it.
  final String? place;
  final double width;

  /// Hangs in the place that is meant.
  final Widget? picture;

  static const double _tall = 1.72;

  /// Each place as a part of the page: from the left, from the top, its width and its height.
  static const Map<String, Rect> _places = <String, Rect>{
    'Main Banner': Rect.fromLTWH(.1, .15, .8, .24),
    'Home Promo Banner': Rect.fromLTWH(.1, .43, .8, .11),
    'Main Section Banner': Rect.fromLTWH(.1, .58, .8, .15),
    'Footer Banner': Rect.fromLTWH(.1, .77, .8, .13),
    'Popup Banner': Rect.fromLTWH(.2, .3, .6, .36),
    'home': Rect.fromLTWH(.1, .15, .8, .75),
    'header': Rect.fromLTWH(.1, .05, .8, .08),
    'footer': Rect.fromLTWH(.1, .86, .8, .09),
  };

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Size size = Size(width, width * _tall);
    final Rect? hung = picture == null ? null : _places[place];

    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: size,
        child: CustomPaint(
          painter: _PagePainter(
            lit: _places[place],
            isOver: place == 'Popup Banner',
            page: palette.surfaceAlt,
            line: palette.strongBorder,
            quiet: palette.border,
            light: palette.badge,
          ),
          child: hung == null
              ? null
              : Stack(children: <Widget>[
                  Positioned.fromRect(
                    rect: _on(size, hung),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(width * .035),
                        child: picture),
                  ),
                ]),
        ),
      ),
    );
  }
}

Rect _on(Size size, Rect part) => Rect.fromLTWH(part.left * size.width,
    part.top * size.height, part.width * size.width, part.height * size.height);

class _PagePainter extends CustomPainter {
  const _PagePainter(
      {required this.lit,
      required this.isOver,
      required this.page,
      required this.line,
      required this.quiet,
      required this.light});

  final Rect? lit;

  /// Whether the place lies over the page instead of in it.
  final bool isOver;
  final Color page;
  final Color line;
  final Color quiet;
  final Color light;

  static const List<Rect> _parts = <Rect>[
    Rect.fromLTWH(.1, .06, .3, .035),
    Rect.fromLTWH(.72, .06, .18, .035),
    Rect.fromLTWH(.1, .15, .8, .24),
    Rect.fromLTWH(.1, .43, .37, .11),
    Rect.fromLTWH(.53, .43, .37, .11),
    Rect.fromLTWH(.1, .58, .8, .15),
    Rect.fromLTWH(.1, .77, .8, .13),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final RRect sheet = RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(.75), Radius.circular(size.width * .13));
    final Radius soft = Radius.circular(size.width * .035);
    canvas.drawRRect(sheet, Paint()..color = page);
    for (final Rect part in _parts) {
      canvas.drawRRect(RRect.fromRectAndRadius(_on(size, part), soft),
          Paint()..color = quiet.withValues(alpha: isOver ? .45 : 1));
    }
    if (lit case final Rect place) {
      final RRect spot = RRect.fromRectAndRadius(_on(size, place), soft);
      canvas.drawRRect(
          spot,
          Paint()
            ..color = light.withValues(alpha: .4)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * .07));
      canvas.drawRRect(spot, Paint()..color = light);
    }
    canvas.drawRRect(
        sheet,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = line);
  }

  @override
  bool shouldRepaint(_PagePainter old) =>
      old.lit != lit ||
      old.isOver != isOver ||
      old.page != page ||
      old.light != light;
}
