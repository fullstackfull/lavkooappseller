import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a coupon gives: the figure it takes off, or the van that then costs nothing.
class CouponWorthWidget extends StatelessWidget {
  const CouponWorthWidget(
      {super.key,
      required this.coupon,
      this.typed,
      this.size = 34,
      this.isOnNight = false,
      this.isQuiet = false});

  final Coupons coupon;

  /// The figure as it is being typed into the form, with nothing worked out from it.
  final String? typed;
  final double size;
  final bool isOnNight;
  final bool isQuiet;

  static bool isFreeDelivery(Coupons coupon) =>
      coupon.couponType == 'free_delivery';

  String _figure(BuildContext context) {
    final bool isPercent = coupon.discountType == 'percentage';
    if (typed != null) {
      return isPercent
          ? AmountInWords.percent(typed!, language: AmountInWords.languageOf(context))
          : AmountInWords.typed(typed!,
              mark: PriceConverter.currencyMark(context),
              language: AmountInWords.languageOf(context));
    }
    return isPercent
        ? AmountInWords.percent(plainNumber(coupon.discount), language: AmountInWords.languageOf(context))
        : PriceConverter.convertPrice(context, coupon.discount);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette =
        isOnNight ? LavkooPalette.dark : LavkooPalette.of(context);
    final Color colour = isQuiet ? palette.mutedText : palette.accentBright;
    final Color words = isQuiet ? palette.mutedText : palette.text;

    if (isFreeDelivery(coupon)) {
      return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        Icon(Icons.local_shipping_outlined, size: size * 1.1, color: colour),
        const SizedBox(height: 6),
        Text(getTranslated('free_delivery', context)!,
            textAlign: TextAlign.center,
            style: LavkooType.small.copyWith(color: words)),
      ]);
    }

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      LavkooFigureText(_figure(context),
          size: size,
          weight: 260,
          color: words,
          markColor: colour,
          align: TextAlign.center),
      Text(getTranslated('off', context)!,
          style: LavkooType.small.copyWith(color: colour)),
    ]);
  }
}
