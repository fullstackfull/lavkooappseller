import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_cut.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// What a pane is made of.
enum LavkooPaneKind {
  /// Glass lit from the lamp in the ceiling: what a group of facts lies on.
  pane,

  /// A piece of the night, by day as well: what leads a page.
  stage,

  /// Solid sand light in both lights. One to a page.
  lamp,
}

/// Glass with a lit upper edge. The nearer a pane lies to the head of the page, the more of the lamp it
/// catches.
class LavkooPaneWidget extends StatefulWidget {
  const LavkooPaneWidget({
    super.key,
    required this.child,
    this.kind = LavkooPaneKind.pane,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.corner = LavkooShape.card,
    this.cut,
    this.outline,
    this.colour,
    this.edge,
    this.litBy,
    this.sweptBy,
    this.isClipped = false,
  });

  final Widget child;
  final LavkooPaneKind kind;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double corner;
  final LavkooCut? cut;

  /// Another outline than four round corners: a ticket, a strip of paper.
  final OutlinedBorder? outline;

  /// Instead of the glass, for a pane that warns or is chosen.
  final Color? colour;
  final Color? edge;

  /// The figure the pane is about. When it changes, the pane brightens and fades.
  final Object? litBy;

  /// What was asked for, such as a period. When it changes, a band of light crosses the pane.
  final Object? sweptBy;

  /// Whether the child ends where the pane ends. Only one that reaches to the edge needs it.
  final bool isClipped;

  @override
  State<LavkooPaneWidget> createState() => _LavkooPaneWidgetState();
}

class _LavkooPaneWidgetState extends State<LavkooPaneWidget>
    with TickerProviderStateMixin {
  AnimationController? _flash;
  AnimationController? _sweep;

  @override
  void didUpdateWidget(LavkooPaneWidget old) {
    super.didUpdateWidget(old);
    if (LavkooMotion.isReducedByDevice(context)) return;
    if (old.sweptBy != widget.sweptBy) {
      (_sweep ??= AnimationController(
              vsync: this, duration: LavkooMotion.sweep, value: 1))
          .forward(from: 0);
    } else if (old.litBy != widget.litBy) {
      (_flash ??= AnimationController(
              vsync: this, duration: LavkooMotion.flash, value: 1))
          .forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flash?.dispose();
    _sweep?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final OutlinedBorder shape = widget.outline ??
        LavkooCutBorder(radius: widget.corner, cut: widget.cut);
    final VoidCallback? onTap = widget.onTap;

    return Padding(
      padding: widget.margin,
      child: _LitBox(
        kind: widget.kind,
        shape: shape,
        corner: widget.corner,
        isWhole: widget.cut == null && widget.outline == null,
        light: LavkooLight.of(context),
        palette: LavkooPalette.of(context),
        direction: Directionality.of(context),
        colour: widget.colour,
        edge: widget.edge,
        flash: _flash,
        sweep: _sweep,
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: widget.isClipped ? Clip.antiAlias : Clip.none,
          child: onTap == null
              ? Padding(padding: widget.padding, child: widget.child)
              : Builder(
                  builder: (BuildContext pane) => InkWell(
                    customBorder: shape,
                    highlightColor: Colors.transparent,
                    onTap: () {
                      LavkooHaptics.light();
                      LavkooOpening.touched(pane);
                      onTap();
                    },
                    child:
                        Padding(padding: widget.padding, child: widget.child),
                  ),
                ),
        ),
      ),
    );
  }
}

class _LitBox extends SingleChildRenderObjectWidget {
  const _LitBox({
    required this.kind,
    required this.shape,
    required this.corner,
    required this.isWhole,
    required this.light,
    required this.palette,
    required this.direction,
    required this.colour,
    required this.edge,
    required this.flash,
    required this.sweep,
    required super.child,
  });

  final LavkooPaneKind kind;
  final OutlinedBorder shape;
  final double corner;

  /// Whether nothing is missing from its four round corners.
  final bool isWhole;
  final LavkooLight light;
  final LavkooPalette palette;
  final TextDirection direction;
  final Color? colour;
  final Color? edge;
  final AnimationController? flash;
  final AnimationController? sweep;

