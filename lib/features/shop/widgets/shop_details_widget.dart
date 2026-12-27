import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/vacation_mode_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_card_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_state_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/status_change_botomsheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class ShopDetailsWidget extends StatelessWidget {
  const ShopDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopController>(builder: (context, shopInfo, _) {
      final ShopModel? shop = shopInfo.shopModel;
      final bool isOpen = shop?.temporaryClose ?? false;

      return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            const ShopCardWidget().animateSectionEntrance(index: 0),
            ShopStateNoticeWidget(shop: shop).animateSectionEntrance(index: 1),
            if (shopInfo.showAddProductWarning &&
                shop?.totalProducts != null &&
                (shop?.totalProducts ?? 0) < 1)
              _firstProduct(context, shopInfo),
            LavkooRowsWidget(
              title: getTranslated('setup_store_mode', context),
              margin: const EdgeInsets.only(top: 12),
              children: [
                LavkooSwitchRowWidget(
                  icon: Icons.storefront_outlined,
                  title: getTranslated('store_availability', context)!,
                  note: getTranslated('turning_off_the_status_will', context),
                  value: isOpen,
                  onChanged: (_) => _askToTurn(context, shopInfo),
                ),
                Semantics(
                  hint: getTranslated('setup_vacation_mode', context),
                  child: LavkooRowWidget(
                    icon: Icons.beach_access_outlined,
                    color: isOpen ? null : LavkooPalette.of(context).mutedText,
                    title: getTranslated('go_vacation_mode', context)!,
                    note: getTranslated('if_you_turn_on_your_shop', context),
                    trailing: shop?.vacationStatus ?? false
                        ? LavkooPillWidget(
                            text: getTranslated('active', context)!,
                            color: LavkooPalette.of(context).success)
                        : null,
                    onTap: isOpen
                        ? () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) => const VacationModeScreen()))
                        : null,
                  ),
                ),
              ],
            ).animateSectionEntrance(index: 2),
          ]);
    });
  }

  Widget _firstProduct(BuildContext context, ShopController shopInfo) {
    return LavkooNoticeWidget(
      icon: Icons.inventory_2_outlined,
      margin: const EdgeInsets.only(top: 12),
      action: LavkooIconButtonWidget(
        icon: Icons.close_rounded,
        label: getTranslated('close', context)!,
        onTap: () => shopInfo.setShowAddProductWarning(false),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(getTranslated('manage_your_shop_decoration', context)!),
        TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => const AddProductTabView(fromHome: false))),
          child: Text(getTranslated('add_new_product', context)!),
        ),
      ]),
    );
  }

  void _askToTurn(BuildContext context, ShopController shopInfo) {
    final bool isOpen = shopInfo.shopModel?.temporaryClose ?? false;

    showLavkooSheet<void>(
        context,
        (_) => StatusChangeBottomSheetWidget(
              title: getTranslated(
                  isOpen
                      ? 'do_you_want_to_make_your_store'
                      : 'do_you_want_to_make_your_store_unavailable',
                  context)!,
              subtitle: getTranslated(
                  isOpen
                      ? 'turning_on_the_status_will_activate'
                      : 'turning_on_the_status_will_deactivate',
                  context),
              onNoPressed: () {},
              onYesPressed: () => shopInfo.shopTemporaryClose(
                  context, shopInfo.shopModel!.temporaryClose! ? 1 : 0),
            ));
  }
}
