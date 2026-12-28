import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_account_model.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_models.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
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

  /// Why the last try was not sent, said beside the field it is about.
  String? _missing;
  bool _isAboutTheBalance = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<SellerCenterController>(builder: (BuildContext context, SellerCenterController sellerCenter, _) {
      return LavkooSheetWidget(
        title: getTranslated('request_payout', context)!,
        actions: <Widget>[
          CustomButtonWidget(
            isLoading: sellerCenter.isSubmitting,
            btnTxt: getTranslated('request_payout', context),
            onTap: () => _request(context, sellerCenter),
          ),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          if (widget.payouts.choosesAnAccount) _balances(context),
          _amount(context),
          if (widget.payouts.payoutCurrencies.isNotEmpty)
            LavkooFieldWidget(
              name: getTranslated('payout_currency', context)!,
              margin: const EdgeInsets.only(top: 20),
              child: LavkooListFieldWidget<String>(
                choices: <String, String>{for (final String code in widget.payouts.payoutCurrencies) code: code},
                chosen: _payoutCurrency,
                hint: getTranslated('default', context),
                onChosen: (String? value) => setState(() => _payoutCurrency = value),
              ),
            ),
        ]),
      );
    });
  }

  Widget _balances(BuildContext context) {
    return LavkooFieldWidget(
      name: getTranslated('balance_to_be_paid_from', context)!,
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        LavkooListFieldWidget<PayoutAccountModel>(
          choices: <PayoutAccountModel, String>{
            for (final PayoutAccountModel account in widget.payouts.askableAccounts)
              account: <String>[lavkooApart(account.ceilingIn(context)), account.nameIn(context)]
                  .where((String part) => part.isNotEmpty)
                  .join('  '),
          },
          chosen: _account,
          hint: getTranslated('choose_the_balance_to_be_paid_from', context),
          // An amount typed for one currency is not one of another.
          onChosen: (PayoutAccountModel? account) => setState(() {
            _account = account;
            _missing = null;
            _amountController.clear();
          }),
        ),
        if (_missing != null && _isAboutTheBalance) _why(context),
      ]),
    );
  }

  Widget _why(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(_missing!,
            style: LavkooType.note
                .copyWith(fontWeight: FontWeight.w700, color: LavkooPalette.of(context).error)),
      );

  /// The amount is written where a cheque has it: large, over a line, with the most there is beside it.
  Widget _amount(BuildContext context) {
    return LavkooNightPanelWidget(
      margin: EdgeInsets.zero,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Text(getTranslated('amount', context)!, style: LavkooType.label.copyWith(color: palette.text)),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
            cursorColor: palette.accent,
            style: LavkooType.figure(38, color: palette.text),
            onChanged: (_) {
              if (_missing != null) setState(() => _missing = null);
            },
            inputFormatters: _account != null
                ? <TextInputFormatter>[MoneyInputFormatter(decimals: _account!.money.decimals)]
                : MarketMoney.inputFormatters(outsideMarket: [
                    MoneyInputFormatter(decimals: PriceConverter.decimalsToType(context))
                  ]),
            decoration: InputDecoration(
              filled: false,
              hintText: '0',
              hintStyle: LavkooType.figure(38, color: palette.mutedText),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.strongBorder)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.accent, width: 1.6)),
              suffixIcon: TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: palette.accent, minimumSize: const Size(LavkooShape.touch, LavkooShape.touch)),
                onPressed: () => setState(() {
                  _missing = null;
                  _amountController.text = _withdrawableInLocalCurrency(context);
                }),
                child: Text(getTranslated('max', context)!),
              ),
            ),
          ),
          if (_missing != null && !_isAboutTheBalance)
            _why(context)
          else if (!widget.payouts.choosesAnAccount)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text.rich(
                TextSpan(
                  text: '${getTranslated('withdrawable_balance', context)}  ',
                  children: <InlineSpan>[
                    lavkooFigureSpan(PriceConverter.convertPriceForWithdraw(context, widget.payouts.withdrawable ?? 0),
                        size: 17, color: palette.text, markColor: palette.accent),
                  ],
                ),
                style: LavkooType.note.copyWith(color: palette.secondText),
              ),
            ),
        ]);
      }),
    );
  }

  void _stopAt(BuildContext context, String word, {bool isAboutTheBalance = false}) {
    LavkooHaptics.warning();
    setState(() {
      _missing = getTranslated(word, context) ?? word;
      _isAboutTheBalance = isAboutTheBalance;
    });
  }

  Future<void> _request(BuildContext context, SellerCenterController sellerCenter) async {
    if (widget.payouts.choosesAnAccount && _account == null) {
      _stopAt(context, 'choose_the_balance_to_be_paid_from', isAboutTheBalance: true);
      return;
    }
    // The seller reads and types in the store's display currency,
    // so the check happens there and the amount is converted back
    // to the ledger's base currency before it is sent.
    final double? localAmount = double.tryParse(_amountController.text.trim());
    if (localAmount == null || localAmount <= 0) {
      _stopAt(context, 'enter_a_valid_amount');
      return;
    }
    final double localWithdrawable =
        double.tryParse(_withdrawableInLocalCurrency(context)) ?? 0;
    if (localAmount > localWithdrawable) {
      _stopAt(context, 'amount_exceeds_withdrawable_balance');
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
