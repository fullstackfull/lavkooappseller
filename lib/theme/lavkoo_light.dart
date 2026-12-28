import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The light of the garden: what is a gradient, a glow or an edge and never a word.
///
/// [LavkooPalette] holds the plain colours. The two lights hold the same parts, so that a widget asks
/// for the part and never for the hour.
@immutable
class LavkooLight {
  const LavkooLight._({
    required this.ground,
    required this.fieldAbove,
    required this.fieldBelow,
    required this.pane,
    required this.paper,
    required this.paneShadow,
    required this.paneLamp,
    required this.edgeLamp,
    required this.edgeAbove,
    required this.edgeBelow,
    required this.stage,
    required this.stageAbove,
    required this.stageBelow,
    required this.flash,
    required this.lamp,
    required this.onLamp,
    required this.lampEdge,
    required this.lampShadow,
    required this.sheet,
    required this.glass,
    required this.glassEdge,
    required this.veil,
    required this.bar,
    required this.chosenBar,
    required this.liquid,
    required this.goal,
  });

  static const LavkooLight night = LavkooLight._(
    ground: <Color>[Color(0xFF051911), Color(0xFF03110B), Color(0xFF061C14)],
    fieldAbove: Color(0x1CE9BD80),
    fieldBelow: Color(0x38269670),
    pane: <Color>[Color(0x5C225842), Color(0x750E3123), Color(0x8F092419)],
    paper: <Color>[Color(0xFF0F2C20), Color(0xFF092117), Color(0xFF071D14)],
    paneShadow: <BoxShadow>[],
    paneLamp: Color(0x0DF0CD96),
    edgeLamp: Color(0xB3FAE2BA),
    edgeAbove: Color(0x2BC8E2D2),
    edgeBelow: Color(0x0DC8E2D2),
    stage: <Color>[Color(0x5C225842), Color(0x750E3123), Color(0x8F092419)],
    stageAbove: Color(0x0FF0CD96),
    stageBelow: Color(0x00000000),
    flash: Color(0x2BF6DCB0),
    lamp: sandLamp,
    onLamp: onSandLamp,
    lampEdge: Color(0x80FFEECE),
    lampShadow: <BoxShadow>[
      BoxShadow(
          color: Color(0x73E9BD80),
          blurRadius: 54,
          spreadRadius: -16,
          offset: Offset(0, 14)),
    ],
    sheet: <Color>[Color(0xFF174634), Color(0xFF123A2A)],
    glass: Color(0x9E103426),
    glassEdge: Color(0x33DCEEE2),
    veil: Color(0x9E010906),
    bar: <Color>[Color(0xFF3CC796), Color(0xFF17684C)],
    chosenBar: <Color>[Color(0xFFF8E8CC), Color(0xFFE3C294), Color(0xFFC9A77E)],
    liquid: <Color>[Color(0xFFB5F7DC), Color(0xFF3CC796), Color(0xFF135A42)],
    goal: <Color>[Color(0xFF1C7355), Color(0xFF3CC796)],
  );

