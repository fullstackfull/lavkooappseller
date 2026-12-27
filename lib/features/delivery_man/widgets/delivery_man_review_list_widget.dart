import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_review_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManReviewListWidget extends StatelessWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManReviewListWidget({super.key, this.deliveryMan});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final reviews = deliveryManController.deliveryManReviewList;

      if (reviews.isEmpty) {
        return LavkooEmptyWidget(
          scene: LavkooScene.star,
          title: getTranslated('no_rider_review_yet', context)!,
          note: getTranslated('no_rider_review_yet_note', context),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        itemCount: reviews.length,
        itemBuilder: (_, int index) =>
            DeliveryManReviewCardWidget(reviewModel: reviews[index]).animateListEntrance(index),
      );
    });
  }
}
