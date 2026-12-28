import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The flag of a market. A market without one is known by its name alone.
class MarketFlagWidget extends StatelessWidget {
  const MarketFlagWidget({super.key, required this.code, this.width = 24});

  final String code;
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: width,
          height: width * .68,
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(width * .18),
            border: Border.all(color: LavkooPalette.of(context).strongBorder),
          ),
          decoration:
              BoxDecoration(borderRadius: BorderRadius.circular(width * .18)),
          child: Image.asset(
            'flags/${code.toLowerCase()}.png',
            package: 'country_code_picker',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                ColoredBox(color: LavkooPalette.of(context).fill),
          ),
        ),
      );
}
