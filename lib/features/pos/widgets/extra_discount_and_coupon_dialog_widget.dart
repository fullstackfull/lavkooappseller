import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/coupon_discount_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/figure_field_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/on_the_bill_already_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The goods of a bill before a discount and after it, as they are written.
typedef GoodsWithADiscount = ({String before, String after});

/// The discount a cashier gives on the whole bill, in money or as a part of it. While it is written, the sheet says what
/// the goods come to with it; once it is given the bill itself shows it.
class ExtraDiscountAndCouponDialogWidget extends StatelessWidget {
  const ExtraDiscountAndCouponDialogWidget({
    super.key,
    required this.payable,
    this.withTheDiscount,
    this.given,
    this.onTakeOff,
  });

  final double payable;

  /// What the goods come to with what is written, or nothing where that cannot be given.
  final GoodsWithADiscount? Function(double written, String? type)?
      withTheDiscount;

  /// What the discount on the bill takes off already, and what takes that discount off the bill again.
  final String? given;
  final VoidCallback? onTakeOff;

  @override
  Widget build(BuildContext context) => Consumer<CouponDiscountController>(
        builder: (BuildContext context,
            CouponDiscountController couponDiscountController, _) {
          final bool isAmountDiscount =
              couponDiscountController.discountTypeIndex == 0;

          return ListenableBuilder(
            listenable: couponDiscountController.extraDiscountController,
            builder: (BuildContext context, _) {
              final String written =
                  couponDiscountController.extraDiscountController.text;

              return LavkooDeedSheetWidget(
                title: getTranslated('extra_discount', context)!,
                action: getTranslated('apply', context)!,
                done: getTranslated('discount_is_on_the_bill', context)!,
                refused: getTranslated('discount_cannot_be_given', context)!,
                filled: (written, isAmountDiscount),
                isReady: written.isNotEmpty,
                onDeed: () async {
                  final String? why = couponDiscountController
                      .applyCouponCodeAndExtraDiscount(context, payable);
                  if (why == null) Navigator.pop(context);

                  return why;
                },
                about: given == null
                    ? null
                    : (BuildContext context, _) => OnTheBillAlreadyWidget(
                        icon: Icons.percent_rounded,
                        takesOff: given!,
                        onTakeOff: onTakeOff!),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: <Widget>[
                    LavkooSegmentsWidget<String>(
                      segments: <String, String>{
                        for (final String type in <String>['amount', 'percent'])
                          type: getTranslated(type, context)!,
                      },
                      chosen: isAmountDiscount ? 'amount' : 'percent',
                      onChosen: (String type) => couponDiscountController
                        ..setSelectedDiscountType(type)
                        ..setDiscountTypeIndex(type == 'amount' ? 0 : 1, true),
                    ),
                    _howMuch(context, couponDiscountController),
                    _GoodsAfterIt(
                        goods: withTheDiscount?.call(
                            double.tryParse(written) ?? 0,
                            couponDiscountController.selectedDiscountType)),
                  ],
                ),
              );
            },
          );
        },
      );

  Widget _howMuch(BuildContext context,
      CouponDiscountController couponDiscountController) {
    final bool isAmountDiscount =
        couponDiscountController.discountTypeIndex == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: <Widget>[
        Text(getTranslated('discount_hint', context)!,
            style: LavkooType.label
                .copyWith(color: LavkooPalette.of(context).secondText)),
        Semantics(
          label: getTranslated(
              isAmountDiscount ? 'discount_amount' : 'discount_percentage',
              context),
          child: FigureFieldWidget(
            controller: couponDiscountController.extraDiscountController,
            textInputType:
                MarketMoney.keyboardType(outsideMarket: TextInputType.number),
            isAmount: !isAmountDiscount || MarketMoney.current() == null,
            inputFormatters:
                isAmountDiscount ? MarketMoney.inputFormatters() : null,
            maxSize: isAmountDiscount ? null : 2,
            hintText: '0',
            size: 44,
            onChanged: (_) {},
          ),
        ),
      ],
    );
  }
}

class _GoodsAfterIt extends StatelessWidget {
  const _GoodsAfterIt({required this.goods});

  final GoodsWithADiscount? goods;

  @override
  Widget build(BuildContext context) {
    final GoodsWithADiscount? goods = this.goods;

    return LavkooGrowWidget(
      child: goods == null
          ? const SizedBox(width: double.infinity)
          : Column(children: <Widget>[
              LavkooFactWidget(
                  name: getTranslated('goods_before_the_discount', context)!,
                  value: goods.before,
                  color: LavkooPalette.of(context).secondText),
              LavkooFactWidget(
                  name: getTranslated('goods_after_the_discount', context)!,
                  value: goods.after,
                  isStrong: true),
            ]),
    );
  }
}
