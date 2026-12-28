import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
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

/// A market by its flag and its name, never by its code. A row that names no market serves them all.
class MarketNameWidget extends StatelessWidget {
  const MarketNameWidget(
      {super.key, required this.code, this.style, this.flagWidth = 22});

  final String? code;
  final TextStyle? style;
  final double flagWidth;

  @override
  Widget build(BuildContext context) {
    final String? name = MarketNames.ofCode(code, context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: <Widget>[
        if (name != null)
          MarketFlagWidget(code: code!.trim(), width: flagWidth),
        Flexible(
          child: Text(name ?? getTranslated('every_market', context)!,
              style: style ??
                  LavkooType.note
                      .copyWith(color: LavkooPalette.of(context).secondText)),
        ),
      ],
    );
  }
}
