import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How far a figure has moved since the period before: an arrow for the way, a colour for whether that
/// is good. For what went back, less is good.
class LavkooDeltaWidget extends StatelessWidget {
  const LavkooDeltaWidget({
    super.key,
    required this.change,
    required this.words,
    this.isLessBetter = false,
    this.against,
  });

  /// The change in per cent with the decimals the server gave it.
  LavkooDeltaWidget.percent({
    super.key,
    required this.change,
    this.isLessBetter = false,
    this.against,
  }) : words = percentOf(change);

  static String percentOf(num part) {
    final num size = part.abs();
    return '${size == size.roundToDouble() ? size.round() : size}%';
  }

  /// In per cent, as the server counted it. It decides the arrow and the colour and is not written.
  final num change;

  /// The change as it is read, without its sign.
  final String words;
  final bool isLessBetter;

  /// What it is measured against, written after it.
  final String? against;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isStill = change == 0;
    final bool isUp = change > 0;
    final bool isGood = isUp != isLessBetter;
    final (Color ink, Color ground) = isStill
        ? (palette.secondText, palette.strongFill)
        : isGood
            ? (palette.success, palette.successMark.withValues(alpha: .15))
            : (palette.error, palette.errorMark.withValues(alpha: .15));

    return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      Container(
        height: 24,
        padding: const EdgeInsetsDirectional.fromSTEB(6, 0, 9, 0),
        decoration: BoxDecoration(
            color: ground, borderRadius: BorderRadius.circular(12)),
        child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.ltr,
            children: <Widget>[
              if (!isStill)
                Icon(
                    isUp
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 14,
                    color: ink),
              const SizedBox(width: 3),
              Text(words,
                  textDirection: TextDirection.ltr,
                  semanticsLabel:
                      isStill ? words : (isUp ? '+$words' : '-$words'),
                  style: LavkooType.figure(12.5, weight: 600, color: ink)),
            ]),
      ),
      if (against != null) ...<Widget>[
        const SizedBox(width: 7),
        Flexible(
          child: Text(against!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LavkooType.note.copyWith(color: palette.secondText)),
        ),
      ],
    ]);
  }
}
