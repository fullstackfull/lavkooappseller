import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/business_setup_guideline.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class MyShopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;

  const MyShopAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopController>(
      builder: (context, shopInfo, _) => Column(mainAxisSize: MainAxisSize.min, children: [
        CustomAppBarWidget(
          title: title,
          isAction: true,
          isFilter: true,
          widget: LavkooIconButtonWidget(
            icon: Icons.help_outline_rounded,
            label: getTranslated('business_setup_guideline', context)!,
            onTap: () => showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              builder: (_) => const BusinessSetupGuideline(),
            ),
          ),
          onBackPressed: () {
            if (shopInfo.myShopPageIndex != 0) {
              shopInfo.setShopPageIndex(0, isUpdate: true);
            } else {
              Future.microtask(() => Navigator.of(Get.context!).pop());
            }
          },
        ),
        LavkooChoicesWidget<int>(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          choices: <int, String>{
            0: getTranslated('shop_details', context)!,
            1: getTranslated('payment_info', context)!,
            2: getTranslated('other_setup', context)!,
          },
          chosen: shopInfo.myShopPageIndex,
          onChosen: shopInfo.setShopPageIndex,
        ),
      ]),
    );
  }

  @override
  Size get preferredSize => const Size(double.maxFinite, 112);
}
