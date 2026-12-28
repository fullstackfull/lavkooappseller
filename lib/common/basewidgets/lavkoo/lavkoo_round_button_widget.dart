import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// How much light a round button has of its own.
enum LavkooRoundLook {
  /// A breath of colour on whatever lies behind: the buttons at the head of a page.
  quiet,

  /// Lit: the button in the corner of the stage.
  lamp,

  /// A piece of the night on a lit card.
  dark,
}

/// A round button with a picture on it, that says what it does to whoever cannot see the picture.
class LavkooRoundButtonWidget extends StatelessWidget {
  const LavkooRoundButtonWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.look = LavkooRoundLook.quiet,
    this.size = 46,
    this.count,
    this.isBusy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final LavkooRoundLook look;
  final double size;

  /// How many things wait behind it. A small light and no figure: the figure stands on the page itself.
  final int? count;

  /// Its answer is on the way: it is not touched twice.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final (Decoration ground, Color ink) = switch (look) {
      LavkooRoundLook.quiet => (
          BoxDecoration(color: palette.fill, shape: BoxShape.circle),
          palette.text
        ),
      LavkooRoundLook.lamp => (
          BoxDecoration(
              gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
              shape: BoxShape.circle),
          LavkooLight.onSandLamp
        ),
      LavkooRoundLook.dark => (
          const BoxDecoration(
              color: LavkooLight.onSandLamp, shape: BoxShape.circle),
          LavkooPalette.dark.accentBright
        ),
    };
    final bool isWaiting = (count ?? 0) > 0;
    final VoidCallback? onTap = isBusy ? null : this.onTap;

    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: lavkooSpoken(<String?>[label, if (isWaiting) '$count']),
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: SizedBox.square(
          dimension: size,
          child: Material(
            type: MaterialType.transparency,
            child: Builder(
              builder: (BuildContext button) => Ink(
                decoration: ground,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  highlightColor: Colors.transparent,
                  splashColor: look == LavkooRoundLook.lamp
                      ? Colors.white54
                      : light.flash,
                  onTap: onTap == null
                      ? null
                      : () {
                          LavkooHaptics.light();
                          LavkooOpening.touched(button);
                          onTap();
                        },
                  child: Stack(children: <Widget>[
                    Center(
                        child: isBusy
                            ? LavkooBusyMarkWidget(size: size * .44, color: ink)
                            : Icon(icon,
                                size: size * .46,
                                color:
                                    onTap == null ? palette.mutedText : ink)),
                    if (isWaiting)
                      PositionedDirectional(
                        top: size * .22,
                        end: size * .25,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: palette.accent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: palette.background, width: 2)),
                          child: const SizedBox.square(dimension: 12),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
