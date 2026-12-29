import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_lamp_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What waits for a hand, in the one lit card of a page, and beside it in the shade up to two things that
/// wait after it. In large letters they lie under it.
class LavkooWaitingWidget extends StatelessWidget {
  const LavkooWaitingWidget({
    super.key,
    required this.figure,
    required this.words,
    required this.onTap,
    this.after = const <LavkooCountPillWidget>[],
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  }) : assert(after.length <= 2);

  final String figure;
  final String words;
  final VoidCallback onTap;
  final List<LavkooCountPillWidget> after;
  final EdgeInsetsGeometry margin;

  /// Of the row, unless its words need more.
  static const double height = LavkooCountPillWidget.height * 2 + _gap;
  static const double _gap = 9;
  static const int _shortFigure = 3;

  @override
  Widget build(BuildContext context) {
    final Widget card =
        LavkooLampCardWidget(figure: figure, words: words, onTap: onTap);
    final bool isInLargeLetters =
        MediaQuery.textScalerOf(context).scale(1) > 1.2;

    return Padding(
      padding: margin,
      child: isInLargeLetters
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: <Widget>[card, ...after])
          : _sideBySide(card),
    );
  }

  Widget _sideBySide(Widget card) {
    final bool hasLongFigures = after
        .any((LavkooCountPillWidget pill) => pill.figure.length > _shortFigure);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: height),
      // As tall as the longer side needs, so that no word is cut.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: <Widget>[
            Expanded(flex: 31, child: card),
            if (after.isNotEmpty)
              Expanded(
                flex: hasLongFigures ? 31 : 26,
                child: Column(spacing: _gap, children: <Widget>[
                  for (final LavkooCountPillWidget pill in after)
                    Expanded(child: pill),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

/// In the place of a `LavkooWaitingWidget` when nothing waits.
class LavkooNothingWaitsWidget extends StatelessWidget {
  const LavkooNothingWaitsWidget({
    super.key,
    required this.words,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  final String words;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) => LavkooCardWidget(
        margin: margin,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(children: <Widget>[
          const LavkooStateMark(LavkooState.delivered, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(words,
                style: LavkooType.label
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
        ]),
      );
}
