import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How many messages of one person were not read.
class UnreadMarkWidget extends StatelessWidget {
  const UnreadMarkWidget({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
          color: palette.badge,
          shape: StadiumBorder(
              side: BorderSide(color: palette.background, width: 2))),
      child: Text('$count',
          style: LavkooType.figure(14, weight: 700, color: palette.onBadge)),
    );
  }
}
