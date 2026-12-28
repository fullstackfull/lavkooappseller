import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One place of a chart in words and figures.
@immutable
class LavkooChartLine {
  const LavkooChartLine({required this.name, required this.figure, this.note});

  final String name;

  /// As the money writer wrote it.
  final String figure;

  /// What else belongs to the place, such as its orders.
  final String? note;
}

/// A chart as a list, for whoever would rather read it than touch it. The lines stand in the order they
/// are given in, and [order] says which that is.
class LavkooChartListWidget extends StatelessWidget {
  const LavkooChartListWidget(
      {super.key, required this.lines, required this.order});

  final List<LavkooChartLine> lines;
  final String order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(order, style: LavkooType.note.copyWith(color: palette.mutedText)),
        const SizedBox(height: 4),
        for (final (int index, LavkooChartLine line)
            in lines.indexed) ...<Widget>[
          if (index > 0) const Divider(height: 1),
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(line.name,
                          style:
                              LavkooType.label.copyWith(color: palette.text)),
                      if (line.note != null)
                        Text(line.note!,
                            style: LavkooType.note
                                .copyWith(color: palette.mutedText)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                LavkooFigureText(line.figure,
                    size: 17, weight: 450, color: palette.text),
              ]),
            ),
          ),
        ],
      ],
    );
  }
}
