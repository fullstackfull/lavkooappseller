import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What there is to do about a page, at its foot and in reach however long the page grows. Side by side
/// when there is more than one, the last of them the one that is meant.
class LavkooFootWidget extends StatelessWidget {
  const LavkooFootWidget({super.key, required this.children, this.above});

  final List<Widget> children;

  /// Over the buttons: what they are about to act on.
  final Widget? above;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LavkooShape.bar(context),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          if (above != null) ...<Widget>[above!, const SizedBox(height: 10)],
          Row(children: <Widget>[
            for (final (int index, Widget child)
                in children.indexed) ...<Widget>[
              if (index > 0) const SizedBox(width: 10),
              Expanded(child: child),
            ],
          ]),
        ]),
      ),
    );
  }
}