  @override
  _RenderLitBox createRenderObject(BuildContext context) =>
      _RenderLitBox(this, MediaQuery.sizeOf(context).height);

  @override
  void updateRenderObject(BuildContext context, _RenderLitBox renderObject) =>
      renderObject
        ..screen = MediaQuery.sizeOf(context).height
        ..look = this;
}

class _RenderLitBox extends RenderProxyBox {
  _RenderLitBox(this._look, this._screen);

  _LitBox _look;
  double _screen;

  set screen(double value) {
    if (value == _screen) return;
    _screen = value;
    markNeedsPaint();
  }

  set look(_LitBox value) {
    if (attached) _listen(isOn: false);
    _look = value;
    if (attached) _listen(isOn: true);
    markNeedsPaint();
  }

  void _listen({required bool isOn}) {
    for (final AnimationController? light in <AnimationController?>[
      _look.flash,
      _look.sweep,
    ]) {
      isOn
          ? light?.addListener(markNeedsPaint)
          : light?.removeListener(markNeedsPaint);
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _listen(isOn: true);
  }

  @override
  void detach() {
    _listen(isOn: false);
    super.detach();
  }

  static const Alignment _lampAtNoonLtr = Alignment(.28, 0);
  static const Alignment _lampAtNoonRtl = Alignment(-.28, 0);

  double get _lampX =>
      (_look.direction == TextDirection.rtl ? _lampAtNoonRtl : _lampAtNoonLtr)
          .alongSize(size)
          .dx;

  /// 1 under the lamp, a third of it at the foot of the page.
  double get _nearTheLamp {
    final double top = localToGlobal(Offset.zero).dy;
    return (1 - top / math.max(_screen, 1) * .8).clamp(.34, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return super.paint(context, offset);
    final Rect box = offset & size;
    final Path outline =
        _look.shape.getOuterPath(box, textDirection: _look.direction);
    final Canvas canvas = context.canvas;

    _paintShadow(canvas, box);
    _paintBody(canvas, box, outline);
    _paintFlash(canvas, box, outline);
    super.paint(context, offset);
    // A child with a layer of its own ends the canvas it was given.
    _paintSweep(context.canvas, box, outline);
    _paintEdge(context.canvas, box, outline);
  }

  void _paintShadow(Canvas canvas, Rect box) {
    final List<BoxShadow> shadows = _look.kind == LavkooPaneKind.lamp
        ? LavkooLight.night.lampShadow
        : _look.light.paneShadow;
    if (shadows.isEmpty) return;
    final RRect whole =
        RRect.fromRectAndRadius(box, Radius.circular(_look.corner));

    // Glass is seen through, and so is the hole in a corner: the shadow lies round the pane and never
    // under it.
    canvas
      ..save()
      ..clipPath(Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.inflate(90))
        ..addRRect(whole));
    for (final BoxShadow shadow in shadows) {
      canvas.drawRRect(whole.shift(shadow.offset).inflate(shadow.spreadRadius),
          shadow.toPaint());
    }
    canvas.restore();
  }

  void _paintBody(Canvas canvas, Rect box, Path outline) {
    final LavkooLight light = _look.light;
    final Color? colour = _look.colour;
    if (colour != null) {
      canvas.drawPath(outline, Paint()..color = colour);
      return;
    }

    switch (_look.kind) {
      case LavkooPaneKind.lamp:
        canvas.drawPath(
            outline,
            Paint()
              ..shader =
                  LavkooLight.lampOf(LavkooLight.sandLamp).createShader(box));
      case LavkooPaneKind.stage:
        canvas.drawPath(
            outline,
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const <double>[0, .5, 1],
                colors: light.stage,
              ).createShader(box));
        _pour(canvas, box, outline, light.stageAbove, -60, 430, .74);
        _pour(canvas, box, outline, light.stageBelow, box.height * 1.16,
            box.height * .95, .7,
            isOpposite: true);
      case LavkooPaneKind.pane:
        canvas.drawPath(
            outline, Paint()..shader = light.paneGradient.createShader(box));
        _pour(
            canvas,
            box,
            outline,
            light.paneLamp.withValues(alpha: light.paneLamp.a * _nearTheLamp),
            -120,
            460,
            .78);
    }
  }

