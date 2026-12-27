import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_card.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class WithdrawListView extends StatelessWidget {
  const WithdrawListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final requests = deliveryManController.withdrawList;

      if (requests.isEmpty && deliveryManController.isLoading) {
        return const SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: LavkooBonesWidget(height: 96, count: 6, padding: EdgeInsets.all(16)),
        );
      }
      if (requests.isEmpty) {
        return LavkooEmptyWidget(
          scene: LavkooScene.card,
          title: getTranslated('no_withdraw_request_yet', context)!,
          note: getTranslated('no_withdraw_request_yet_note', context),
        );
      }

      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: requests.length,
        itemBuilder: (_, int index) =>
            WithdrawCardWidget(withdraw: requests[index], index: index).animateListEntrance(index),
      );
    });
  }
}
