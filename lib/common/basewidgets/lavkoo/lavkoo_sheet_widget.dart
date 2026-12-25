import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A sheet from the foot of the page: its name, what is in it, and what to do about it, which stays in
/// reach however long the middle grows.
class LavkooSheetWidget extends StatelessWidget {
  const LavkooSheetWidget({
    super.key,
    required this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
  });

  final String title;
  final Widget child;

  /// Side by side at its foot, sharing the width.
  final List<Widget> actions;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData screen = MediaQuery.of(context);
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: screen.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screen.size.height * .92),
        child: Material(
          color: palette.background,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(LavkooShape.glass)),
            side: BorderSide(color: palette.border),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            LavkooSheetHeadWidget(title: title),
            Flexible(
              child: SingleChildScrollView(
                padding: padding,
                child: Align(
                    alignment: AlignmentDirectional.topStart,
                    heightFactor: 1,
                    child: child),
              ),
            ),
            if (actions.isNotEmpty)
              DecoratedBox(
                decoration: LavkooShape.bar(context),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(children: <Widget>[
                      for (final (int index, Widget action)
                          in actions.indexed) ...<Widget>[
                        if (index > 0) const SizedBox(width: 10),
                        Expanded(child: action),
                      ],
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
