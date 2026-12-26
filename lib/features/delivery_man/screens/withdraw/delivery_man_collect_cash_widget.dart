import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class CollectedCashFromDeliveryManDialog extends StatefulWidget {
  final double? totalCashInHand;
  final int? deliveryManId;

  /// Each currency the delivery man holds, or none where [totalCashInHand] is all there is. The one collected is named to the server, which takes the cash of
  /// that currency and no other.
  final List<RiderBalance> balances;
  const CollectedCashFromDeliveryManDialog(
      {super.key,
      this.totalCashInHand,
      this.deliveryManId,
      this.balances = const <RiderBalance>[]});
  @override
  CollectedCashFromDeliveryManDialogState createState() =>
      CollectedCashFromDeliveryManDialogState();
}

class CollectedCashFromDeliveryManDialogState
    extends State<CollectedCashFromDeliveryManDialog> {
  bool isTextFieldEmpty = true;

  final TextEditingController _balanceController = TextEditingController();

  List<String> suggestedValue = ['500', '1000', '2000', '5000', '10000'];

  late RiderBalance? _collected = widget.balances.firstOrNull;

  double? get _cashInHand => _collected?.cashInHand ?? widget.totalCashInHand;

  void _collect(RiderBalance balance) {
    setState(() {
      _collected = balance;
      // What was typed was an amount of the other currency.
      _balanceController.clear();
      isTextFieldEmpty = true;
    });
  }

  Widget _amountField(RiderBalance? collected) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TextFormField(
      inputFormatters: [
        if (collected == null)
          ...?MarketMoney.inputFormatters()
        else
          MoneyInputFormatter(decimals: collected.decimals),
        LengthLimitingTextInputFormatter(20),
      ],
      keyboardType: collected == null
          ? MarketMoney.keyboardType(outsideMarket: TextInputType.number)
          : const TextInputType.numberWithOptions(decimal: true),
      controller: _balanceController,
      maxLines: 1,
      decoration: InputDecoration(
        hintText: '500',
        hintStyle: robotoBold.copyWith(fontSize: 22, color: palette.mutedText.withValues(alpha: .6)),
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 16),
          child: Text(
            collected?.currencyCode ?? PriceConverter.currencyMark(context),
            style: robotoBold.copyWith(
                fontSize: 16, color: isTextFieldEmpty ? palette.mutedText : palette.text),
          ),
        ),
        suffixIconConstraints: const BoxConstraints(),
      ),
      style: robotoBold.copyWith(fontSize: 22, color: palette.text),
      onChanged: (String value) => setState(() => isTextFieldEmpty = value.isEmpty),
    );
  }

  @override
  Widget build(BuildContext context) {
    final RiderBalance? collected = _collected;

    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      return LavkooSheetWidget(
        title: getTranslated('collect_cash', context)!,
        actions: [
          CustomButtonWidget(
            btnTxt: getTranslated('submit', context),
            isLoading: deliveryManController.isLoading,
            onTap: () => _submit(deliveryManController, collected),
          ),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (widget.balances.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                for (final RiderBalance balance in widget.balances)
                  ChoiceChip(
                    label: Text(balance.currencyCode),
                    selected: balance == collected,
                    onSelected: (_) => _collect(balance),
                  ),
              ]),
            ),
          LavkooCardWidget(
            color: LavkooPalette.of(context).surfaceAlt,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: LavkooFactWidget(
              name: getTranslated('available_balance', context)!,
              value: collected == null
                  ? PriceConverter.convertPrice(context, widget.totalCashInHand ?? 0)
                  : RiderMoney.ofBalance(context, collected, collected.cashInHand),
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('amount_to_collect', context)!,
            margin: const EdgeInsets.only(bottom: 12),
            child: _amountField(collected),
          ),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final String value in suggestedValue)
              ActionChip(
                label: Text(value),
                onPressed: () => setState(() {
                  _balanceController.text = value;
                  isTextFieldEmpty = false;
                }),
              ),
          ]),
        ]),
      );
    });
  }

  void _submit(DeliveryManController deliveryManController, RiderBalance? collected) {
    final String amount = _balanceController.text.trim();

    if (amount.isEmpty) {
      Navigator.pop(context);
      showCustomSnackBarWidget(getTranslated('amount_is_required', context), context,
          isToaster: true, sanckBarType: SnackBarType.warning);
    } else if ((_cashInHand != null && _cashInHand! < double.parse(amount)) ||
        _cashInHand == null ||
        _cashInHand! == 0) {
      Navigator.pop(context);
      showCustomSnackBarWidget(
          getTranslated('receive_amount_cantbe_more_then_cash_in_hand', context), context,
          isToaster: true, sanckBarType: SnackBarType.warning);
    } else {
      deliveryManController.collectCashFromDeliveryMan(context, widget.deliveryManId, amount,
          currencyCode: collected?.currencyCode);
    }
  }
}
