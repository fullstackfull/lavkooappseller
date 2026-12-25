import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_card_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_details_dialog_widget.dart';

/// The platform's coupons that apply to the shop, to be read, each with who pays for its discount.
class PlatformCouponsWidget extends StatelessWidget {
  final List<Coupons> coupons;
  const PlatformCouponsWidget({super.key, required this.coupons});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      LavkooSectionTitleWidget(
        title: getTranslated('coupons_of_the_platform', context) ?? '',
        padding: const EdgeInsets.only(top: 14, bottom: 10),
      ),
      for (final Coupons coupon in coupons)
        CouponCardWidget(
          coupons: coupon,
          onTap: () => showLavkooSheet<void>(context, (_) => CouponDetailsDialogWidget(coupons: coupon)),
          note: getTranslated(
              coupon.couponBearer == 'seller' ? 'discount_paid_by_your_shop' : 'discount_paid_by_the_platform', context),
        ),
    ]);
  }
}
