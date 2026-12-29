import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

/// A name nobody translates - of a product, a brand, a company, a customer - read in the direction it is
/// written in and set where the page begins: "Lavkoo Trading Co." keeps its full stop at its own end on an
/// Arabic page too.
class LavkooNameText extends StatelessWidget {
  const LavkooNameText(this.name,
      {super.key, this.style, this.maxLines, this.align});

  final String name;
  final TextStyle? style;
  final int? maxLines;

  /// Where the page begins, unless it stands in the middle of a paper.
  final TextAlign? align;

  @override
  Widget build(BuildContext context) {
    final bool isPageRtl = Directionality.of(context) == TextDirection.rtl;
    final bool isNameRtl = intl.Bidi.startsWithLtr(name)
        ? false
        : intl.Bidi.startsWithRtl(name) || isPageRtl;

    return Text(name,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        textDirection: isNameRtl ? TextDirection.rtl : TextDirection.ltr,
        textAlign: align ?? (isPageRtl ? TextAlign.right : TextAlign.left),
        style: style);
  }
}
