import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The head of a sheet that rises from the foot of the page: what it is held by, its name, and the way
/// out.
class LavkooSheetHeadWidget extends StatelessWidget {
  const LavkooSheetHeadWidget({super.key, required this.title, this.onClose});

  final String title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      const SizedBox(height: 9),
      Container(
        width: 40,
        height: 5,
        decoration: BoxDecoration(
            color: palette.strongBorder,
            borderRadius: BorderRadius.circular(3)),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 5, 10, 8),
        child: Row(children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title,
                  style: LavkooType.words(19, FontWeight.w800, palette.text)
                      .copyWith(height: 1.3)),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose ?? () => Navigator.pop(context),
            icon:
                Icon(Icons.close_rounded, size: 21, color: palette.secondText),
          ),
        ]),
      ),
    ]);
  }
}
