import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_account_model.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_models.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Ask for a payout against the withdrawable balance. The amount is checked
/// against that balance here so an obviously impossible request never leaves
/// the device — the ledger stays the authority either way.
class RequestPayoutSheetWidget extends StatefulWidget {
  final PayoutOverviewModel payouts;
  const RequestPayoutSheetWidget({super.key, required this.payouts});

  @override
  State<RequestPayoutSheetWidget> createState() => _RequestPayoutSheetWidgetState();
}

class _RequestPayoutSheetWidgetState extends State<RequestPayoutSheetWidget> {
  final TextEditingController _amountController = TextEditingController();
  String? _payoutCurrency;

  /// The balance the payout comes from, where the seller has to say. The only one there is anything in needs no asking.
  PayoutAccountModel? _account;

  @override
  void initState() {
    super.initState();
    if (widget.payouts.choosesAnAccount && widget.payouts.askableAccounts.length == 1) {
      _account = widget.payouts.askableAccounts.first;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  /// The withdrawable ceiling in the display currency, truncated and without a
  /// symbol so it can be both shown in the field and parsed back for the check.
  String _withdrawableInLocalCurrency(BuildContext context) =>
      _account?.ceiling ??
      // The sheet is only reachable from a card that has a ceiling to show, so there is one; `?? 0` is the floor that
      // keeps a refused ceiling from ever reading as an amount (K-04.2).
      PriceConverter.convertPriceWithoutSymbolForWithdraw(context, widget.payouts.withdrawable ?? 0);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<SellerCenterController>(builder: (context, sellerCenter, _) {
      return LavkooSheetWidget(
        title: getTranslated('request_payout', context)!,
        actions: [
          CustomButtonWidget(
            isLoading: sellerCenter.isSubmitting,
            btnTxt: getTranslated('request_payout', context),
            onTap: () => _request(context, sellerCenter),
          ),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (widget.payouts.choosesAnAccount)
            LavkooFieldWidget(
              name: getTranslated('balance_to_be_paid_from', context)!,
              child: LavkooListFieldWidget<PayoutAccountModel>(
                choices: <PayoutAccountModel, String>{
                  for (final PayoutAccountModel account in widget.payouts.askableAccounts)
                    account: [account.ceilingWithCurrency, account.nameIn(context)]
                        .where((part) => part.isNotEmpty)
                        .join(' · '),
                },
                chosen: _account,
                hint: getTranslated('choose_the_balance_to_be_paid_from', context),
                // An amount typed for one currency is not one of another.
                onChosen: (account) => setState(() {
                  _account = account;
                  _amountController.clear();
                }),
              ),
            )
          else
            LavkooFactWidget(
              name: getTranslated('withdrawable_balance', context)!,
              value: PriceConverter.convertPriceForWithdraw(context, widget.payouts.withdrawable ?? 0),
              isStrong: true,
            ),
          if (!widget.payouts.choosesAnAccount) const SizedBox(height: 14),
          LavkooFieldWidget(
            name: getTranslated('amount', context)!,
            margin: EdgeInsets.zero,
            child: TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: robotoBold.copyWith(fontSize: 22, color: palette.text),
              inputFormatters: _account != null
                  ? [MoneyInputFormatter(decimals: _account!.money.decimals)]
                  : MarketMoney.inputFormatters(
                      outsideMarket: [MoneyInputFormatter(decimals: PriceConverter.decimalsToType(context))]),
              decoration: InputDecoration(
                suffixIcon: TextButton(
                  onPressed: () => _amountController.text = _withdrawableInLocalCurrency(context),
                  child: Text(getTranslated('max', context)!),
                ),
              ),
            ),
          ),
          if (widget.payouts.payoutCurrencies.isNotEmpty)
            LavkooFieldWidget(
              name: getTranslated('payout_currency', context)!,
              margin: const EdgeInsets.only(top: 16),
              child: LavkooListFieldWidget<String>(
                choices: <String, String>{for (final String code in widget.payouts.payoutCurrencies) code: code},
                chosen: _payoutCurrency,
                hint: getTranslated('default', context),
                onChosen: (value) => setState(() => _payoutCurrency = value),
              ),
            ),
        ]),
      );
    });
  }

  Future<void> _request(BuildContext context, SellerCenterController sellerCenter) async {
    if (widget.payouts.choosesAnAccount && _account == null) {
      showCustomSnackBarWidget(
          getTranslated('choose_the_balance_to_be_paid_from', context), context);
      return;
    }
    // The seller reads and types in the store's display currency,
    // so the check happens there and the amount is converted back
    // to the ledger's base currency before it is sent.
    final double? localAmount = double.tryParse(_amountController.text.trim());
    if (localAmount == null || localAmount <= 0) {
      showCustomSnackBarWidget(getTranslated('enter_a_valid_amount', context), context);
      return;
    }
    final double localWithdrawable =
        double.tryParse(_withdrawableInLocalCurrency(context)) ?? 0;
    if (localAmount > localWithdrawable) {
      showCustomSnackBarWidget(
          getTranslated('amount_exceeds_withdrawable_balance', context), context);
      return;
    }
    final bool requested = await sellerCenter.requestPayout(
      // A balance of its own is counted in its own currency, so the amount goes out as it was typed.
      amount: _account != null ? localAmount : double.tryParse(
              PriceConverter.reverseConvertPriceWithoutSymbol(context, localAmount)) ??
          localAmount,
      payoutCurrency: _payoutCurrency,
      account: (_account ?? widget.payouts.accounts.firstOrNull)?.key,
    );
    if (requested && context.mounted) {
      Navigator.pop(context);
    }
  }
}
