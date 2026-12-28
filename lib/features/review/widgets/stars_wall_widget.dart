import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What the buyers think, before a word is read: the stars they gave on average, and how many gave how
/// many. A line that is pressed leaves only the reviews with that many stars; pressed again, all are back.
class StarsWallWidget extends StatelessWidget {
  const StarsWallWidget(
      {super.key,
      required this.reviews,
      required this.chosen,
      required this.onChosen});

  final List<ReviewModel> reviews;

  /// From 1 to 5, or nothing while all are shown.
  final int? chosen;
  final ValueChanged<int?> onChosen;

  int _with(int stars) => reviews
      .where((ReviewModel review) => (review.rating ?? 0).round() == stars)
      .length;

  @override
  Widget build(BuildContext context) {
    final double average = reviews.fold<double>(
            0, (double sum, ReviewModel review) => sum + (review.rating ?? 0)) /
        reviews.length;

    return LavkooStageWidget(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
      child: Row(children: <Widget>[
        _Average(average: average, count: reviews.length),
        const SizedBox(width: 18),
        Expanded(
          child: Column(children: <Widget>[
            for (int stars = 5; stars >= 1; stars--)
              _Line(
                stars: stars,
                count: _with(stars),
                of: reviews.length,
                isQuiet: chosen != null && chosen != stars,
                isChosen: chosen == stars,
                onTap: () => onChosen(chosen == stars ? null : stars),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _Average extends StatelessWidget {
  const _Average({required this.average, required this.count});

  final double average;
  final int count;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      LavkooCountWidget(average.toStringAsFixed(1), size: 54),
      const SizedBox(height: 4),
      LavkooStarsWidget(rating: average, size: 15),
      const SizedBox(height: 8),
      Text('${getTranslated('reviews', context)}: $count',
          style: LavkooType.note
              .copyWith(fontSize: 13, color: palette.secondText)),
    ]);
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.stars,
    required this.count,
    required this.of,
    required this.isQuiet,
    required this.isChosen,
    required this.onTap,
  });

  final int stars;
  final int count;
  final int of;
  final bool isQuiet;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      selected: isChosen,
      label: '$stars / 5: $count',
      excludeSemantics: true,
      button: true,
      child: LavkooPressWidget(
        onTap: count == 0 ? null : onTap,
        child: AnimatedOpacity(
          duration: LavkooMotion.of(context).duration,
          opacity: isQuiet ? .4 : 1,
          child: SizedBox(
            height: 30,
            child: Row(children: <Widget>[
              SizedBox(
                width: 14,
                child: Text('$stars',
                    textAlign: TextAlign.center,
                    style: LavkooType.figure(13,
                        weight: 600, color: palette.secondText)),
              ),
              const SizedBox(width: 3),
              Icon(Icons.star_rounded, size: 14, color: palette.accent),
              const SizedBox(width: 8),
              Expanded(
                child: LavkooSplitBarWidget(height: 7, parts: <(int, Color)>[
                  (count, isChosen ? palette.accentBright : palette.accent),
                  (of - count, palette.strongFill),
                ]),
              ),
              SizedBox(
                width: 34,
                child: Text('$count',
                    textAlign: TextAlign.center,
                    style: LavkooType.figure(13,
                        weight: 600, color: palette.text)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
