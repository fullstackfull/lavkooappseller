import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_shell.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Has a sheet rise over the page on a soft spring, clear of the keyboard and the top of the screen,
/// and go away on a quicker one. Returns what the sheet was closed with.
///
/// It wears the light of the app and not of the pane it was opened from: the stage is dark by day as
/// well, and what is asked from there is not.
Future<T?> showLavkooSheet<T>(BuildContext context, WidgetBuilder builder) {
  final NavigatorState navigator = Navigator.of(context);

  return navigator.push(_LavkooSheetRoute<T>(
    builder: (BuildContext context) =>
        LavkooSheetShell(child: Builder(builder: builder)),
    barrierLabel: MaterialLocalizations.of(context).scrimLabel,
    veil: LavkooLight.of(navigator.context).veil,
    isReduced: LavkooMotion.isReducedByDevice(context),
  ));
}

class _LavkooSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _LavkooSheetRoute({
    required super.builder,
    required super.barrierLabel,
    required Color veil,
    required this.isReduced,
  }) : super(
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const RoundedRectangleBorder(),
          modalBarrierColor: veil,
          sheetAnimationStyle: AnimationStyle(
            duration: isReduced ? Duration.zero : LavkooMotion.lightOut,
            reverseDuration: isReduced ? Duration.zero : LavkooMotion.lightOut,
            curve: Curves.linear,
            reverseCurve: Curves.linear,
          ),
        );

  final bool isReduced;

  @override
  Simulation? createSimulation({required bool forward}) => isReduced
      ? null
      : SpringSimulation(forward ? LavkooMotion.soft : LavkooMotion.tight,
          controller!.value, forward ? 1 : 0, 0,
          tolerance: const Tolerance(distance: .001, velocity: .01),
          snapToEnd: true);
}
