import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/business_setup_guideline.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The head of the pages of the shop: its name, the guide of the open part, and the way to the others.
class MyShopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MyShopAppBar({super.key, required this.title});

  final String? title;

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      CustomAppBarWidget(
        title: title,
        isAction: true,
        isFilter: true,
        widget: LavkooIconButtonWidget(
          icon: Icons.help_outline_rounded,
          label: getTranslated('business_setup_guideline', context)!,
          onTap: () => showLavkooSheet<void>(
              context, (_) => const BusinessSetupGuideline()),
        ),
        onBackPressed: () => shops.myShopPageIndex == 0
            ? Navigator.maybePop(context)
            : shops.setShopPageIndex(0),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
        child: LavkooSegmentsWidget<int>(
          segments: <int, String>{
            0: getTranslated('shop_details', context)!,
            1: getTranslated('payment_info', context)!,
            2: getTranslated('other_setup', context)!,
          },
          chosen: shops.myShopPageIndex,
          onChosen: shops.setShopPageIndex,
        ),
      ),
    ]);
  }

  @override
  Size get preferredSize => const Size(double.maxFinite, 112);
}
