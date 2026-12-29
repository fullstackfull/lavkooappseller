import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A clause of what is agreed beforehand: its number in the margin, what it is about, and the place where the shop writes its word.
class ClauseWidget extends StatelessWidget {
  const ClauseWidget(
      {super.key,
      required this.number,
      required this.words,
      required this.child,
      this.fault,
      this.isUnder = false});

  final int number;
  final String words;

  /// What was written, or the field to write it in.
  final Widget child;
  final String? fault;

  /// For a field that needs the whole line.
  final bool isUnder;

  static const double _margin = 26;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Widget clause = Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        SizedBox(
          width: _margin,
          child: Text('$number',
              style: LavkooType.figure(22, weight: 300, color: palette.accent)
                  .copyWith(height: 1.1)),
        ),
        Flexible(
          child: Text(words,
              style: LavkooType.words(14.5, FontWeight.w600, palette.text)
                  .copyWith(height: 1.45)),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (isUnder) ...<Widget>[
            clause,
            Padding(
                padding:
                    const EdgeInsetsDirectional.only(start: _margin, top: 10),
                child: child),
          ] else
            LavkooFairLineWidget(words: clause, figure: child),
          if (fault case final String fault)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding:
                    const EdgeInsetsDirectional.only(start: _margin, top: 6),
                child: Text(fault,
                    style: LavkooType.small.copyWith(color: palette.error)),
              ),
            ),
        ],
      ),
    );
  }
}

/// The word of the shop in a clause, and the empty line where there is none yet.
class WordOfAClauseWidget extends StatelessWidget {
  const WordOfAClauseWidget(
      {super.key, required this.word, this.isFigure = true});

  final String? word;
  final bool isFigure;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? word = this.word;
    if (word == null || word.isEmpty) {
      return Container(
        width: 74,
        height: 26,
        decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(color: palette.strongBorder, width: 1.2))),
      );
    }

    return Text(word,
        textAlign: TextAlign.end,
        style: isFigure
            ? LavkooType.figure(24, weight: 400, color: palette.text)
                .copyWith(height: 1.1)
            : LavkooType.words(14.5, FontWeight.w700, palette.text)
                .copyWith(height: 1.45));
  }
}
