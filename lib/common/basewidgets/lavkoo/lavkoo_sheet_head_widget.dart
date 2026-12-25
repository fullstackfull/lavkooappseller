import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The head of a sheet that rises from the foot of the page: its name, and the way out.
class LavkooSheetHeadWidget extends StatelessWidget {
  const LavkooSheetHeadWidget({super.key, required this.title, this.onClose});

  final String title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      const SizedBox(height: 10),
      Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
            color: palette.border, borderRadius: BorderRadius.circular(2)),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 6),
        child: Row(children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title,
                  style:
                      robotoBold.copyWith(fontSize: 18, color: palette.text)),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose ?? () => Navigator.pop(context),
            icon: Icon(Icons.close_rounded, size: 22, color: palette.mutedText),
          ),
        ]),
      ),
    ]);
  }
}
