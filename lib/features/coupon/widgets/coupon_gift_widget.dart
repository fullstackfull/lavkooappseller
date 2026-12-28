import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_off_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What a coupon being written gives: money off or a free delivery, and of the money how much. The figure
/// is typed as large as it will stand on the ticket.
class CouponGiftWidget extends StatelessWidget {
  const CouponGiftWidget(
      {super.key, required this.amount, required this.fault});

  final TextEditingController amount;
  final String? fault;

  static const Map<String, IconData> _pictures = <String, IconData>{
    'discount_on_purchase': Icons.local_offer_outlined,
    'free_delivery': Icons.local_shipping_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final CouponController coupon = context.watch<CouponController>();

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          IntrinsicHeight(
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: <Widget>[
                  for (final String type in coupon.couponTypeList)
                    Expanded(
                      child: _Kind(
                        picture: _pictures[type] ?? Icons.local_offer_outlined,
                        name: getTranslated(type, context)!,
                        isChosen: coupon.selectedCouponType == type,
                        onTap: () => coupon.setSelectedCouponType(type),
                      ),
                    ),
                ]),
          ),
          AnimatedSize(
            duration: LavkooMotion.of(context).duration,
            alignment: Alignment.topCenter,
            child: coupon.selectedCouponType == 'discount_on_purchase'
                ? _figure(context, coupon)
                : const SizedBox(width: double.infinity),
          ),
        ]);
  }

  Widget _figure(BuildContext context, CouponController coupon) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: LavkooFieldWidget(
          name: getTranslated('discount_amount', context)!,
          isRequired: true,
          margin: EdgeInsets.zero,
          child: LavkooOffFieldWidget(
            controller: amount,
            fault: fault,
            currencyMark: PriceConverter.currencyMark(context),
            isPercent: coupon.discountTypeName == 'percentage',
            onPercent: (bool isPercent) => coupon.setSelectedDiscountNameType(
                isPercent ? 'percentage' : 'amount'),
          ),
        ),
      );
}

class _Kind extends StatelessWidget {
  const _Kind(
      {required this.picture,
      required this.name,
      required this.isChosen,
      required this.onTap});

  final IconData picture;
  final String name;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      selected: isChosen,
      button: true,
      child: LavkooPressWidget(
        onTap: onTap,
        child: AnimatedContainer(
          duration: LavkooMotion.of(context).duration,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: isChosen
                ? palette.accent.withValues(alpha: .14)
                : palette.surface,
            borderRadius: BorderRadius.circular(LavkooShape.inner),
            border: Border.all(
                color: isChosen ? palette.accent : palette.border,
                width: isChosen ? 1.6 : 1),
          ),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(picture,
                    size: 30,
                    color: isChosen ? palette.accent : palette.mutedText),
                const SizedBox(height: 8),
                Text(name,
                    textAlign: TextAlign.center,
                    style: LavkooType.label.copyWith(
                        color: isChosen ? palette.text : palette.secondText)),
              ]),
        ),
      ),
    );
  }
}
