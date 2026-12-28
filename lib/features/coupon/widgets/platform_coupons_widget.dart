import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_card_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_details_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The platform's coupons that apply to the shop, to be read, each with who pays for its discount.
class PlatformCouponsWidget extends StatelessWidget {
  final List<Coupons> coupons;

  /// What the shop answered to those that ask it to pay a part.
  final PlatformOffersController? platformOffers;

  const PlatformCouponsWidget({super.key, required this.coupons, this.platformOffers});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: Listenable.merge(<Listenable?>[platformOffers]), builder: (BuildContext context, _) => _list(context));

  Widget _list(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      LavkooSectionTitleWidget(
        title: getTranslated('coupons_of_the_platform', context) ?? '',
        padding: const EdgeInsets.only(top: 18, bottom: 12),
      ),
      for (final Coupons coupon in coupons)
        CouponCardWidget(
          coupon: coupon,
          onTap: () => showLavkooSheet<void>(context, (_) => CouponDetailsDialogWidget(coupon: coupon)),
          note: getTranslated(_whoPays(coupon), context),
        ),
    ]);
  }

  /// Where shops are asked first, a coupon that names the shop is the platform's to pay until the shop agreed to it.
  String _whoPays(Coupons coupon) {
    final bool paysOnlyOnceItAgreed = platformOffers?.isOffered ?? false;
    if (!paysOnlyOnceItAgreed) {
      return coupon.couponBearer == 'seller' ? 'discount_paid_by_your_shop' : 'discount_paid_by_the_platform';
    }

    return platformOffers?.offerOfCoupon(coupon.code)?.shopPaysNow ?? false
        ? 'your_shop_pays_its_part_of_the_discount'
        : 'discount_paid_by_the_platform';
  }
}
