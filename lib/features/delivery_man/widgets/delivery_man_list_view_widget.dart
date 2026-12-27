import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManListViewWidget extends StatelessWidget {
  const DeliveryManListViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final riders = deliveryManController.listOfDeliveryMan;

      if (riders == null) {
        return const SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: LavkooBonesWidget(height: 92, count: 6, padding: EdgeInsets.fromLTRB(16, 4, 16, 16)),
        );
      }
      if (riders.isEmpty) {
        return LavkooEmptyWidget(
          scene: LavkooScene.van,
          title: getTranslated('no_deliveryman_found', context)!,
          note: getTranslated('no_deliveryman_found_note', context),
        );
      }

      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: riders.length,
        itemBuilder: (_, int index) =>
            DeliveryManCardWidget(deliveryMan: riders[index]).animateListEntrance(index),
      );
    });
  }
}
