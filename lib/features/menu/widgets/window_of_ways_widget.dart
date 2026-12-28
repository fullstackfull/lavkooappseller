import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/awning_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/domain/way_of_the_app.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Ways that have to do with the shop itself, as the lit panes of its window under the awning.
class WindowOfWaysWidget extends StatelessWidget {
  const WindowOfWaysWidget({super.key, required this.ways});

  final List<WayOfTheApp> ways;

  static const double _gap = 8;

  /// How much of the window the awning covers.
  static const double _under = 40;

  @override
  Widget build(BuildContext context) => Stack(children: <Widget>[
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AwningWidget.overTheSides),
          child: LavkooPaneWidget(
            padding: const EdgeInsets.fromLTRB(12, _under + 34, 12, 12),
            child: _panes(),
          ),
        ),
        const PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: IgnorePointer(child: AwningWidget(isOut: true)),
        ),
      ]);

  /// Three to a row; what is left over shares the whole width of the last one.
  Widget _panes() =>
      LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
        final double third = (room.maxWidth - 2 * _gap) / 3;
        final int inARow = _PaneOfGlass.widthOf(context, ways) > third ? 2 : 3;
        final int over = ways.length % inARow;

        return Column(spacing: _gap, children: <Widget>[
          if (over > 0) _row(ways.take(over)),
          for (int first = over; first < ways.length; first += inARow)
            _row(ways.skip(first).take(inARow)),
        ]);
      });

  Widget _row(Iterable<WayOfTheApp> ways) => IntrinsicHeight(
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: <Widget>[
              for (final WayOfTheApp way in ways)
                Expanded(child: _PaneOfGlass(way: way)),
            ]),
      );
}

/// One pane of the window with the light of the shop behind it.
class _PaneOfGlass extends StatelessWidget {
  const _PaneOfGlass({required this.way});

  final WayOfTheApp way;

  static const double _side = 6;
  static final TextStyle _letters =
      LavkooType.words(14, FontWeight.w700).copyWith(height: 1.3);

  /// How wide the panes have to be for none of their words to be broken.
  static double widthOf(BuildContext context, List<WayOfTheApp> ways) {
    final TextPainter word = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context));
    double widest = 0;
    for (final WayOfTheApp way in ways) {
      word
        ..text = TextSpan(text: way.word, style: _letters)
        ..layout();
      widest = math.max(widest, word.minIntrinsicWidth);
    }
    word.dispose();

    return widest + 2 * _side + 3;
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: way.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: _side, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.border),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: <Color>[
              palette.accent.withValues(alpha: .3),
              palette.accent.withValues(alpha: .04),
            ],
          ),
        ),
        child: Column(spacing: 7, children: <Widget>[
          Icon(way.icon, size: 25, color: palette.text),
          Text(way.word,
              textAlign: TextAlign.center,
              style: _letters.copyWith(color: palette.text)),
        ]),
      ),
    );
  }
}
