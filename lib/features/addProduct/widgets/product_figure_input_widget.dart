import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the money of a product is typed: with the decimals its currency has, or as any amount where no market is chosen.
abstract final class ProductMoneyInput {
  static List<TextInputFormatter> formatters(ProductMoney? money) {
    final MarketMoney? market = MarketMoney.of(money);

    return <TextInputFormatter>[
      market == null
          ? FilteringTextInputFormatter.allow(RegExp('[0-9.]'))
          : MoneyInputFormatter(decimals: market.decimals),
    ];
  }

  static const TextInputType keyboard =
      TextInputType.numberWithOptions(decimal: true);
}

/// A figure of the product: an amount of its money, or a count of pieces. It reads from left to right in every language.
class ProductFigureInputWidget extends StatelessWidget {
  const ProductFigureInputWidget.amount({
    super.key,
    required this.controller,
    required this.label,
    this.money,
    this.focusNode,
    this.fault,
    this.isLast = false,
  })  : isAmount = true,
        onChanged = null;

  const ProductFigureInputWidget.count({
    super.key,
    required this.controller,
    required this.label,
    this.focusNode,
    this.fault,
    this.onChanged,
    this.isLast = false,
  })  : isAmount = false,
        money = null;

  final TextEditingController controller;

  /// Already in the words of the reader, as is [fault].
  final String label;
  final bool isAmount;

  /// The money of a product that is edited; the market that is chosen otherwise.
  final ProductMoney? money;
  final FocusNode? focusNode;
  final String? fault;
  final ValueChanged<String>? onChanged;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isPageRtl = Directionality.of(context) == TextDirection.rtl;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      keyboardType:
          isAmount ? ProductMoneyInput.keyboard : TextInputType.number,
      inputFormatters: isAmount
          ? ProductMoneyInput.formatters(money)
          : <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
      textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
      textDirection: TextDirection.ltr,
      textAlign: isPageRtl ? TextAlign.right : TextAlign.left,
      style: LavkooType.figure(20, color: palette.text),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        errorText: fault,
        errorMaxLines: 3,
        suffixText: isAmount
            ? PriceConverter.currencyMark(context, money: money)
            : null,
        suffixStyle: LavkooType.small.copyWith(color: palette.mutedText),
      ),
    );
  }
}
