import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/glass_budget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A slab of clear, lit acrylic: the page shows through it softened, light falls across its face
/// and catches its bevelled edge, and it throws one soft shadow.
///
/// For the few things that float over a page -- the header of the home page, the bottom bar, a notice
/// -- and never for something there is one of per order or per product.
class LavkooGlass extends StatefulWidget {
  const LavkooGlass({
    super.key,
    required this.child,
    this.corners = const BorderRadius.all(Radius.circular(LavkooShape.glass)),
    this.strength = 1,
  });

  final Widget child;
  final BorderRadius corners;

  /// How much of the slab is there: 0 is bare page, for a header that gathers as the page scrolls.
  final double strength;

  static const double _blur = 14;
  static const double _opacity = .64;
  static const double _tintStrength = .6;
  static const double _reflection = .7;
  static const double _edge = .65;
  static const int _mostLiveLayers = 3;

  /// Without blur the page behind is sharp, and only a nearly solid slab keeps words readable on it.
  static const double _opacityWithoutBlur = .96;

  /// The brightness a page keeps behind a dark slab, so pale words stay readable over a white photo.
  static const double darkPaneBrightness = .48;

  @override
  State<LavkooGlass> createState() => _LavkooGlassState();
}

class _LavkooGlassState extends State<LavkooGlass> {
  GlassBudget get _budget => GlassBudget.instance;

  /// A phone set to high contrast or inverted colours gets a solid slab.
  bool _isGlass = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isGlass = !MediaQuery.highContrastOf(context) &&
        !MediaQuery.invertColorsOf(context);
    _askForBlur();
  }

  @override
  void didUpdateWidget(LavkooGlass old) {
    super.didUpdateWidget(old);
    _askForBlur();
  }

  /// Only a slab that can be seen counts: a covered route mutes its tickers, and a tab that is not
  /// the current one is invisible.
  void _askForBlur() {
    final isSeen = TickerMode.valuesOf(context).enabled &&
        Visibility.of(context) &&
        widget.strength > 0;
    isSeen && _isGlass ? _budget.show(this) : _budget.hide(this);
  }

  @override
  void dispose() {
    _budget.hide(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final LavkooPalette palette = LavkooPalette.of(context);

    return ListenableBuilder(
      listenable: _budget,
      builder: (BuildContext context, Widget? child) {
        final bool isLive =
            _isGlass && _budget.isLive(this, most: LavkooGlass._mostLiveLayers);

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: widget.corners,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: (isDark ? Colors.black : palette.text)
                    .withValues(alpha: (isDark ? .25 : .07) * widget.strength),
                blurRadius: 26,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: widget.corners,
            child: BackdropFilter(
              enabled: isLive && widget.strength > 0,
              filter: _frost(LavkooGlass._blur, isDark: isDark),
              child: CustomPaint(
                painter: GlassPainter(
                  corners: widget.corners,
                  body: _body(palette, isLive: isLive),
                  light: _isGlass
                      ? LavkooGlass._reflection *
                          widget.strength *
                          (isDark ? .3 : 1)
                      : 0,
                  edge: LavkooGlass._edge * widget.strength,
                  line: palette.border,
                  isDark: isDark,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: RepaintBoundary(child: widget.child),
    );
  }

  /// The colour of the slab itself.
  Color _body(LavkooPalette palette, {required bool isLive}) {
    if (!_isGlass) return palette.surface.withValues(alpha: widget.strength);

    final Color tinted = Color.lerp(
        palette.surface, palette.glassTint, LavkooGlass._tintStrength)!;
    final double opacity =
        isLive ? LavkooGlass._opacity : LavkooGlass._opacityWithoutBlur;

    return tinted.withValues(alpha: opacity * widget.strength);
  }

  static ui.ImageFilter _frost(double blur, {required bool isDark}) {
    final softened = ui.ImageFilter.blur(
        sigmaX: blur, sigmaY: blur, tileMode: TileMode.mirror);
    if (!isDark) return softened;

    const kept = LavkooGlass.darkPaneBrightness;
    return ui.ImageFilter.compose(
      outer: const ColorFilter.matrix(<double>[
        kept, 0, 0, 0, 0, //
        0, kept, 0, 0, 0, //
        0, 0, kept, 0, 0, //
        0, 0, 0, 1, 0, //
      ]),
      inner: softened,
    );
  }
}

/// The face and the edge of a slab. The light comes from the top left whatever the direction of the
/// page is read in: it is a lamp in the room, not a word.
@visibleForTesting
class GlassPainter extends CustomPainter {
  const GlassPainter({
    required this.corners,
    required this.body,
    required this.light,
    required this.edge,
    required this.line,
    required this.isDark,
  });

  final BorderRadius corners;
  final Color body;
  final double light;
  final double edge;
  final Color line;
  final bool isDark;

  static Color _white(double alpha) =>
      Colors.white.withValues(alpha: alpha.clamp(0, 1));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final box = Offset.zero & size;
    final slab = corners.toRRect(box);

    canvas.drawRRect(slab, Paint()..color = body);

    if (light > 0) {
      canvas.drawRRect(
        slab,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0, .32, .68, 1],
            colors: [
              _white(.5 * light),
              _white(.08 * light),
              _white(0),
              _white(.18 * light),
            ],
          ).createShader(box),
      );
    }

    if (edge > 0) {
      canvas
        ..drawRRect(
          slab.deflate(.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = line.withValues(alpha: (isDark ? .9 : .7) * edge),
        )
        ..drawRRect(
          slab.deflate(1.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: const [0, .3, .7, 1],
              colors: [
                _white((isDark ? .38 : .95) * edge),
                _white(.22 * edge),
                _white(.1 * edge),
                _white((isDark ? .26 : .75) * edge),
              ],
            ).createShader(box),
        );
    }
  }

  @override
  bool shouldRepaint(GlassPainter old) =>
      old.corners != corners ||
      old.body != body ||
      old.light != light ||
      old.edge != edge ||
      old.line != line ||
      old.isDark != isDark;
}
