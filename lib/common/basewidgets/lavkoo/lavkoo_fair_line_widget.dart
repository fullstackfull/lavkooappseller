import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Words at the start of a line and a figure at its end. Each may have half of the line, and what one does not need the other
/// gets, so that no words are broken beside an empty space. Both stand on the line of their first row; something without
/// letters stands in the middle.
class LavkooFairLineWidget extends MultiChildRenderObjectWidget {
  LavkooFairLineWidget(
      {super.key, required Widget words, required Widget figure})
      : super(children: <Widget>[words, figure]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFairLine(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFairLine).direction = Directionality.of(context);
}

class _Place extends ContainerBoxParentData<RenderBox> {}

class _RenderFairLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  _RenderFairLine(this._direction);

  static const double _gap = 12;

  TextDirection _direction;
  set direction(TextDirection direction) {
    if (direction == _direction) return;
    _direction = direction;
    markNeedsLayout();
  }

  RenderBox get _words => firstChild!;
  RenderBox get _figure => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  double _roomOfTheFigure(double width) {
    final double room = math.max(0, width - _gap);
    final double words = _words.getMaxIntrinsicWidth(double.infinity);
    final double figure = _figure.getMaxIntrinsicWidth(double.infinity);

    return math.min(figure, math.max(room / 2, room - words));
  }

  ({Size size, Offset words, Offset figure}) _arranged(
      BoxConstraints constraints,
      ChildLayouter layout,
      ChildBaselineGetter baselineOf) {
    final double width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : getMaxIntrinsicWidth(double.infinity);
    final BoxConstraints ofFigure =
        BoxConstraints(maxWidth: _roomOfTheFigure(width));
    final Size figure = layout(_figure, ofFigure);
    final BoxConstraints ofWords =
        BoxConstraints(maxWidth: math.max(0, width - _gap - figure.width));
    final Size words = layout(_words, ofWords);

    final double? lineOfWords =
        baselineOf(_words, ofWords, TextBaseline.alphabetic);
    final double? lineOfFigure =
        baselineOf(_figure, ofFigure, TextBaseline.alphabetic);
    final double higher = math.max(words.height, figure.height);
    final bool haveLetters = lineOfWords != null && lineOfFigure != null;
    final double wordsDown = haveLetters
        ? math.max(0, lineOfFigure - lineOfWords)
        : (higher - words.height) / 2;
    final double figureDown = haveLetters
        ? math.max(0, lineOfWords - lineOfFigure)
        : (higher - figure.height) / 2;
    final bool isFromTheRight = _direction == TextDirection.rtl;

    return (
      size: constraints.constrain(Size(width,
          math.max(wordsDown + words.height, figureDown + figure.height))),
      words: Offset(isFromTheRight ? width - words.width : 0, wordsDown),
      figure: Offset(isFromTheRight ? 0 : width - figure.width, figureDown),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _words.getMinIntrinsicWidth(height) +
      _gap +
      _figure.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _words.getMaxIntrinsicWidth(height) +
      _gap +
      _figure.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _arranged(constraints,
          ChildLayoutHelper.dryLayoutChild, ChildLayoutHelper.getDryBaseline)
      .size;

  @override
  void performLayout() {
    final ({Size size, Offset words, Offset figure}) places = _arranged(
        constraints,
        ChildLayoutHelper.layoutChild,
        ChildLayoutHelper.getBaseline);
    size = places.size;
    (_words.parentData! as _Place).offset = places.words;
    (_figure.parentData! as _Place).offset = places.figure;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
