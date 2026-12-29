import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/till_sum.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/coupon_apply_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/extra_discount_and_coupon_dialog_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The coupon and the discount of a bill, as two small tickets that lie on it: empty until they are used, then with what
/// they take off.
class BillVouchersWidget extends StatelessWidget {
  const BillVouchersWidget({super.key, required this.sum});

  final TillSum sum;

  GoodsWithADiscount? _withTheDiscount(
      BuildContext context, double written, String? type) {
    final double goods = sum.beforeTheExtraDiscount;
    final double takenOff =
        TillSum.takenOff(context, written, type, from: goods);
    if (takenOff <= 0 || takenOff > goods) return null;

    return (
      before: PriceConverter.convertPrice(context, goods),
      after: PriceConverter.convertPrice(context, goods - takenOff),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final CartController till = context.watch<CartController>();
    String? takenOff(double amount) =>
        amount > 0 ? '-${PriceConverter.convertPrice(context, amount)}' : null;
    final String? coupon = takenOff(sum.coupon);
    final String? discount = takenOff(sum.extraDiscount);
    final Widget ofCoupon = _Voucher(
      icon: Icons.sell_outlined,
      name: getTranslated('coupon', context)!,
      worth: coupon,
      onTap: () => showLavkooSheet<void>(
          context,
          (_) => CouponDialogWidget(
              extraDiscountAmount: sum.extraDiscount,
              productDiscountAmount: sum.productDiscount,
              given: coupon)),
    );
    final Widget ofDiscount = _Voucher(
      icon: Icons.percent_rounded,
      name: getTranslated('extra_discount', context)!,
      worth: discount,
      onTap: () => showLavkooSheet<void>(
          context,
          (_) => ExtraDiscountAndCouponDialogWidget(
                payable: sum.beforeTheExtraDiscount,
                withTheDiscount: (double written, String? type) =>
                    _withTheDiscount(context, written, type),
                given: discount,
                onTakeOff: () => till
                  ..setExtraDiscountAmount(0)
                  ..getTaxAmount(),
              )),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (LavkooLetters.areLarge(context))
          Column(spacing: 10, children: <Widget>[ofCoupon, ofDiscount])
        else
          Row(spacing: 10, children: <Widget>[
            Expanded(child: ofCoupon),
            Expanded(child: ofDiscount),
          ]),
        LavkooGrowWidget(
          child: till.hasLostItsDiscounts
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(getTranslated('discounts_fell_away', context)!,
                      style: LavkooType.note
                          .copyWith(height: 1.5, color: palette.warning)),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _Voucher extends StatelessWidget {
  const _Voucher({
    required this.icon,
    required this.name,
    required this.worth,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String? worth;
  final VoidCallback onTap;

  static const double _stub = 44;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isUsed = worth != null;

    return LavkooPaneWidget(
      onTap: onTap,
      padding: EdgeInsets.zero,
      outline: const LavkooTicketBorder(stub: _stub),
      colour: isUsed
          ? Color.alphaBlend(
              palette.accent.withValues(alpha: .14), palette.surface)
          : palette.fill,
      litBy: worth,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Row(children: <Widget>[
          SizedBox(
            width: _stub,
            child: Icon(icon,
                size: 20, color: isUsed ? palette.accent : palette.mutedText),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: LavkooType.small
                          .copyWith(height: 1.25, color: palette.text)),
                  if (isUsed)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: LavkooFigureText(worth!,
                          size: 17, weight: 500, color: palette.text),
                    )
                  else
                    Text(getTranslated('add', context)!,
                        style: LavkooType.small.copyWith(
                            fontWeight: FontWeight.w500,
                            color: palette.mutedText)),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
