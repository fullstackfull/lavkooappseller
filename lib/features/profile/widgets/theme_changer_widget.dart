import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';
import 'package:syriacosmeticsmanger/features/bank_info/screens/bank_info_screen.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/sign_out_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_list_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/setting_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/category_wise_shipping_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/product_wise_shipping_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';

class ThemeChangerWidget extends StatelessWidget {
  const ThemeChangerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Provider.of<ThemeController>(context).darkTheme;

    return Column(children: [
      LavkooRowsWidget(title: getTranslated('settings', context), children: [
        LavkooSwitchRowWidget(
          icon: isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
          title: getTranslated('dark_theme', context)!,
          note: isDark ? null : getTranslated('light_theme', context),
          value: isDark,
          onChanged: (_) => Provider.of<ThemeController>(context, listen: false).toggleTheme(),
        ),
        LavkooRowWidget(
          icon: Icons.local_shipping_outlined,
          title: getTranslated('shipping_method', context)!,
          onTap: () {
            if(Provider.of<ShippingController>(context, listen: false).selectedShippingType == "category_wise"){
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CategoryWiseShippingScreen()));
            }else if(Provider.of<ShippingController>(context, listen: false).selectedShippingType == "order_wise"){
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrderWiseShippingScreen()));
            }else{
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductWiseShippingWidget()));
            }
          },
        ),
        LavkooRowWidget(
          icon: Icons.settings_outlined,
          title: getTranslated('settings', context)!,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_)=>const SettingsScreen())),
        ),
        LavkooRowWidget(
          icon: Icons.account_balance_outlined,
          title: getTranslated('bank_info', context)!,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_)=> const BankInfoScreen())),
        ),
      ]),
      LavkooRowsWidget(children: [
        LavkooRowWidget(
          icon: Icons.delete_outline_rounded,
          color: LavkooPalette.of(context).error,
          title: getTranslated('delete_account', context)!,
          onTap: () => showLavkooSheet(context, (_) => const SignOutConfirmationDialogWidget(isDelete: true)),
        ),
      ]),
    ]);
  }
}
