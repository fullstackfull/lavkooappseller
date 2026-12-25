import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';

/// All of what a coupon says, in a sheet.
class CouponDetailsDialogWidget extends StatelessWidget {
  final Coupons? coupons;
  const CouponDetailsDialogWidget({super.key, this.coupons});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Coupons coupon = coupons!;
    final bool isFreeDelivery = coupon.couponType == 'free_delivery';

    return LavkooSheetWidget(
      title: coupon.title ?? '',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              isFreeDelivery
                  ? getTranslated('free_delivery', context)!
                  : '${coupon.discountType == 'amount' ? PriceConverter.convertPrice(context, coupon.discount) : '${plainNumber(coupon.discount)}%'} ${getTranslated('off', context)}',
              style: robotoBold.copyWith(fontSize: 24, height: 1.4, color: palette.primary),
            ),
          ),
          const SizedBox(width: 12),
          CouponCodeWidget(code: coupon.code ?? ''),
        ]),
        const SizedBox(height: 14),
        LavkooFactWidget(name: getTranslated('coupon_type', context)!, value: getTranslated(coupon.couponType, context)),
        LavkooFactWidget(name: getTranslated('min_purchase', context)!, value: PriceConverter.convertPrice(context, coupon.minPurchase)),
        if (!isFreeDelivery)
          LavkooFactWidget(name: getTranslated('max_discount', context)!, value: PriceConverter.convertPrice(context, coupon.maxDiscount)),
        if (coupon.customerId == 0)
          LavkooFactWidget(name: getTranslated('coupon_for', context)!, value: getTranslated('all_customer', context)),
        LavkooFactWidget(name: getTranslated('user_limit', context)!, value: plainNumber(coupon.limit)),
        LavkooFactWidget(name: getTranslated('start_date', context)!, value: DateConverter.isoStringToLocalDateOnly(coupon.startDate!)),
        LavkooFactWidget(name: getTranslated('expire_date', context)!, value: DateConverter.isoStringToLocalDateOnly(coupon.expireDate!)),
      ]),
    );
  }
}
