import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_shell.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A sheet from the foot of the page: its name, what is in it, and what to do about it, which stays
/// under the thumb however long the middle grows.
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
    final Widget sheet =
        Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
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
        _Actions(actions: actions)
      else
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
    ]);

    return LavkooSheetShell.isAround(context)
        ? sheet
        : LavkooSheetShell(child: sheet);
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
          border:
              Border(top: BorderSide(color: LavkooPalette.of(context).border))),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Row(spacing: 10, children: <Widget>[
          for (final Widget action in actions) Expanded(child: action),
        ]),
      ),
    );
  }
}
