import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the leading figure of a stage is of, on the line beside its cut corner. The line ends where the cut
/// ends, so that the figure under it may be as wide as the stage.
class LavkooStageNameWidget extends StatelessWidget {
  const LavkooStageNameWidget(this.words,
      {super.key, this.note, this.buttons = 1});

  final String words;
  final String? note;

  /// How many round buttons lie in the corner.
  final int buttons;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: buttons == 0 ? 0 : 32),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
            end: buttons == 0 ? 0 : 56.0 * buttons - 4),
        child: Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(words, style: LavkooType.label.copyWith(color: palette.text)),
            if (note != null)
              Text(note!,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
          ],
        ),
      ),
    );
  }
}
