import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ring_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How much of the file is filled, as a ring that closes with every field, and how many are left in words.
class HowFullTheFileIsWidget extends StatelessWidget {
  const HowFullTheFileIsWidget(
      {super.key, required this.filled, required this.all});

  final int filled;
  final int all;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int left = all - filled;
    final String words = left == 0
        ? getTranslated('your_file_is_full', context)!
        : getTranslated('left_in_your_file', context)!
            .replaceAll('{count}', '$left');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
      child: Row(spacing: 16, children: <Widget>[
        LavkooRingWidget(
          size: 72,
          part: filled / all,
          spoken: words,
          child: left == 0
              ? Icon(Icons.check_rounded, size: 34, color: palette.success)
              : Text('$filled',
                  style:
                      LavkooType.figure(34, weight: 400, color: palette.text)),
        ),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: <Widget>[
                Text(getTranslated('the_file_of_your_shop', context)!,
                    style: LavkooType.title.copyWith(color: palette.text)),
                Text(words,
                    style: LavkooType.note
                        .copyWith(height: 1.4, color: palette.secondText)),
              ]),
        ),
      ]),
    );
  }
}
