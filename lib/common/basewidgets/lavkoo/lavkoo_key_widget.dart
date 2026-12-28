import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the marks of a chart mean, each beside its own colour.
class LavkooKeyWidget extends StatelessWidget {
  const LavkooKeyWidget({super.key, required this.marks});

  final Map<String, Color> marks;

  @override
  Widget build(BuildContext context) {
    final Color ink = LavkooPalette.of(context).secondText;

    return Wrap(spacing: 18, runSpacing: 6, children: <Widget>[
      for (final MapEntry<String, Color> mark in marks.entries)
        Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Container(
            width: 14,
            height: 5,
            decoration: BoxDecoration(
                color: mark.value, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 7),
          Flexible(
              child:
                  Text(mark.key, style: LavkooType.note.copyWith(color: ink))),
        ]),
    ]);
  }
}
