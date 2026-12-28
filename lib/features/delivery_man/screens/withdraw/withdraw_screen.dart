import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_list.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What delivery men ask to be paid: those that wait as open letters, the answered ones quiet.
class DeliveryManWithdrawScreen extends StatefulWidget {
  const DeliveryManWithdrawScreen({super.key});

  @override
  State<DeliveryManWithdrawScreen> createState() =>
      _DeliveryManWithdrawScreenState();
}

class _DeliveryManWithdrawScreenState extends State<DeliveryManWithdrawScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DeliveryManController>().setIndex(context, 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('withdraw_list', context)),
      body: Column(children: <Widget>[
        const SizedBox(height: 6),
        LavkooChoicesWidget<int>(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          choices: <int, String>{
            0: getTranslated('all', context) ?? '',
            1: getTranslated('wait_for_your_answer', context) ?? '',
            2: getTranslated('accepted', context) ?? '',
            3: getTranslated('denied', context) ?? '',
          },
          chosen: riders.withdrawTypeIndex,
          onChosen: (int index) => riders.setIndex(context, index),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async =>
                riders.setIndex(context, riders.withdrawTypeIndex),
            child: const WithdrawListView(),
          ),
        ),
      ]),
    );
  }
}
