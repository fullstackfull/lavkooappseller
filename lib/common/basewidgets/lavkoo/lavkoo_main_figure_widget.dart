import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The figure a page is opened for, as it stands on the dark panel: its name, the figure, a word under
/// it, and what can be said or done about it beside its name.
class LavkooMainFigureWidget extends StatelessWidget {
  const LavkooMainFigureWidget({
    super.key,
    required this.name,
    required this.value,
    this.note,
    this.trailing,
  });

  final String name;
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
                    style: robotoRegular.copyWith(
                        fontSize: 14, color: palette.mutedText)),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(value,
                      maxLines: '\n'.allMatches(value).length + 1,
                      style: robotoBold.copyWith(
                          fontSize: 32,
                          height: 1.3,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures()
                          ],
                          color: palette.text)),
                ),
                if (note?.isNotEmpty ?? false)
                  Text(note!,
                      style: robotoRegular.copyWith(
                          fontSize: 13, height: 1.5, color: palette.mutedText)),
              ]),
        ),
      ),
      if (trailing != null) ...<Widget>[const SizedBox(width: 12), trailing!],
    ]);
  }
}
