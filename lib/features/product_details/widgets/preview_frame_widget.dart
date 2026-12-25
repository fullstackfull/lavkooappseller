import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A file opened over the page: its name, the way to close it, and the file.
class PreviewFrameWidget extends StatelessWidget {
  const PreviewFrameWidget(
      {super.key, required this.title, required this.child, this.height});

  final String title;
  final Widget child;

  /// A part of the height of the screen, or as high as [child] is.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final Widget body = Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: child);

    return SizedBox(
      height:
          height == null ? null : MediaQuery.sizeOf(context).height * height!,
      child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 6),
          child: Row(children: <Widget>[
            Expanded(
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(
                      fontSize: 16, color: LavkooPalette.of(context).text)),
            ),
            IconButton(
              tooltip: getTranslated('close', context),
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              icon: Icon(Icons.close_rounded,
                  color: LavkooPalette.of(context).mutedText),
            ),
          ]),
        ),
        if (height == null) body else Expanded(child: body),
      ]),
    );
  }
}
