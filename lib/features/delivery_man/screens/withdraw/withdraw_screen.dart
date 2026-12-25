import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_list.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManWithdrawScreen extends StatefulWidget {
  const DeliveryManWithdrawScreen({super.key});

  @override
  State<DeliveryManWithdrawScreen> createState() => _DeliveryManWithdrawScreenState();
}

class _DeliveryManWithdrawScreenState extends State<DeliveryManWithdrawScreen> {
  @override
  void initState() {
    Provider.of<DeliveryManController>(context, listen: false).getDeliveryManWithdrawList(1, 'all');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('withdraw_list', context)),
      body: Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
        return Column(children: [
          const SizedBox(height: 6),
          LavkooChoicesWidget<int>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            choices: <int, String>{
              0: getTranslated('all', context) ?? '',
              1: getTranslated('pending', context) ?? '',
              2: getTranslated('accepted', context) ?? '',
              3: getTranslated('denied', context) ?? '',
            },
            chosen: deliveryManController.withdrawTypeIndex,
            onChosen: (int index) => deliveryManController.setIndex(context, index),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async =>
                  deliveryManController.setIndex(context, deliveryManController.withdrawTypeIndex),
              child: const WithdrawListView(),
            ),
          ),
        ]);
      }),
    );
  }
}
