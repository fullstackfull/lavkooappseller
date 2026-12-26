import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_glass.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One place of the bottom bar.
class LavkooNavPlace {
  const LavkooNavPlace({required this.icon, required this.label});

  /// The image of the place, painted in the bar's own colours.
  final String icon;
  final String label;
}

/// The bottom bar: a slab of glass floating over the page, with one pill that slides to the page that
/// was chosen.
class LavkooNavBarWidget extends StatelessWidget {
  const LavkooNavBarWidget({
    super.key,
    required this.places,
    required this.currentIndex,
    required this.onTap,
  });

  final List<LavkooNavPlace> places;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double height = 64;
  static const double _gap = 10;
  static const double _corner = 28;

  @override
  Widget build(BuildContext context) {
    final LavkooMotion motion = LavkooMotion.of(context);
    final double inset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, inset > _gap ? inset : _gap),
      child: LavkooGlass(
        corners: BorderRadius.circular(_corner),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
            final double width = box.maxWidth / places.length;
            final double pill = (width - 8).clamp(48.0, 84.0);

            return Stack(children: <Widget>[
              AnimatedPositionedDirectional(
                duration: motion.duration,
                curve: LavkooMotion.curve,
                start: width * currentIndex + (width - pill) / 2,
                top: 6,
                bottom: 6,
                width: pill,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: LavkooPalette.of(context).primary,
                    borderRadius: BorderRadius.circular(_corner - 6),
                  ),
                ),
              ),
              Row(children: <Widget>[
                for (int index = 0; index < places.length; index++)
                  Expanded(
                    child: _Place(
                      place: places[index],
                      isSelected: index == currentIndex,
                      onTap: () => onTap(index),
                    ),
                  ),
              ]),
            ]);
          }),
        ),
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place(
      {required this.place, required this.isSelected, required this.onTap});

  final LavkooNavPlace place;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooMotion motion = LavkooMotion.of(context);
    final Color color = isSelected ? palette.onPrimary : palette.text;

    return Semantics(
      button: true,
      selected: isSelected,
      label: place.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        child: SizedBox(
          height: LavkooNavBarWidget.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedScale(
                scale: isSelected && motion.distance > 0 ? 1.08 : 1,
                duration: motion.duration,
                curve: LavkooMotion.curve,
                child: Image.asset(place.icon,
                    width: 22, height: 22, color: color),
              ),
              const SizedBox(height: 3),
              Padding(
                // Inside the pill, which is 4 narrower than its place on each side.
                padding: const EdgeInsets.symmetric(horizontal: 9),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    place.label,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      height: 1.25,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
