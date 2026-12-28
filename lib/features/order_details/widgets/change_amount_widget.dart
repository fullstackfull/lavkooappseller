import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The change the courier has to have with them.
class ChangeAmountWidget extends StatelessWidget {
  const ChangeAmountWidget(
      {super.key, required this.amount, required this.currency});

  final double amount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (amount == 0) return const SizedBox.shrink();
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.payments_outlined, size: 20, color: palette.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(children: <TextSpan>[
                TextSpan(
                    text: getTranslated(
                        'please_ensure_the_deliveryman_has', context)),
                TextSpan(
                    text:
                        ' ${PriceConverter.amountOfCurrency(context, amount, currency)} $currency ',
                    style: LavkooType.label.copyWith(color: palette.text)),
                TextSpan(
                    text: getTranslated(
                        'in_change_ready_for_the_customer', context)),
              ]),
              style: LavkooType.note.copyWith(color: palette.secondText),
            ),
          ),
        ],
      ),
    );
  }
}
