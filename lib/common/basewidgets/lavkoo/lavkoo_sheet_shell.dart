import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The body of every sheet: a piece of glass that lies a finger's breadth inside the screen, round at
/// all four corners.
///
/// What fits is shown whole. What does not opens at two thirds of the screen, and rises to its full
/// height when its head is pulled up, when its content is scrolled, or when the keyboard comes.
class LavkooSheetShell extends StatefulWidget {
  const LavkooSheetShell({super.key, required this.child});

  final Widget child;

  static const double inset = 6;

  /// Whether the body is there already, so that it is drawn once however sheets are nested.
  static bool isAround(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InASheet>() != null;

  @override
  State<LavkooSheetShell> createState() => _LavkooSheetShellState();
}

class _LavkooSheetShellState extends State<LavkooSheetShell>
    with SingleTickerProviderStateMixin {
  static const double _low = .66;
  static const double _high = .92;

  /// 0 at two thirds, 1 at the full height.
  late final AnimationController _rise = AnimationController(vsync: this);
  double _screen = 1;

  double get _span => _screen * (_high - _low);

  @override
  void dispose() {
    _rise.dispose();
    super.dispose();
  }

  void _settle({required bool isHigh}) {
    if (_rise.value != (isHigh ? 1 : 0)) LavkooHaptics.light();
    if (LavkooMotion.isReducedByDevice(context)) {
      _rise.value = isHigh ? 1 : 0;
      return;
    }
    _rise.animateTo(isHigh ? 1 : 0,
        duration: LavkooMotion.lightOut, curve: LavkooMotion.curve);
  }

  void _pull(DragUpdateDetails finger) =>
      _rise.value -= finger.primaryDelta! / _span;

  void _letGo(DragEndDetails finger) {
    final double speed = finger.primaryVelocity ?? 0;
    _settle(isHigh: speed.abs() > 300 ? speed < 0 : _rise.value > .5);
  }

  bool _riseWhenRead(UserScrollNotification scroll) {
    if (scroll.metrics.axis == Axis.vertical &&
        scroll.direction == ScrollDirection.reverse &&
        _rise.value == 0) {
      _settle(isHigh: true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData screen = MediaQuery.of(context);
    final double keyboard = screen.viewInsets.bottom;
    _screen = screen.size.height;

    return Padding(
      padding: EdgeInsets.fromLTRB(LavkooSheetShell.inset, 0,
          LavkooSheetShell.inset, keyboard + LavkooSheetShell.inset),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: RawGestureDetector(
          gestures: <Type, GestureRecognizerFactory>{
            _UpwardDrag: GestureRecognizerFactoryWithHandlers<_UpwardDrag>(
              () => _UpwardDrag(isHigh: () => _rise.value > 0),
              (_UpwardDrag drag) => drag
                ..onUpdate = _pull
                ..onEnd = _letGo,
            ),
          },
          child: AnimatedBuilder(
            animation: _rise,
            builder: (BuildContext context, Widget? body) => _TwoHeights(
              most: _screen * _high,
              first: keyboard > 0
                  ? _screen * _high
                  : _screen * (_low + (_high - _low) * _rise.value),
              child: body!,
            ),
            child: NotificationListener<UserScrollNotification>(
              onNotification: _riseWhenRead,
              child: _Body(child: _InASheet(child: widget.child)),
            ),
          ),
        ),
      ),
    );
  }
}

class _InASheet extends InheritedWidget {
  const _InASheet({required super.child});

  @override
  bool updateShouldNotify(_InASheet old) => false;
}

class _Body extends StatelessWidget {
  const _Body({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final LavkooLight light = LavkooLight.of(context);
    const BorderRadius corners =
        BorderRadius.all(Radius.circular(LavkooShape.stage));

    return DecoratedBox(
      decoration:
          BoxDecoration(gradient: light.sheetGradient, borderRadius: corners),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
            borderRadius: corners, border: Border.all(color: light.glassEdge)),
        child: Material(
          type: MaterialType.transparency,
          clipBehavior: Clip.antiAlias,
          borderRadius: corners,
          child: child,
        ),
      ),
    );
  }
}

/// Lays its child out as high as it wants to be, up to [most]. A child that would want more gets
/// [first] instead.
class _TwoHeights extends SingleChildRenderObjectWidget {
  const _TwoHeights(
      {required this.most, required this.first, required super.child});

  final double most;
  final double first;

  @override
  _RenderTwoHeights createRenderObject(BuildContext context) =>
      _RenderTwoHeights(most, first);

  @override
  void updateRenderObject(
          BuildContext context, _RenderTwoHeights renderObject) =>
      renderObject.set(most, first);
}

class _RenderTwoHeights extends RenderProxyBox {
  _RenderTwoHeights(this._most, this._first);

  double _most;
  double _first;

  void set(double most, double first) {
    if (most == _most && first == _first) return;
    _most = most;
    _first = first;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final double room = math.min(_most, constraints.maxHeight);
    BoxConstraints upTo(double height) =>
        constraints.copyWith(minHeight: 0, maxHeight: height);

    child!.layout(upTo(room), parentUsesSize: true);
    if (child!.size.height >= room - .5 && _first < room) {
      child!.layout(upTo(_first), parentUsesSize: true);
    }
    size = child!.size;
  }
}

/// Takes a finger that goes up, and one that goes down only while the sheet stands higher than it
/// opened: everything else is left to the sheet itself, which goes away when it is pulled down.
class _UpwardDrag extends VerticalDragGestureRecognizer {
  _UpwardDrag({required this.isHigh});

  final bool Function() isHigh;

  @override
  bool hasSufficientGlobalDistanceToAccept(
          PointerDeviceKind pointerDeviceKind, double? deviceTouchSlop) =>
      (globalDistanceMoved < 0 || isHigh()) &&
      super.hasSufficientGlobalDistanceToAccept(
          pointerDeviceKind, deviceTouchSlop);
}
