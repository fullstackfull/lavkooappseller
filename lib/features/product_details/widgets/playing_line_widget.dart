import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/playing_time.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How far a film has come, the line a finger moves it along, and how long it is. It runs from the left in every language, as
/// a scale of time does.
class PlayingLineWidget extends StatelessWidget {
  const PlayingLineWidget({
    super.key,
    required this.at,
    required this.whole,
    required this.goTo,
    required this.palette,
    this.end,
  });

  final Duration at;
  final Duration whole;
  final ValueChanged<Duration> goTo;
  final LavkooPalette palette;

  /// The button behind the line.
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final bool isKnown = whole > Duration.zero;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: <Widget>[
        LavkooFigureText(playingTime(at),
            size: 16, color: palette.text, weight: 500),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              activeTrackColor: palette.accent,
              inactiveTrackColor: palette.strongFill,
              disabledInactiveTrackColor: palette.strongFill,
              thumbColor: palette.accent,
              disabledThumbColor: palette.strongFill,
              overlayColor: palette.accent.withValues(alpha: .16),
              thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 7, elevation: 0, pressedElevation: 0),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
            ),
            // It takes all the height it can get.
            child: SizedBox(
              height: LavkooShape.touch,
              child: Semantics(
                label: getTranslated('place_in_the_film', context),
                child: Slider(
                  value: isKnown
                      ? (at.inMilliseconds / whole.inMilliseconds)
                          .clamp(0, 1)
                          .toDouble()
                      : 0,
                  semanticFormatterCallback: (double part) =>
                      playingTime(whole * part),
                  onChanged:
                      isKnown ? (double part) => goTo(whole * part) : null,
                ),
              ),
            ),
          ),
        ),
        if (isKnown)
          LavkooFigureText(playingTime(whole),
              size: 16, color: palette.mutedText, weight: 500),
        if (end != null) ...<Widget>[const SizedBox(width: 8), end!],
      ]),
    );
  }
}
