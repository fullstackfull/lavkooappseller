import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The flag of a country by its two letters, on a small card with an edge, so that a white one does not melt into the page.
class LavkooFlagWidget extends StatelessWidget {
  const LavkooFlagWidget({super.key, required this.code, this.width = 24});

  final String code;
  final double width;

  @override
  Widget build(BuildContext context) {
    final BorderRadius round = BorderRadius.circular(width * .18);

    return ExcludeSemantics(
      child: Container(
        width: width,
        height: width * .68,
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          borderRadius: round,
          border: Border.all(color: LavkooPalette.of(context).strongBorder),
        ),
        decoration: BoxDecoration(borderRadius: round),
        child: Image.asset(
          'flags/${code.toLowerCase()}.png',
          package: 'country_code_picker',
          fit: BoxFit.cover,
          cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).ceil(),
          errorBuilder: (_, __, ___) =>
              ColoredBox(color: LavkooPalette.of(context).fill),
        ),
      ),
    );
  }
}
