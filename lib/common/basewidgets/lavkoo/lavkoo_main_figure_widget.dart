import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The figure a page is opened for, as it stands on the stage: its name, the figure, a word under it,
/// and what can be said or done about it beside its name.
class LavkooMainFigureWidget extends StatelessWidget {
  const LavkooMainFigureWidget({
    super.key,
    required this.name,
    required this.value,
    this.note,
    this.trailing,
  });

  final String name;

  /// As it is written. Several currencies stand under each other, one to a line, and are never added.
  final String value;
  final String? note;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: MergeSemantics(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    style: LavkooType.label.copyWith(
                        fontWeight: FontWeight.w500,
                        color: palette.secondText)),
                const SizedBox(height: 8),
                _value(palette),
                if (note?.isNotEmpty ?? false)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(note!,
                        style: LavkooType.note
                            .copyWith(height: 1.5, color: palette.mutedText)),
                  ),
              ]),
        ),
      ),
      if (trailing != null) ...<Widget>[const SizedBox(width: 12), trailing!],
    ]);
  }

  Widget _value(LavkooPalette palette) {
    if (LavkooFigureText.isFigure(value)) {
      return LavkooCountWidget(value,
          size: 46, color: palette.text, markColor: palette.warning);
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: <Widget>[
          for (final String line in value.split('\n'))
            LavkooFigureText(line,
                size: 32, color: palette.text, markColor: palette.warning),
        ],
      ),
    );
  }
}
