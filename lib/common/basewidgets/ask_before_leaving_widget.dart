import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// A page on which something was changed. While that is not saved, whoever goes back is asked first. The buttons of the
/// page leave with `Navigator.maybePop`, so that they ask as well.
class AskBeforeLeavingWidget extends StatelessWidget {
  const AskBeforeLeavingWidget(
      {super.key, required this.isChanged, required this.child});

  final bool isChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !isChanged,
        onPopInvokedWithResult: (bool hasLeft, _) {
          if (!hasLeft) _ask(context);
        },
        child: child,
      );

  void _ask(BuildContext context) => LavkooAskWidget.show(
        context,
        title: getTranslated('leave_without_saving', context)!,
        note: getTranslated('what_you_changed_is_lost', context)!,
        action: getTranslated('leave_the_page', context)!,
        onYes: () => Navigator.of(context).pop(),
      );
}
