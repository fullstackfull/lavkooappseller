import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What was sold in one of the currencies of a shop: the amount large behind the letters of its money, and
/// the facts that belong to it.
class SoldInACurrencyWidget extends StatelessWidget {
  const SoldInACurrencyWidget({
    super.key,
    required this.currencyCode,
    required this.label,
    required this.value,
    required this.facts,
  });

  final String currencyCode;
  final String label;
  final String value;
  final List<Widget> facts;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            MergeSemantics(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 12,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: ShapeDecoration(
                          shape: StadiumBorder(
                              side: BorderSide(
                                  color:
                                      palette.accent.withValues(alpha: .6)))),
                      child: Text(currencyCode,
                          style:
                              LavkooType.small.copyWith(color: palette.accent)),
                    ),
                    Expanded(
                      child: Semantics(
                        label: getTranslated(label, context),
                        child: LavkooCountWidget(value,
                            size: 34, markColor: palette.accent),
                      ),
                    ),
                  ]),
            ),
            const SizedBox(height: 4),
            ...facts,
            const LavkooDottedLineWidget(),
          ]),
    );
  }
}
