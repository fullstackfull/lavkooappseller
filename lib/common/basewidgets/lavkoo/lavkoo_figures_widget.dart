import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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

/// The figures of a page as one table on solid paper, two beside each other on a phone: read down and
/// across like a sheet of accounts and not one card at a time.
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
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
                        style: robotoRegular.copyWith(
                            fontSize: 12.5,
                            height: 1.35,
                            color: palette.mutedText)),
                  ),
                ]),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(figure.value,
                      maxLines: 1,
                      style: robotoBold.copyWith(
                          fontSize: 18,
                          height: 1.25,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures()
                          ],
                          color: figure.color ?? palette.text)),
                ),
              ]),
        ),
      ),
    );
  }
}
