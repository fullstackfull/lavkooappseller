import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/door_of_the_shop.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Why customers cannot order from the shop, or soon cannot, and how that ends.
class ShopStateNoticeWidget extends StatelessWidget {
  const ShopStateNoticeWidget({super.key, required this.shop});

  final ShopModel shop;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return switch (shop.doorAt(DateTime.now())) {
      ShopDoor.open => const SizedBox.shrink(),
      ShopDoor.closed => LavkooNoticeWidget(
          icon: Icons.storefront_outlined,
          color: palette.warning,
          title: getTranslated('your_shop_is_currently', context),
          child: Text(
              '${getTranslated('shop_availability_status', context)} ${getTranslated('is_turned_off', context)}'),
        ),
      ShopDoor.away || ShopDoor.awaySoon => LavkooNoticeWidget(
          icon: Icons.beach_access_outlined,
          title: _days(context),
          child:
              Text(getTranslated('if_you_wish_to_reopen_your_shop', context)!),
        ),
    };
  }

  String _days(BuildContext context) {
    final DateTime? from = DayNames.dateOnly(shop.vacationStartDate);
    final DateTime? to = DayNames.dateOnly(shop.vacationEndDate);
    if (shop.isAwayUntilItSays || from == null || to == null) {
      return '${getTranslated('vacation_mode', context)}: ${getTranslated('until_i_change', context)}';
    }

    return '${getTranslated('you_have_scheduled_shop', context)} ${lavkooApart(DayNames.range(context, from, to))}';
  }
}
