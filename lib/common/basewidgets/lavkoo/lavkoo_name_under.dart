import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;

/// How names are set under places that stand side by side.
enum LavkooNamesUnder {
  /// Each under its own place, on two lines where it has two words.
  own,

  /// Every second one a line lower, so that each has the room of two places and no word is broken.
  inTurn,

  /// They do not fit in a row at all: the places have to stand under each other.
  nowhere;

  static LavkooNamesUnder fitting(
    BuildContext context, {
    required Iterable<String> names,
    required TextStyle style,
    required double place,
  }) {
    double widestWord = 0;
    double widestName = 0;
    for (final String name in names) {
      final TextPainter written = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      widestWord = math.max(widestWord, written.minIntrinsicWidth);
      widestName = math.max(widestName, written.width);
      written.dispose();
    }

    if (widestWord <= place - 4) return own;
    return widestName <= _roomInTurn(place) ? inTurn : nowhere;
  }

  static double _roomInTurn(double place) => place * 2 - 8;
}

/// The name under the [index]th of [count] places, each [place] wide. The outermost names grow towards
/// the middle and never over the edge of the page.
class LavkooNameUnder extends StatelessWidget {
  const LavkooNameUnder(
    this.name, {
    super.key,
    required this.set,
    required this.index,
    required this.count,
    required this.place,
    required this.style,
  });

  final String name;
  final LavkooNamesUnder set;
  final int index;
  final int count;
  final double place;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (set == LavkooNamesUnder.own) {
      return Text(name,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: style);
    }

    return Column(children: <Widget>[
      if (index.isOdd) Text('', style: style),
      OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        alignment: index == 0
            ? AlignmentDirectional.topStart
            : index == count - 1
                ? AlignmentDirectional.topEnd
                : Alignment.topCenter,
        minWidth: place,
        maxWidth: LavkooNamesUnder._roomInTurn(place),
        child: Text(name,
            maxLines: 1,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: style),
      ),
    ]);
  }
}
