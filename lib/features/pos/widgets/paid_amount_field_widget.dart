import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/figure_field_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The money the customer gives. By card or from the wallet it is the sum itself, and only shown.
class PaidAmountFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isEnabled;
  final bool isPaidAmountLess;
  final ValueChanged<String> onChanged;
  const PaidAmountFieldWidget({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isEnabled,
    required this.isPaidAmountLess,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FigureFieldWidget(
      controller: controller,
      focusNode: focusNode,
      isEnabled: isEnabled,
      hintText: getTranslated('amount', context),
      textInputType: MarketMoney.keyboardType(outsideMarket: TextInputType.number),
      isAmount: MarketMoney.current() == null,
      inputFormatters: MarketMoney.inputFormatters(),
      edge: isPaidAmountLess ? LavkooPalette.of(context).warning : null,
      onChanged: onChanged,
    );
  }
}