  /// Light from a point over (or under) the pane, wider than it is high.
  void _pour(Canvas canvas, Rect box, Path outline, Color colour, double y,
      double reach, double ends,
      {bool isOpposite = false, PaintingStyle style = PaintingStyle.fill}) {
    if (colour.a == 0) return;
    const double wide = 1.55;
    final double x = box.left + (isOpposite ? box.width - _lampX : _lampX);
    final Offset middle = Offset(x, box.top + y);
    final Matrix4 stretch = Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..scaleByDouble(wide, 1, 1, 1)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);

    canvas.drawPath(
        outline,
        Paint()
          ..style = style
          ..shader = ui.Gradient.radial(
              middle,
              reach,
              <Color>[colour, colour.withValues(alpha: 0)],
              <double>[0, ends],
              TileMode.clamp,
              stretch.storage));
  }

  void _paintEdge(Canvas canvas, Rect box, Path outline) {
    final LavkooLight light = _look.light;
    final Path line = _look.isWhole
        ? (Path()
          ..addRRect(RRect.fromRectAndRadius(box, Radius.circular(_look.corner))
              .deflate(.5)))
        : outline;
    Paint stroke() => Paint()..style = PaintingStyle.stroke;

    final Color? edge = _look.edge;
    if (edge != null) {
      canvas.drawPath(line, stroke()..color = edge);
      return;
    }
    if (_look.kind == LavkooPaneKind.lamp) {
      canvas.drawPath(line, stroke()..color = const Color(0x99FFEECE));
      return;
    }

    final LavkooLight above =
        _look.kind == LavkooPaneKind.stage ? LavkooLight.night : light;
    canvas.drawPath(
        line,
        stroke()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const <double>[0, .42],
            colors: <Color>[above.edgeAbove, above.edgeBelow],
          ).createShader(box));
    _pour(
        canvas,
        box,
        line,
        above.edgeLamp.withValues(alpha: above.edgeLamp.a * _nearTheLamp),
        -120,
        520,
        .78,
        style: PaintingStyle.stroke);
  }

  void _paintFlash(Canvas canvas, Rect box, Path outline) {
    final AnimationController? flash = _look.flash;
    if (flash == null || !flash.isAnimating) return;
    final double time = flash.value;
    final double shine = time < .22
        ? time / .22
        : 1 - LavkooMotion.travel.transform((time - .22) / .78);
    final Color colour = _look.kind == LavkooPaneKind.stage
        ? LavkooLight.night.flash
        : _look.light.flash;
    _pour(
        canvas,
        box,
        outline,
        colour.withValues(alpha: colour.a * shine * 1.5),
        0,
        box.height * 1.1,
        .74);
  }

  void _paintSweep(Canvas canvas, Rect box, Path outline) {
    final AnimationController? sweep = _look.sweep;
    if (sweep == null || !sweep.isAnimating) return;
    const double band = 220;
    final double way = const Cubic(.35, .1, .25, 1).transform(sweep.value) *
            (box.width + band) -
        band;
    final double left = _look.direction == TextDirection.rtl
        ? box.right - way - band
        : box.left + way;
    final Color colour = _look.kind == LavkooPaneKind.stage
        ? LavkooLight.night.flash
        : _look.light.flash;
    final Rect light = Rect.fromLTWH(left, box.top, band, box.height);

    canvas
      ..save()
      ..clipPath(outline)
      ..drawRect(
          light,
          Paint()
            ..shader = LinearGradient(colors: <Color>[
              colour.withValues(alpha: 0),
              colour,
              colour,
              colour.withValues(alpha: 0),
            ], stops: const <double>[
              0,
              .45,
              .55,
              1
            ]).createShader(light))
      ..restore();
  }
}
