import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The change the courier has to have with them.
class ChangeAmountWidget extends StatelessWidget {
  final double amount;
  final String currency;
  const ChangeAmountWidget(
      {super.key, required this.amount, required this.currency});

  @override
  Widget build(BuildContext context) {
    if (amount == 0) return const SizedBox();

    return LavkooNoticeWidget(
      icon: Icons.payments_outlined,
      color: LavkooPalette.of(context).success,
      child: Text.rich(TextSpan(children: <TextSpan>[
        TextSpan(
            text: getTranslated('please_ensure_the_deliveryman_has', context)),
        TextSpan(
            text:
                ' ${PriceConverter.amountOfCurrency(context, amount, currency)} $currency ', style: robotoBold),
        TextSpan(
            text: getTranslated('in_change_ready_for_the_customer', context)),
      ])),
    );
  }
}
