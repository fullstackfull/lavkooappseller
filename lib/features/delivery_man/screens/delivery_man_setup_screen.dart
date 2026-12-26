import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_list_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_screen.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/screens/emergency_contact_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManSetupScreen extends StatelessWidget {
  const DeliveryManSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('delivery_man_setup', context)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        LavkooRowsWidget(children: [
          LavkooRowWidget(
            title: getTranslated('delivery_man_list', context)!,
            icon: Icons.groups_2_outlined,
            note: getTranslated('delivery_man_list_note', context),
            onTap: () => open(const DeliveryManListScreen()),
          ),
          LavkooRowWidget(
            title: getTranslated('add_new_delivery_man', context)!,
            icon: Icons.person_add_alt_rounded,
            note: getTranslated('add_new_delivery_man_note', context),
            onTap: () => open(const AddNewDeliveryManScreen()),
          ),
        ]).animateSectionEntrance(index: 0),
        LavkooRowsWidget(children: [
          LavkooRowWidget(
            title: getTranslated('delivery_withdraws', context)!.trim(),
            icon: Icons.payments_outlined,
            note: getTranslated('delivery_withdraws_note', context),
            onTap: () => open(const DeliveryManWithdrawScreen()),
          ),
          LavkooRowWidget(
            title: getTranslated('emergency_contact_list', context)!,
            icon: Icons.emergency_outlined,
            note: getTranslated('emergency_contact_list_note', context),
            onTap: () => open(const EmergencyContactScreen()),
          ),
        ]).animateSectionEntrance(index: 1),
      ]),
    );
  }
}
