import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Takes the cash a delivery man carries: what he holds, how much of it is taken, and what stays with
/// him.
class CollectedCashFromDeliveryManDialog extends StatefulWidget {
  const CollectedCashFromDeliveryManDialog(
      {super.key,
      this.totalCashInHand,
      this.deliveryManId,
      this.balances = const <RiderBalance>[]});

  final double? totalCashInHand;
  final int? deliveryManId;

  /// Each currency the delivery man holds, or none where [totalCashInHand] is all there is. The one
  /// collected is named to the server, which takes the cash of that currency and no other.
  final List<RiderBalance> balances;

  @override
  CollectedCashFromDeliveryManDialogState createState() =>
      CollectedCashFromDeliveryManDialogState();
}

class CollectedCashFromDeliveryManDialogState
    extends State<CollectedCashFromDeliveryManDialog> {
  final TextEditingController _balanceController = TextEditingController();

  static const List<String> suggestedValue = <String>[
    '500',
    '1000',
    '2000',
    '5000',
    '10000'
  ];

  late RiderBalance? _collected = widget.balances.firstOrNull;

  /// What is wrong with the sum, once it was tried to be taken.
  String? _fault;

  double get _held => _collected?.cashInHand ?? widget.totalCashInHand ?? 0;

  double get _taken => double.tryParse(_balanceController.text.trim()) ?? 0;

  @override
  void dispose() {
    _balanceController.dispose();
    super.dispose();
  }

  void _collect(RiderBalance balance) => setState(() {
        _collected = balance;
        // What was typed was an amount of the other currency.
        _balanceController.clear();
        _fault = null;
      });

  void _write(String sum) => setState(() {
        _balanceController.text = sum;
        _fault = null;
      });

  String _written(double amount) => _collected == null
      ? PriceConverter.convertPrice(context, amount)
      : RiderMoney.ofBalance(context, _collected!, amount);

  void _submit(DeliveryManController riders) {
    final String? fault = _taken <= 0
        ? 'amount_is_required'
        : _taken > _held
            ? 'receive_amount_cantbe_more_then_cash_in_hand'
            : null;
    if (fault != null) {
      setState(() => _fault = getTranslated(fault, context));
      return;
    }

    riders.collectCashFromDeliveryMan(
        context, widget.deliveryManId, _balanceController.text.trim(),
        currencyCode: _collected?.currencyCode);
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();

    return LavkooSheetWidget(
      title: getTranslated('collect_cash', context)!,
      actions: <Widget>[
        CustomButtonWidget(
          btnTxt: getTranslated('collect_cash', context),
          isLoading: riders.isLoading,
          onTap: () => _submit(riders),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.balances.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: LavkooSegmentsWidget<RiderBalance>(
                segments: <RiderBalance, String>{
                  for (final RiderBalance balance in widget.balances)
                    balance: balance.currencyCode,
                },
                chosen: _collected!,
                onChosen: _collect,
                isWide: true,
              ),
            ),
          _Purse(
              held: _held,
              taken: _taken.clamp(0, _held).toDouble(),
              written: _written),
          const SizedBox(height: 20),
          LavkooFieldWidget(
            name: getTranslated('you_take', context)!,
            fault: _fault,
            margin: const EdgeInsets.only(bottom: 12),
            child: _amountField(_collected),
          ),
          Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
            if (_held > 0)
              _suggestion(getTranslated('all_he_holds', context)!,
                  plainNumber(_held), isAll: true),
            for (final String value in suggestedValue)
              if (double.parse(value) < _held) _suggestion(value, value),
          ]),
        ],
      ),
    );
  }

  Widget _amountField(RiderBalance? collected) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TextFormField(
      inputFormatters: <TextInputFormatter>[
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
      textInputAction: TextInputAction.done,
      style: LavkooType.figure(28, weight: 300, color: palette.text),
      decoration: InputDecoration(
        hintText: '0',
        hintStyle: LavkooType.figure(28,
            weight: 300, color: palette.mutedText.withValues(alpha: .6)),
        enabledBorder: _fault == null
            ? null
            : Theme.of(context).inputDecorationTheme.errorBorder,
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 16),
          child: Text(
              collected?.currencyCode ?? PriceConverter.currencyMark(context),
              style: LavkooType.label
                  .copyWith(fontSize: 15, color: palette.secondText)),
        ),
        suffixIconConstraints: const BoxConstraints(),
      ),
      onChanged: (_) => setState(() => _fault = null),
    );
  }

  Widget _suggestion(String name, String sum, {bool isAll = false}) =>
      LavkooChipWidget(
        icon: isAll ? Icons.payments_outlined : null,
        label: name,
        isChosen: null,
        onTap: () => _write(sum),
      );
}

/// What a delivery man holds, of which the part that is taken goes out of the light.
class _Purse extends StatelessWidget {
  const _Purse(
      {required this.held, required this.taken, required this.written});

  final double held;
  final double taken;
  final String Function(double amount) written;

  @override
  Widget build(BuildContext context) {
    final bool isTaking = taken > 0;

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
                getTranslated(
                    held > 0 ? 'available_balance' : 'he_holds_no_cash',
                    context)!,
                style: LavkooType.note.copyWith(color: palette.secondText)),
            const SizedBox(height: 2),
            LavkooFigureText(written(held), size: 34),
            const SizedBox(height: 14),
            _bar(context, palette),
            LavkooGrowWidget(
              child: isTaking
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: LavkooFairLineWidget(
                        words: Text(getTranslated('stays_with_him', context)!,
                            style: LavkooType.note
                                .copyWith(color: palette.secondText)),
                        figure:
                            LavkooFigureText(written(held - taken), size: 19),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        );
      }),
    );
  }

  Widget _bar(BuildContext context, LavkooPalette palette) => ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: SizedBox(
          height: 10,
          child: Stack(fit: StackFit.expand, children: <Widget>[
            ColoredBox(color: palette.strongFill),
            AnimatedFractionallySizedBox(
              duration: LavkooMotion.of(context).duration,
              curve: LavkooMotion.curve,
              alignment: AlignmentDirectional.centerStart,
              widthFactor: held > 0 ? (held - taken) / held : 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
                ),
              ),
            ),
          ]),
        ),
      );
}
