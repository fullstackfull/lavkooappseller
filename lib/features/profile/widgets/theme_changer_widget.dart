import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The light the app is seen in, as two windows side by side: the shop by day and the shop by night. The one looked through now is
/// framed.
class ThemeChangerWidget extends StatelessWidget {
  const ThemeChangerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController theme = Provider.of<ThemeController>(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(getTranslated('look_of_the_app', context)!,
                style: LavkooType.title
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
          const SizedBox(height: 14),
          Row(spacing: 14, children: <Widget>[
            for (final bool isNight in const <bool>[false, true])
              Expanded(
                child: _WindowOnTheShop(
                  isNight: isNight,
                  isChosen: theme.darkTheme == isNight,
                  onTap: theme.darkTheme == isNight ? null : theme.toggleTheme,
                ),
              ),
          ]),
        ]);
  }
}

class _WindowOnTheShop extends StatelessWidget {
  const _WindowOnTheShop(
      {required this.isNight, required this.isChosen, required this.onTap});

  final bool isNight;
  final bool isChosen;
  final VoidCallback? onTap;

  static const double _height = 118;
  static const BorderRadius _arch = BorderRadius.vertical(
      top: Radius.circular(70), bottom: Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name =
        getTranslated(isNight ? 'dark_theme' : 'light_theme', context)!;

    return Semantics(
      selected: isChosen,
      child: LavkooPressWidget(
        label: name,
        onTap: onTap,
        child: Column(spacing: 9, children: <Widget>[
          AnimatedContainer(
            duration: LavkooMotion.isReducedByDevice(context)
                ? Duration.zero
                : LavkooMotion.lightOut,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(74), bottom: Radius.circular(20)),
              border: Border.all(
                  color: isChosen ? palette.accent : palette.border,
                  width: isChosen ? 2.5 : 1),
            ),
            child: ClipRRect(
              borderRadius: _arch,
              child: CustomPaint(
                size: const Size.fromHeight(_height),
                painter: _TheShopOutside(isNight: isNight),
              ),
            ),
          ),
          Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: <Widget>[
                if (isChosen)
                  Icon(Icons.check_circle, size: 18, color: palette.accent),
                Flexible(
                  child: Text(name,
                      style: LavkooType.words(
                          15,
                          isChosen ? FontWeight.w800 : FontWeight.w500,
                          palette.text)),
                ),
              ]),
        ]),
      ),
    );
  }
}

/// The front of a small shop under the sun or under the moon, its window lit once it is dark.
class _TheShopOutside extends CustomPainter {
  const _TheShopOutside({required this.isNight});

  final bool isNight;

  @override
  void paint(Canvas canvas, Size size) {
    final LavkooLight light = isNight ? LavkooLight.night : LavkooLight.day;
    final LavkooPalette palette =
        isNight ? LavkooPalette.dark : LavkooPalette.light;
    final Rect all = Offset.zero & size;

    canvas.drawRect(
        all,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isNight
                ? light.stage
                : <Color>[const Color(0xFFFBF3E2), palette.background],
          ).createShader(all));

    final Offset lamp = Offset(size.width * .7, size.height * .28);
    canvas.drawCircle(
        lamp, 15, Paint()..color = LavkooLight.sandLamp[isNight ? 0 : 1]);
    if (isNight) {
      canvas.drawCircle(
          lamp.translate(-7, -4), 13, Paint()..color = light.stage.first);
    }

    final double ground = size.height - 14;
    final Rect house = Rect.fromLTRB(size.width / 2 - 38, size.height * .46,
        size.width / 2 + 38, ground);
    canvas.drawRect(
        Rect.fromLTRB(0, ground, size.width, size.height),
        Paint()
          ..color = isNight
              ? palette.background.withValues(alpha: .7)
              : palette.strongFill);
    canvas.drawRRect(
        RRect.fromRectAndCorners(house,
            topLeft: const Radius.circular(8),
            topRight: const Radius.circular(8)),
        Paint()..color = isNight ? const Color(0xFF1C4A38) : Colors.white);

    final Rect window =
        Rect.fromLTRB(house.left + 9, house.top + 20, house.left + 45, ground - 10);
    canvas.drawRRect(
        RRect.fromRectAndRadius(window, const Radius.circular(4)),
        Paint()
          ..color = isNight ? LavkooLight.sandLamp.first : palette.strongFill);
    canvas.drawRRect(
        RRect.fromRectAndCorners(
            Rect.fromLTRB(window.right + 7, house.top + 20, house.right - 8, ground),
            topLeft: const Radius.circular(9),
            topRight: const Radius.circular(9)),
        Paint()
          ..color = isNight ? LavkooPalette.dark.accent : LavkooLight.day.stage.first);

    // The awning, five cloths of it.
    const int cloths = 5;
    final double wide = (house.width + 8) / cloths;
    for (int i = 0; i < cloths; i++) {
      canvas.drawRRect(
          RRect.fromRectAndCorners(
              Rect.fromLTWH(house.left - 4 + i * wide, house.top, wide, 14),
              bottomLeft: Radius.circular(wide / 2),
              bottomRight: Radius.circular(wide / 2)),
          Paint()
            ..color =
                i.isEven ? LavkooPalette.dark.accent : LavkooLight.day.stage.first);
    }
  }

  @override
  bool shouldRepaint(_TheShopOutside old) => old.isNight != isNight;
}
