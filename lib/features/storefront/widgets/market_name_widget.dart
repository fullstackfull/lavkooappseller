import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/market_flag_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

export 'package:syriacosmeticsmanger/common/basewidgets/market_flag_widget.dart';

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
