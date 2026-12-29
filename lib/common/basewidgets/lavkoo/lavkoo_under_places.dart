import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// What stands under places of unequal width: each child as near to the middle of its own place as its neighbours let it. The
/// first begins where the row begins. When all of them together are wider than the row, they share it evenly.
class LavkooUnderPlaces extends MultiChildRenderObjectWidget {
  const LavkooUnderPlaces(
      {super.key, required this.middles, required super.children});

  /// The middles of the places, from the start of a row of this width.
  final List<double> Function(double width) middles;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnderPlaces(middles, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderUnderPlaces)
          .stand(middles, Directionality.of(context));
}

class _Place extends ContainerBoxParentData<RenderBox> {}

class _RenderUnderPlaces extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  _RenderUnderPlaces(this._middles, this._direction);

  static const double _gap = 8;

  List<double> Function(double width) _middles;
  TextDirection _direction;

  void stand(
      List<double> Function(double width) middles, TextDirection direction) {
    _middles = middles;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  List<Size> _sizes(double width, ChildLayouter layout) {
    final List<RenderBox> children = getChildrenAsList();
    final double free = width - _gap * (children.length - 1);
    final double wanted = children.fold(
        0,
        (double sum, RenderBox child) =>
            sum + child.getMaxIntrinsicWidth(double.infinity));
    final double most =
        math.max(0, wanted <= free ? free : free / children.length);

    return <Size>[
      for (final RenderBox child in children)
        layout(child, BoxConstraints(maxWidth: most)),
    ];
  }

  /// Where each child begins: first as far along as those after it allow, then clear of those before it.
  List<double> _starts(double width, List<Size> sizes) {
    final List<double> middles = _middles(width);
    final List<double> starts = <double>[
      for (final (int index, Size size) in sizes.indexed)
        index == 0 ? 0 : middles[index] - size.width / 2,
    ];
    double end = width;
    for (int index = sizes.length - 1; index > 0; index--) {
      starts[index] = math.min(starts[index], end - sizes[index].width);
      end = starts[index] - _gap;
    }
    for (int index = 1; index < sizes.length; index++) {
      starts[index] = math.max(
          starts[index], starts[index - 1] + sizes[index - 1].width + _gap);
    }
    return starts;
  }

  double _height(List<Size> sizes) => sizes.fold(
      0, (double height, Size size) => math.max(height, size.height));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size(
          constraints.maxWidth,
          _height(
              _sizes(constraints.maxWidth, ChildLayoutHelper.dryLayoutChild))));

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    final List<Size> sizes = _sizes(width, ChildLayoutHelper.layoutChild);
    final List<double> starts = _starts(width, sizes);
    for (final (int index, RenderBox child) in getChildrenAsList().indexed) {
      final double left = _direction == TextDirection.rtl
          ? width - starts[index] - sizes[index].width
          : starts[index];
      (child.parentData! as _Place).offset = Offset(left, 0);
    }
    size = constraints.constrain(Size(width, _height(sizes)));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
