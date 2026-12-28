import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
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
    this.above,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
  });

  final String title;
  final Widget child;

  /// Side by side at its foot, sharing the width.
  final List<Widget> actions;

  /// Over the actions, and as steady as they are: a sum that changes with what is chosen, or why the
  /// button does nothing yet.
  final Widget? above;
  final EdgeInsets padding;

  /// Letters this large leave no room for a head that stands still: it goes with what is read, and the
  /// button keeps its place on the smallest phone.
  static const double _largeLetters = 1.5;

  @override
  Widget build(BuildContext context) {
    final Widget head = LavkooSheetHeadWidget(title: title);
    final bool isHeadRead =
        MediaQuery.textScalerOf(context).scale(1) > _largeLetters;
    final Widget body = Padding(
      padding: padding,
      child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: child),
    );
    final Widget sheet =
        Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      if (!isHeadRead) head,
      Flexible(
        child: SingleChildScrollView(
          child: isHeadRead ? Column(children: <Widget>[head, body]) : body,
        ),
      ),
      if (actions.isNotEmpty)
        _Actions(actions: actions, above: above)
      else
        SizedBox(height: MediaQuery.paddingOf(context).bottom),
    ]);

    return LavkooSheetShell.isAround(context)
        ? sheet
        : LavkooSheetShell(child: sheet);
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.actions, required this.above});

  final List<Widget> actions;
  final Widget? above;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
          border:
              Border(top: BorderSide(color: LavkooPalette.of(context).border))),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooGrowWidget(
              child: above == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 10), child: above),
            ),
            Row(spacing: 10, children: <Widget>[
              for (final Widget action in actions) Expanded(child: action),
            ]),
          ],
        ),
      ),
    );
  }
}
