import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';


class PricingWidget extends StatelessWidget {
  final String? title;
  final String? amount;
  final bool isTotal;
  final bool isCoupon;
  final Function? onTap;
  const PricingWidget({super.key, this.title, this.amount, this.isTotal = false, this.isCoupon = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    if (!isCoupon) return LavkooFactWidget(name: title ?? '', value: amount, isStrong: isTotal);

    return LavkooFactWidget(
      name: title ?? '',
      valueWidget: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(amount ?? '', style: robotoMedium.copyWith(fontSize: 13.5, color: palette.text)),
        IconButton(
          tooltip: getTranslated('coupon_code', context),
          onPressed: onTap as void Function()?,
          icon: Icon(Icons.edit_outlined, size: 18, color: palette.primary),
        ),
      ]),
    );
  }
}
