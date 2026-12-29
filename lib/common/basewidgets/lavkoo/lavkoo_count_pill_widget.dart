import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A count in the shade beside the lamp card: what waits too, but not first.
class LavkooCountPillWidget extends StatelessWidget {
  const LavkooCountPillWidget({
    super.key,
    required this.figure,
    required this.words,
    this.onTap,
    this.color,
  });

  final String figure;

  /// What the figure counts, read as one sentence with it.
  final String words;
  final VoidCallback? onTap;

  /// Of the figure: sand for what waits for a hand.
  final Color? color;

  static const double height = 66;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: LavkooPaneWidget(
        corner: height / 2,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 17),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Row(children: <Widget>[
            LavkooFigureText(figure,
                size: figure.length > 3 ? 21 : 25,
                weight: 300,
                color: color ?? palette.text),
            const SizedBox(width: 10),
            Expanded(
              child: Text(words,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.words(
                          13.5, FontWeight.w700, color ?? palette.text)
                      .copyWith(height: 1.25)),
            ),
          ]),
        ),
      ),
    );
  }
}
