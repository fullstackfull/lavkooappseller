import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';

import 'package:syriacosmeticsmanger/features/delivery_man/widgets/earning_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliverymanEarningListViewWidget extends StatelessWidget {
  final DeliveryMan? deliveryMan;
  final ScrollController? scrollController;
  const DeliverymanEarningListViewWidget({super.key, this.deliveryMan, this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final earning = deliveryManController.deliveryManEarning;

      if (earning == null) return const LavkooBonesWidget(height: 72, count: 5, padding: EdgeInsets.zero);
      if (earning.orders?.isEmpty ?? true) {
        return LavkooEmptyWidget(
          scene: LavkooScene.receipt,
          title: getTranslated('no_order_found', context)!,
          note: getTranslated('no_rider_order_note', context),
        );
      }

      return RefreshIndicator(
        onRefresh: () => deliveryManController.getDeliveryManEarningList(context, 1, deliveryMan!.id),
        child: PaginatedListViewWidget(
          scrollController: scrollController,
          onPaginate: (int? offset) =>
              deliveryManController.getDeliveryManEarningList(context, offset!, deliveryMan!.id, reload: false),
          totalSize: earning.totalSize,
          offset: int.parse(earning.offset!),
          itemView: LavkooRowsWidget(margin: EdgeInsets.zero, children: [
            for (final order in earning.orders!) EarningCardWidget(earning: order),
          ]).animateSectionEntrance(index: 2),
        ),
      );
    });
  }
}
