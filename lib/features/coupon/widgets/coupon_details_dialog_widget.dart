import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_life_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_life.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_code_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_worth_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The whole coupon, standing upright in a sheet: what it takes off in the light of the night, under the
/// tear its terms, and at its foot the code.
class CouponDetailsDialogWidget extends StatelessWidget {
  const CouponDetailsDialogWidget({super.key, required this.coupon});

  final Coupons coupon;

  static const double _above = 176;

  @override
  Widget build(BuildContext context) {
    final double above = _above * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5);

    return LavkooSheetWidget(
      title: coupon.title ?? '',
      child: LavkooPaneWidget(
        padding: EdgeInsets.zero,
        isClipped: true,
        outline: LavkooTicketBorder(stub: above, isUpright: true),
        child: Column(children: <Widget>[
          SizedBox(height: above, width: double.infinity, child: _Above(coupon: coupon)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 18), child: LavkooDottedLineWidget()),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(children: <Widget>[
              ..._terms(context),
              const SizedBox(height: 14),
              LavkooLifeWidget(
                  from: DayNames.dateOnly(coupon.startDate),
                  to: DayNames.dateOnly(coupon.expireDate),
                  isQuiet: CouponLife.of(coupon) == CouponLife.over),
              const SizedBox(height: 18),
              CouponCodeWidget(code: coupon.code ?? '', size: 19, isWide: true),
            ]),
          ),
        ]),
      ),
    );
  }

  List<Widget> _terms(BuildContext context) {
    final bool isFreeDelivery = CouponWorthWidget.isFreeDelivery(coupon);

    return <Widget>[
      for (final (String name, String? value) in <(String, String?)>[
        ('coupon_type', getTranslated(coupon.couponType, context)),
        ('min_purchase', PriceConverter.convertPrice(context, coupon.minPurchase)),
        if (!isFreeDelivery) ('max_discount', PriceConverter.convertPrice(context, coupon.maxDiscount)),
        if (coupon.customerId == 0) ('coupon_for', getTranslated('all_customer', context)),
        ('user_limit', plainNumber(coupon.limit)),
        if (coupon.orderCount != null) ('times_used', '${coupon.orderCount}'),
      ])
        LavkooFactWidget(name: getTranslated(name, context)!, value: value),
    ];
  }
}

class _Above extends StatelessWidget {
  const _Above({required this.coupon});

  final Coupons coupon;

  @override
  Widget build(BuildContext context) {
    final CouponLife life = CouponLife.of(coupon);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: LavkooLight.inBrightness(Brightness.light).stage),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
          CouponWorthWidget(coupon: coupon, size: 66, isOnNight: true),
          const SizedBox(height: 6),
          Text(getTranslated(coupon.status == 1 ? life.word : 'inactive', context)!,
              style: LavkooType.note.copyWith(color: LavkooPalette.dark.secondText)),
        ]),
      ),
    );
  }
}
