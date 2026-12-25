import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Whether customers can order from the shop today, and until when they cannot.
class ShopStateNoticeWidget extends StatelessWidget {
  const ShopStateNoticeWidget({super.key, required this.shop});

  final ShopModel? shop;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOpen = shop?.temporaryClose ?? false;

    if (shop?.vacationStatus ?? false) {
      final DateTime? from = DayNames.dateOnly(shop?.vacationStartDate);
      final DateTime? to = DayNames.dateOnly(shop?.vacationEndDate);

      return LavkooNoticeWidget(
        icon: Icons.beach_access_outlined,
        color: palette.error,
        title: isOpen
            ? [
                getTranslated('you_have_scheduled_shop', context)!,
                if (from != null) DayNames.day(context, from),
                if (to != null) ...[
                  getTranslated('to', context)!,
                  DayNames.day(context, to)
                ],
              ].join(' ')
            : getTranslated('your_shop_is_currently', context),
        child: Text(isOpen
            ? getTranslated('if_you_wish_to_reopen_your_shop', context)!
            : '${getTranslated('shop_availability_status', context)} ${getTranslated('is_turned_off', context)}'),
      );
    }
    if (!isOpen) {
      return LavkooNoticeWidget(
        icon: Icons.storefront_outlined,
        color: palette.warning,
        title: getTranslated('your_shop_is_currently', context),
        child: Text(
            '${getTranslated('shop_availability_status', context)} ${getTranslated('is_turned_off', context)}'),
      );
    }
    return LavkooNoticeWidget(
      icon: Icons.check_circle_outline_rounded,
      color: palette.success,
      child: Text(getTranslated('your_shop_is_running_up_do_date', context)!),
    );
  }
}
