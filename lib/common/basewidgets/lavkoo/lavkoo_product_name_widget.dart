import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a product is called, in full, and under it who makes it, on a line of its own because the two
/// are often written in different directions.
class LavkooProductNameWidget extends StatelessWidget {
  const LavkooProductNameWidget({
    super.key,
    required this.name,
    this.brand,
    this.maxLines = 2,
    this.style,
  });

  final String? name;
  final String? brand;
  final int maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String maker = brand?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        LavkooNameText(lavkooProductName(name),
            maxLines: maxLines,
            style: (style ?? LavkooType.label)
                .copyWith(height: 1.35, color: style?.color ?? palette.text)),
        if (maker.isNotEmpty)
          LavkooNameText(maker,
              maxLines: 1,
              style: LavkooType.note
                  .copyWith(height: 1.35, color: palette.mutedText)),
      ],
    );
  }
}
