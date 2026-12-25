import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/language/screens/change_language_screen.dart';
import 'package:provider/provider.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/settings/widgets/choose_shipping_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/shipping_main_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Provider.of<SplashController>(context, listen: false).setFromSetting(true);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('settings', context)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        LavkooRowsWidget(title: getTranslated('app_language', context), children: [
          LavkooRowWidget(
            icon: Icons.translate_rounded,
            title: getTranslated('choose_language', context)!,
            onTap: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChooseLanguageScreen())),
          ),
        ]).animateSectionEntrance(index: 0),
        LavkooRowsWidget(title: getTranslated('shipping', context), children: [
          LavkooRowWidget(
            icon: Icons.local_shipping_outlined,
            title: getTranslated('shipping_setting', context)!,
            note: getTranslated('shipping_setting_note', context),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const ChooseShippingDialogWidget(),
            ),
          ),
          LavkooRowWidget(
            icon: Icons.sell_outlined,
            title: getTranslated('shipping_costs', context)!,
            note: getTranslated('shipping_costs_note', context),
            onTap: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShippingMainScreen())),
          ),
        ]).animateSectionEntrance(index: 1),
      ]),
    );
  }
}
