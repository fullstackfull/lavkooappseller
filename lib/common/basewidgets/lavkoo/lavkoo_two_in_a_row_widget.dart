import 'package:flutter/material.dart';

/// Small things of one kind, two beside each other, each as wide as half the room; one alone under the
/// other where the words are written large.
class LavkooTwoInARowWidget extends StatelessWidget {
  const LavkooTwoInARowWidget({
    super.key,
    required this.children,
    this.gap = 14,
    this.below = 16,
  });

  final List<Widget> children;
  final double gap;
  final double below;

  @override
  Widget build(BuildContext context) {
    final bool isAlone = MediaQuery.textScalerOf(context).scale(10) > 13;
    if (isAlone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: below,
        children: children,
      );
    }

    return Column(spacing: below, children: <Widget>[
      for (int at = 0; at < children.length; at += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: <Widget>[
            Expanded(child: children[at]),
            Expanded(
                child: at + 1 < children.length
                    ? children[at + 1]
                    : const SizedBox.shrink()),
          ],
        ),
    ]);
  }
}
