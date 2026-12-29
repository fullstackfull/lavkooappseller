import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/domain/way_of_the_app.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Ways that have to do with money: the first of them as the card in the purse, those that move money beside it, and what is only
/// read on the paper under them.
class PurseOfWaysWidget extends StatelessWidget {
  const PurseOfWaysWidget(
      {super.key, required this.money, required this.reports});

  final List<WayOfTheApp> money;
  final List<WayOfTheApp> reports;

  @override
  Widget build(BuildContext context) {
    return Column(spacing: 12, children: <Widget>[
      if (money.isNotEmpty)
        IntrinsicHeight(
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: <Widget>[
                Expanded(flex: 5, child: _Card(way: money.first)),
                if (money.length > 1)
                  Expanded(
                    flex: 6,
                    child: Column(spacing: 10, children: <Widget>[
                      for (final WayOfTheApp way in money.skip(1))
                        Expanded(child: _Slip(way: way)),
                    ]),
                  ),
              ]),
        ),
      if (reports.isNotEmpty)
        LavkooPaperWidget(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: _reports(),
        ),
    ]);
  }

  /// Two to a line, with the fold of the paper between them.
  Widget _reports() =>
      LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
        final double grown = MediaQuery.textScalerOf(context).scale(1);
        final int inARow = room.maxWidth / grown < 250 ? 1 : 2;

        return Wrap(children: <Widget>[
          for (final WayOfTheApp way in reports)
            SizedBox(width: room.maxWidth / inARow, child: _ReadOnly(way: way)),
        ]);
      });
}

/// The way taken most often, as a card of the house.
class _Card extends StatelessWidget {
  const _Card({required this.way});

  final WayOfTheApp way;

  @override
  Widget build(BuildContext context) => LavkooPaneWidget(
        kind: LavkooPaneKind.stage,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        onTap: way.onTap,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: LavkooSceneWidget(LavkooScene.card, size: 92),
              ),
              Row(spacing: 8, children: <Widget>[
                Icon(way.icon,
                    size: 22, color: LavkooPalette.dark.accentBright),
                Expanded(
                  child: Text(way.word,
                      style: LavkooType.words(
                          17, FontWeight.w800, LavkooPalette.dark.text)),
                ),
              ]),
            ]),
      );
}

/// A way that moves money, as a slip beside the card.
class _Slip extends StatelessWidget {
  const _Slip({required this.way});

  final WayOfTheApp way;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      corner: LavkooShape.inner,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      onTap: way.onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(spacing: 11, children: <Widget>[
          Icon(way.icon, size: 22, color: palette.primary),
          Expanded(
            child: Text(way.word,
                style: LavkooType.words(15, FontWeight.w700, palette.text)
                    .copyWith(height: 1.3)),
          ),
        ]),
      ),
    );
  }
}

/// Something that is only read, as a line of a paper.
class _ReadOnly extends StatelessWidget {
  const _ReadOnly({required this.way});

  final WayOfTheApp way;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: way.onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LavkooShape.touch),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(spacing: 9, children: <Widget>[
            Icon(way.icon, size: 20, color: palette.mutedText),
            Expanded(
              child: Text(way.word,
                  style: LavkooType.words(14, FontWeight.w500, palette.text)
                      .copyWith(height: 1.3)),
            ),
          ]),
        ),
      ),
    );
  }
}
