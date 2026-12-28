import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_breakdown_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What this order is worth to the seller, as one figure first, and then how it came to that.
///
/// The total the customer paid is not the seller's number — commission, tax and
/// sometimes shipping come out of it — and until now nothing said what was left.
///
/// Where the marketplace has not booked the earning yet the card says so and
/// shows no figure. That is the point: a seller reads "you receive" as what will
/// land in their account, so it may only come from the record that will pay
/// them. A plausible estimate in that slot would be a lie with a decimal point.
class OrderEarningWidget extends StatelessWidget {
  const OrderEarningWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderDetailsController details =
        context.watch<OrderDetailsController>();
    final OrderFeesModel? fees = details.breakdown?.fees;

    if (fees == null) {
      return details.isBreakdownLoading
          ? const LavkooBonesWidget(
              height: 150, padding: EdgeInsets.only(bottom: 12))
          : const SizedBox.shrink();
    }

    return LavkooGroupWidget(
      title: getTranslated('your_earning', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _WhatIsLeft(fees: fees),
          const LavkooDottedLineWidget(height: 29),
          _HowItCameToThat(fees: fees),
          if (fees.ledger.isNotEmpty) ...<Widget>[
            const LavkooDottedLineWidget(height: 29),
            for (final OrderLedgerEntryModel entry in fees.ledger)
              _Booked(entry: entry),
          ],
        ],
      ),
    );
  }
}

class _WhatIsLeft extends StatelessWidget {
  const _WhatIsLeft({required this.fees});

  final OrderFeesModel fees;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double? left = fees.sellerReceives;
    final double commission = fees.commissionAmount ?? 0;

    if (left == null) {
      return Row(children: <Widget>[
        Icon(Icons.hourglass_empty_rounded, size: 20, color: palette.warning),
        const SizedBox(width: 10),
        Expanded(
          child: Text(getTranslated('earning_not_recorded_yet', context)!,
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.secondText)),
        ),
      ]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(getTranslated('you_receive', context)!,
            style: LavkooType.note.copyWith(color: palette.mutedText)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: LavkooFigureText(PriceConverter.convertPrice(context, left),
              size: 38, color: palette.success),
        ),
        if (left > 0 && commission > 0) ...<Widget>[
          const SizedBox(height: 10),
          LavkooSplitBarWidget(height: 8, parts: <(int, Color)>[
            ((left * 1000).round(), palette.successMark),
            ((commission * 1000).round(), palette.accent),
          ]),
          const SizedBox(height: 7),
          Row(children: <Widget>[
            _OfTheBar(name: 'the_shop_of_it', color: palette.successMark),
            const Spacer(),
            _OfTheBar(name: 'the_platform_of_it', color: palette.accent),
          ]),
        ],
      ],
    );
  }
}

class _OfTheBar extends StatelessWidget {
  const _OfTheBar({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(getTranslated(name, context)!,
              style: LavkooType.small
                  .copyWith(color: LavkooPalette.of(context).secondText)),
        ],
      );
}

class _HowItCameToThat extends StatelessWidget {
  const _HowItCameToThat({required this.fees});

  final OrderFeesModel fees;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String money(double? amount) =>
        PriceConverter.convertPrice(context, amount);
    Widget row(String name, String value, {Color? color}) => LavkooFactWidget(
        name: getTranslated(name, context)!, value: value, color: color);
    final bool goesToOthers = _isAllOfItFromTheGoods;
    final List<Widget> onTheBill = <Widget>[
      if (fees.itemsTax > 0) row('tax', money(fees.itemsTax)),
      if ((fees.shippingCost ?? 0) > 0)
        row(fees.isShippingFree ? 'shipping_free' : 'shipping',
            money(fees.shippingCost)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        row('items_total', money(fees.itemsPrice)),
        if (fees.itemsDiscount > 0)
          row('discount', '- ${money(fees.itemsDiscount)}'),
        if (!goesToOthers) ...onTheBill,
        if (fees.commissionAmount != null)
          row('marketplace_commission', '- ${money(fees.commissionAmount)}',
              color: palette.warning),

        // The rule, not just the amount: one lump sum says what was taken, the
        // rule says why.
        for (final OrderCommissionRuleModel rule in fees.rules)
          if (rule.label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(_wordsOf(rule),
                  style: LavkooType.small.copyWith(
                      fontWeight: FontWeight.w500, color: palette.mutedText)),
            ),
        for (final OrderDiscountShareModel share in fees.discounts) ...<Widget>[
          row(share.source == 'set' ? 'discount_of_a_set' : 'coupon_discount',
              money(share.discount)),
          if (share.paidByThePlatform > 0)
            _Within(
                child: row('paid_by_the_platform',
                    money(share.paidByThePlatform),
                    color: palette.success)),
          if (share.paidByTheShop > 0)
            _Within(
                child: row('paid_by_your_shop', money(share.paidByTheShop),
                    color: palette.warning)),
        ],
        if (goesToOthers && onTheBill.isNotEmpty) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            child: Text(getTranslated('on_the_bill_not_in_your_share', context)!,
                style: LavkooType.small.copyWith(color: palette.mutedText)),
          ),
          ...onTheBill,
        ],
      ],
    );
  }

  /// Whether the goods less their discount and the commission are already all that the shop receives, so that tax and
  /// delivery stand on the customer's bill and not in the shop's share.
  bool get _isAllOfItFromTheGoods {
    final double? left = fees.sellerReceives;
    if (left == null || fees.discounts.isNotEmpty) return false;
    final double fromTheGoods =
        fees.itemsPrice - fees.itemsDiscount - (fees.commissionAmount ?? 0);
    return (fromTheGoods - left).abs() < .005;
  }

  String _wordsOf(OrderCommissionRuleModel rule) {
    final double? percentage = rule.percentage;
    return percentage == null
        ? rule.label!
        : '${rule.label}   \u2066${percentage.toStringAsFixed(percentage % 1 == 0 ? 0 : 2)}%\u2069';
  }
}

/// A part of the line over it.
class _Within extends StatelessWidget {
  const _Within({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsetsDirectional.only(start: 3),
        padding: const EdgeInsetsDirectional.only(start: 13),
        decoration: BoxDecoration(
          border: BorderDirectional(
              start: BorderSide(
                  color: LavkooPalette.of(context).strongBorder, width: 1.5)),
        ),
        child: child,
      );
}

/// A line of the account this order wrote, and from when its amount can be paid out: the most asked
/// question about a seller's balance.
class _Booked extends StatelessWidget {
  const _Booked({required this.entry});

  final OrderLedgerEntryModel entry;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isIncoming = entry.credit > 0;
    final bool isWaitedFor =
        entry.status == 'pending' && entry.availableAt != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: LavkooFairLineWidget(
        words: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
                getTranslated('ledger_${entry.entryType}', context) ??
                    entry.entryType,
                style: LavkooType.note.copyWith(color: palette.text)),
            if (isWaitedFor)
              Text(
                  '${getTranslated('available_on', context)} '
                  '${DayNames.day(context, entry.availableAt)}',
                  style: LavkooType.small.copyWith(
                      fontWeight: FontWeight.w500, color: palette.mutedText)),
          ],
        ),
        figure: LavkooFigureText(
            isIncoming
                ? PriceConverter.convertPrice(context, entry.credit)
                : '- ${PriceConverter.convertPrice(context, entry.debit)}',
            size: 16.5,
            weight: 450,
            color: isIncoming ? palette.success : palette.text),
      ),
    );
  }
}
