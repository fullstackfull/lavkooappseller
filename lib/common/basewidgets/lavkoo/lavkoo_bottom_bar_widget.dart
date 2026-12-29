import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What to do about a page, at its foot and in reach of the thumb however long the page is.
class LavkooBottomBarWidget extends StatelessWidget {
  const LavkooBottomBarWidget(
      {super.key,
      required this.children,
      this.above,
      this.isShareEven = false});

  /// Side by side, sharing the width. The one that matters most is given last and takes more of it.
  final List<Widget> children;

  /// A line of news over the buttons, such as what the page is waiting for.
  final Widget? above;

  /// For actions of the same weight.
  final bool isShareEven;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LavkooShape.bar(context),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            if (above != null)
              Padding(padding: const EdgeInsets.only(bottom: 10), child: above),
            Row(children: <Widget>[
              for (final (int index, Widget child)
                  in children.indexed) ...<Widget>[
                if (index > 0) const SizedBox(width: 10),
                Expanded(
                    flex: !isShareEven && index == children.length - 1 ? 3 : 2,
                    child: child),
              ],
            ]),
          ]),
        ),
      ),
    );
  }
}

/// A button that turns into the sign of work going on, and cannot be pressed twice meanwhile.
class LavkooBusyButtonWidget extends StatelessWidget {
  const LavkooBusyButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    this.isBusy = false,
    this.icon,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isBusy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isBusy ? null : onPressed,
      child: isBusy
          ? const LavkooBusyMarkWidget()
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                      child: Text(text,
                          textAlign: TextAlign.center,
                          maxLines: LavkooLetters.areLarge(context) ? 2 : 1,
                          style: LavkooLetters.areLarge(context)
                              ? const TextStyle(height: 1.1)
                              : null,
                          overflow: TextOverflow.ellipsis)),
                ]),
    );
  }
}