  static const LavkooLight day = LavkooLight._(
    ground: <Color>[Color(0xFFEFF3E9), Color(0xFFE4ECE2), Color(0xFFD9E6DB)],
    fieldAbove: Color(0xB3FCE4BA),
    fieldBelow: Color(0xB8AACFB9),
    pane: <Color>[Color(0xF0FFFFFF), Color(0xD1F9FCF7), Color(0xC7F2F8F1)],
    paper: <Color>[Color(0xFFFEFEFE), Color(0xFFF6F9F4), Color(0xFFEFF6EE)],
    paneShadow: <BoxShadow>[
      BoxShadow(
          color: Color(0x4012462F),
          blurRadius: 36,
          spreadRadius: -26,
          offset: Offset(0, 26)),
      BoxShadow(color: Color(0x0D124630), blurRadius: 1, offset: Offset(0, 1)),
    ],
    paneLamp: Color(0x33FFECC8),
    edgeLamp: Color(0xFFFFFFFF),
    edgeAbove: Color(0xF2FFFFFF),
    edgeBelow: Color(0x1A124630),
    stage: <Color>[Color(0xFF0D3A29), Color(0xFF08291C), Color(0xFF062217)],
    stageAbove: Color(0x1FF0CD96),
    stageBelow: Color(0x57269670),
    flash: Color(0x57F0C882),
    lamp: <Color>[Color(0xFF11704E), Color(0xFF08553A), Color(0xFF053522)],
    onLamp: Color(0xFFF7F4EA),
    lampEdge: Color(0x29FFFFFF),
    lampShadow: <BoxShadow>[
      BoxShadow(
          color: Color(0x99053522),
          blurRadius: 40,
          spreadRadius: -18,
          offset: Offset(0, 26)),
    ],
    sheet: <Color>[Color(0xFFFFFFFF), Color(0xFFFBFDF9)],
    glass: Color(0xA8FFFFFF),
    glassEdge: Color(0xE6FFFFFF),
    veil: Color(0x610A3021),
    bar: <Color>[Color(0xFF2F9372), Color(0xFF9ED0BB)],
    chosenBar: <Color>[Color(0xFFA56B28), Color(0xFFC28D4C), Color(0xFFD8A665)],
    liquid: <Color>[Color(0xFF1F8D69), Color(0xFF0F7A5A), Color(0xFF0A4F3A)],
    goal: <Color>[Color(0xFF0A5C43), Color(0xFF2F9372)],
  );

  /// The one solid lit card of a page burns in sand by day as well.
  static const List<Color> sandLamp = <Color>[
    Color(0xFFF8E8CC),
    Color(0xFFE3C294),
    Color(0xFFC9A77E),
  ];
  static const Color onSandLamp = Color(0xFF0A2A1E);

  static LavkooLight of(BuildContext context) =>
      inBrightness(Theme.of(context).brightness);

  static LavkooLight inBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? night : day;

  final List<Color> ground;
  final Color fieldAbove;
  final Color fieldBelow;

  final List<Color> pane;

  /// [pane] where nothing may shine through: under a row that is pushed aside, behind a bar.
  final List<Color> paper;
  final List<BoxShadow> paneShadow;

  /// The light of the lamp in the ceiling on the face of a pane and on its upper edge.
  final Color paneLamp;
  final Color edgeLamp;
  final Color edgeAbove;
  final Color edgeBelow;

  /// The pane that leads a page: a piece of the night, by day as well.
  final List<Color> stage;
  final Color stageAbove;
  final Color stageBelow;

  /// What crosses a pane whose figures have changed.
  final Color flash;

  /// The main button and what is chosen.
  final List<Color> lamp;
  final Color onLamp;
  final Color lampEdge;
  final List<BoxShadow> lampShadow;

  final List<Color> sheet;
  final Color glass;
  final Color glassEdge;
  final Color veil;

  final List<Color> bar;
  final List<Color> chosenBar;

  /// The three depths of a liquid in a bottle, from its surface down.
  final List<Color> liquid;
  final List<Color> goal;

  LinearGradient get lampGradient => lampOf(lamp);

  LinearGradient get paneGradient => _downwards(pane);

  LinearGradient get paperGradient => _downwards(paper);

  static LinearGradient _downwards(List<Color> colors) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const <double>[0, .44, 1],
      colors: colors);

  LinearGradient get sheetGradient => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const <double>[0, .22],
      colors: sheet);

  LinearGradient get barGradient => LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: bar);

  LinearGradient get chosenBarGradient => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const <double>[0, .46, 1],
      colors: chosenBar);

  /// Lamplight falls from the upper left in every language: it is a lamp in the room, not a word.
  static LinearGradient lampOf(List<Color> colors) => LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      stops: const <double>[0, .46, 1],
      transform: const _Slanting(),
      colors: colors);
}

/// Lays a gradient that runs from left to right at a slope of sixty degrees and lets it reach both
/// corners exactly, whatever the box: on a disc as on a button as wide as the page.
class _Slanting extends GradientTransform {
  const _Slanting();

  static const double _slope = math.pi / 3;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final double reach =
        (bounds.width * math.cos(_slope) + bounds.height * math.sin(_slope)) /
            math.max(bounds.width, 1e-3);
    final Offset middle = bounds.center;

    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..rotateZ(_slope)
      ..scaleByDouble(reach, reach, 1, 1)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
  }
}
