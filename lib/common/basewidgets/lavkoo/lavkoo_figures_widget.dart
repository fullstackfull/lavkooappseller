import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One figure of a page and what it counts.
@immutable
class LavkooFigure {
  const LavkooFigure(
      {required this.name,
      required this.value,
      this.icon,
      this.color,
      this.onTap});

  /// Already in the words of the reader.
  final String name;
  final String value;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;
}

/// The figures of a page as one table on one pane, two beside each other on a phone: read down and across
/// like a sheet of accounts and not one card at a time.
class LavkooFiguresWidget extends StatelessWidget {
  const LavkooFiguresWidget(
      {super.key,
      required this.figures,
      this.margin = const EdgeInsets.only(bottom: 12)});

  final List<LavkooFigure> figures;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: margin,
      padding: EdgeInsets.zero,
      child:
          LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
        final int columns = room.maxWidth >= 620 ? 4 : 2;
        return Column(children: <Widget>[
          for (int start = 0;
              start < figures.length;
              start += columns) ...<Widget>[
            if (start > 0) const Divider(height: 1),
            IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int index = start;
                        index < start + columns;
                        index++) ...<Widget>[
                      if (index > start && index < figures.length)
                        VerticalDivider(width: 1, color: palette.border),
                      if (index < figures.length)
                        Expanded(child: _Figure(figure: figures[index]))
                      else if (figures.length > columns)
                        const Expanded(child: SizedBox()),
                    ],
                  ]),
            ),
          ],
        ]);
      }),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.figure});

  final LavkooFigure figure;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: InkWell(
        onTap: figure.onTap,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(children: <Widget>[
                  if (figure.icon != null) ...<Widget>[
                    Icon(figure.icon, size: 17, color: palette.mutedText),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(figure.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LavkooType.small.copyWith(
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                            color: palette.mutedText)),
                  ),
                ]),
                const SizedBox(height: 7),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: LavkooFigureText(figure.value,
                      size: 23,
                      weight: 330,
                      color: figure.color ?? palette.text),
                ),
              ]),
        ),
      ),
    );
  }
}
