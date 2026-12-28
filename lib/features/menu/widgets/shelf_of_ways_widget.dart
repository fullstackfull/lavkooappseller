import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/domain/way_of_the_app.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Ways that have to do with goods, standing in niches on the boards of a shelf with their names under the board.
class ShelfOfWaysWidget extends StatelessWidget {
  const ShelfOfWaysWidget({super.key, required this.ways});

  final List<WayOfTheApp> ways;

  static const double _place = 82;
  static const double _gap = 10;
  static const double _niche = 66;
  static const double _board = 7;

  @override
  Widget build(BuildContext context) {
    final double grown = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final int onABoard =
          ((room.maxWidth + _gap) / (_place * grown.clamp(1, 1.5) + _gap))
              .floor()
              .clamp(2, 6);
      final double width = (room.maxWidth - _gap * (onABoard - 1)) / onABoard;

      return Column(spacing: 18, children: <Widget>[
        for (int first = 0; first < ways.length; first += onABoard)
          Stack(children: <Widget>[
            const PositionedDirectional(
              top: _niche,
              start: 0,
              end: 0,
              height: _board,
              child: _BoardOfAShelf(),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: <Widget>[
                for (final WayOfTheApp way in ways.skip(first).take(onABoard))
                  SizedBox(width: width, child: _way(context, way, width)),
              ],
            ),
          ]),
      ]);
    });
  }

  Widget _way(BuildContext context, WayOfTheApp way, double width) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: way.onTap,
      child: Column(children: <Widget>[
        LavkooNicheWidget(
          width: width - 14,
          height: _niche,
          foot: 0,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Icon(way.icon, size: 27, color: palette.primary),
          ),
        ),
        const SizedBox(height: _board + 8),
        Text(way.word,
            textAlign: TextAlign.center,
            style: LavkooType.words(13.5, FontWeight.w500, palette.text)
                .copyWith(height: 1.3)),
      ]),
    );
  }
}

/// The board things stand on, with the shadow it throws on the wall.
class _BoardOfAShelf extends StatelessWidget {
  const _BoardOfAShelf();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(palette.strongFill, palette.background),
        borderRadius: BorderRadius.circular(3),
        border: Border(top: BorderSide(color: palette.strongBorder)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
              color: Color(0x2E062A1E), blurRadius: 12, offset: Offset(0, 8)),
        ],
      ),
    );
  }
}
