import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/glass_budget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Clear glass that floats: the page shows through it softened, and its upper edge catches the lamp.
///
/// For the few things that lie over a page -- the bar at its foot, a header that gathers as the page
/// scrolls -- and never for something there is one of per order or per product.
class LavkooGlass extends StatefulWidget {
  const LavkooGlass({
    super.key,
    required this.child,
    this.corners = const BorderRadius.all(Radius.circular(LavkooShape.glass)),
    this.strength = 1,
  });

  final Widget child;
  final BorderRadius corners;

  /// How much of the glass is there: 0 is bare page, for a header that gathers as the page scrolls.
  final double strength;

  static const double _blur = 18;
  static const int _mostLiveLayers = 3;

  /// Without blur the page behind is sharp, and only nearly solid glass keeps words readable on it.
  static const double _opacityWithoutBlur = .96;

  /// The brightness a page keeps behind glass by night, so pale words stay readable over a white photo.
  static const double _brightnessBehind = .48;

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
    final LavkooLight light = LavkooLight.of(context);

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
                color: const Color(0xFF000A06)
                    .withValues(alpha: (isDark ? .55 : .22) * widget.strength),
                blurRadius: 40,
                spreadRadius: -14,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: widget.corners,
            child: BackdropFilter(
              enabled: isLive && widget.strength > 0,
              filter: _frost(isDark: isDark),
              child: CustomPaint(
                painter: _GlassPainter(
                  corners: widget.corners,
                  body: _body(palette, light, isLive: isLive),
                  edge: light.glassEdge
                      .withValues(alpha: light.glassEdge.a * widget.strength),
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

  Color _body(LavkooPalette palette, LavkooLight light,
      {required bool isLive}) {
    if (!_isGlass) {
      return palette.surfaceOver.withValues(alpha: widget.strength);
    }

    return light.glass.withValues(
        alpha: (isLive ? light.glass.a : LavkooGlass._opacityWithoutBlur) *
            widget.strength);
  }

  static ui.ImageFilter _frost({required bool isDark}) {
    final ui.ImageFilter softened = ui.ImageFilter.blur(
        sigmaX: LavkooGlass._blur,
        sigmaY: LavkooGlass._blur,
        tileMode: TileMode.mirror);
    if (!isDark) return softened;

    const double kept = LavkooGlass._brightnessBehind;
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

class _GlassPainter extends CustomPainter {
  const _GlassPainter(
      {required this.corners, required this.body, required this.edge});

  final BorderRadius corners;
  final Color body;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect box = Offset.zero & size;
    final RRect glass = corners.toRRect(box);

    canvas
      ..drawRRect(glass, Paint()..color = body)
      ..drawRRect(
        glass.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[edge, edge.withValues(alpha: edge.a * .35)],
          ).createShader(box),
      );
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.corners != corners || old.body != body || old.edge != edge;
}
