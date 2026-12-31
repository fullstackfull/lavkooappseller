import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/finance_control/controllers/finance_control_controller.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/models/finance_control_models.dart';
import 'package:syriacosmeticsmanger/features/finance_control/widgets/price_tag_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a price that is only being thought of would leave the seller: it is written on a price tag, and
/// the answer comes out as a receipt with the price cut into its shares.
class FeeSimulatorPartWidget extends StatefulWidget {
  const FeeSimulatorPartWidget({super.key, required this.finance});

  final FinanceControlController finance;

  @override
  State<FeeSimulatorPartWidget> createState() => _FeeSimulatorPartWidgetState();
}

class _FeeSimulatorPartWidgetState extends State<FeeSimulatorPartWidget>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _price = TextEditingController();
  final TextEditingController _quantity = TextEditingController(text: '1');
  final TextEditingController _discount = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _price.dispose();
    _quantity.dispose();
    _discount.dispose();
    super.dispose();
  }

  void _workItOut() {
    FocusScope.of(context).unfocus();
    widget.finance.simulate(<String, dynamic>{
      'unit_price': _price.text.trim(),
      'quantity': _quantity.text.trim().isEmpty ? '1' : _quantity.text.trim(),
      if (_discount.text.trim().isNotEmpty) 'discount': _discount.text.trim(),
      if (_discount.text.trim().isNotEmpty) 'discount_type': 'flat',
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: <Widget>[
            PriceTagWidget(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _field(_price, 'price_you_are_considering',
                      isMoney: true, size: 34),
                  const SizedBox(height: 14),
                  Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(flex: 2, child: _field(_quantity, 'quantity')),
                        const SizedBox(width: 12),
                        Expanded(
                            flex: 3,
                            child: _field(_discount, 'your_discount_optional',
                                isMoney: true)),
                      ]),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(getTranslated('fee_simulator_explained', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.mutedText)),
            const SizedBox(height: 24),
            if (widget.finance.isSimulating)
              const LavkooBonesWidget(
                  of: LavkooBones.stage, height: 190, padding: EdgeInsets.zero)
            else if (widget.finance.simulation != null)
              _Shares(result: widget.finance.simulation!),
          ],
        ),
      ),
      LavkooBottomBarWidget(children: <Widget>[
        LavkooBusyButtonWidget(
          isBusy: widget.finance.isSimulating,
          text: getTranslated('work_it_out', context)!,
          onPressed: _workItOut,
        ),
      ]),
    ]);
  }

  Widget _field(TextEditingController controller, String label,
          {bool isMoney = false, double size = 20}) =>
      TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: (isMoney ? MarketMoney.inputFormatters() : null) ??
            <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
        style: LavkooType.figure(size, color: LavkooPalette.of(context).text),
        decoration: writtenOnTheTag(context, label),
      );
}

/// The answer: what the seller is left with, and what became of the rest of the price.
class _Shares extends StatelessWidget {
  const _Shares({required this.result});

  final FeeSimulationModel result;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double discount = result.discountPerUnit * result.quantity;
    String money(double amount) => PriceConverter.convertPrice(context, amount);
    String less(double amount) => '\u2066− ${money(amount)}\u2069';
    final double whole =
        result.sellerReceives + result.commissionAmount + discount;
    int share(double amount) =>
        whole <= 0 ? 0 : (1000 * amount / whole).round();

    return LavkooReceiptWidget(
      head: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(getTranslated('you_receive', context)!,
            style: LavkooType.title.copyWith(color: palette.text)),
        const SizedBox(height: 4),
        LavkooCountWidget(money(result.sellerReceives),
            size: 42, color: palette.text, markColor: palette.accent),
        const SizedBox(height: 12),
        LavkooSplitBarWidget(height: 14, parts: <(int, Color)>[
          (share(result.sellerReceives), palette.successMark),
          (share(result.commissionAmount), palette.accent),
          (share(discount), palette.rest),
        ]),
        const SizedBox(height: 10),
        Text(_rate(context),
            style: LavkooType.note.copyWith(color: palette.secondText)),
      ]),
      lines: <Widget>[
        LavkooFactWidget(
            name: '${getTranslated('customer_pays', context)} × '
                '${result.quantity}',
            value: money(result.gross)),
        if (result.discountPerUnit > 0)
          LavkooFactWidget(
              name: getTranslated('your_discount', context)!,
              value: less(discount)),
        LavkooFactWidget(
            name: getTranslated('marketplace_commission', context)!,
            value: less(result.commissionAmount)),
      ],
      // Named rather than estimated: a plausible number a seller prices against is worse than an honest
      // gap.
      foot: Text(
          '${getTranslated('not_included', context)}: '
          '${result.excludes.map((String part) => getTranslated('excludes_$part', context) ?? part).join('، ')}',
          style: LavkooType.note.copyWith(color: palette.mutedText)),
    );
  }

  /// A percentage of nothing is undefined, not nought per cent.
  String _rate(BuildContext context) => result.effectiveRatePercent == null
      ? getTranslated('no_rate_to_show_on_a_free_line', context)!
      : <String>[
          '${getTranslated('effective_rate', context)}: '
              '${lavkooApart(AmountInWords.percent('${result.effectiveRatePercent}', language: AmountInWords.languageOf(context)))}',
          if (result.ruleLabel != null) result.ruleLabel!,
        ].join('\n');
}
