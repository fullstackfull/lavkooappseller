import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The day under which the next messages were said, between two lines that fade towards the edges.
class TalkDayWidget extends StatelessWidget {
  const TalkDayWidget({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    Widget line(AlignmentDirectional from, AlignmentDirectional to) => Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
                gradient: LinearGradient(begin: from, end: to, colors: <Color>[
              palette.border.withValues(alpha: 0),
              palette.strongBorder
            ])),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(spacing: 12, children: <Widget>[
        line(AlignmentDirectional.centerStart, AlignmentDirectional.centerEnd),
        Text(DayNames.near(context, day),
            style: LavkooType.small.copyWith(color: palette.mutedText)),
        line(AlignmentDirectional.centerEnd, AlignmentDirectional.centerStart),
      ]),
    );
  }
}
