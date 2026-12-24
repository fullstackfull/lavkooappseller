import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_card_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The platform's coupons that apply to the shop, to be read, each with who pays for its discount.
class PlatformCouponsWidget extends StatelessWidget {
  final List<Coupons> coupons;
  const PlatformCouponsWidget({super.key, required this.coupons});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
          top: Dimensions.paddingSizeDefault,
          bottom: Dimensions.paddingSizeSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault),
            child: Text(getTranslated('coupons_of_the_platform', context) ?? '',
                style: robotoBold),
          ),
          for (final Coupons coupon in coupons) ...[
            CouponCardWidget(coupons: coupon),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeExtraSmall,
                Dimensions.paddingSizeDefault,
                0,
              ),
              child: Text(
                getTranslated(
                      coupon.couponBearer == 'seller'
                          ? 'discount_paid_by_your_shop'
                          : 'discount_paid_by_the_platform',
                      context,
                    ) ??
                    '',
                style:
                    robotoRegular.copyWith(color: Theme.of(context).hintColor),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
