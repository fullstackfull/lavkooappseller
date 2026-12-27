import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_order_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManOrderListScreen extends StatefulWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManOrderListScreen({super.key, this.deliveryMan});

  @override
  State<DeliveryManOrderListScreen> createState() => _DeliveryManOrderListScreenState();
}

class _DeliveryManOrderListScreenState extends State<DeliveryManOrderListScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final history = deliveryManController.deliverymanOrderList;
      final orders = history?.orders;

      if (deliveryManController.deliveryManDetails == null) {
        return const SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: LavkooBonesWidget(height: 104, count: 5, padding: EdgeInsets.fromLTRB(16, 6, 16, 16)),
        );
      }
      if (orders?.isEmpty ?? true) {
        return LavkooEmptyWidget(
          scene: LavkooScene.receipt,
          title: getTranslated('no_order_found', context)!,
          note: getTranslated('no_rider_order_note', context),
        );
      }

      return RefreshIndicator(
        onRefresh: () => deliveryManController.getDeliveryManOrderList(context, 1, widget.deliveryMan!.id),
        child: SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          child: PaginatedListViewWidget(
            scrollController: scrollController,
            totalSize: history!.totalSize,
            offset: int.tryParse(history.offset!),
            onPaginate: (int? offset) async {
              await deliveryManController.getDeliveryManOrderList(context, offset!, widget.deliveryMan!.id,
                  reload: false);
            },
            itemView: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: orders!.length,
              padding: EdgeInsets.zero,
              itemBuilder: (_, int index) =>
                  DeliveryManOrderHistoryWidget(orderModel: orders[index]).animateListEntrance(index),
            ),
          ),
        ),
      );
    });
  }
}
