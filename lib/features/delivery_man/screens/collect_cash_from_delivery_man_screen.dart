import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';

import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_collected_cash_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class CollectedCashFromDeliveryManScreen extends StatefulWidget {
  final DeliveryMan? deliveryMan;
  const CollectedCashFromDeliveryManScreen({super.key, this.deliveryMan});

  @override
  State<CollectedCashFromDeliveryManScreen> createState() => _CollectedCashFromDeliveryManScreenState();
}

class _CollectedCashFromDeliveryManScreenState extends State<CollectedCashFromDeliveryManScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final collected = deliveryManController.collectedCashModel;
      final rows = collected?.collectedCash;

      if (collected == null) {
        return const SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: LavkooBonesWidget(height: 72, count: 6, padding: EdgeInsets.fromLTRB(16, 6, 16, 16)),
        );
      }
      if (rows?.isEmpty ?? true) {
        return LavkooEmptyWidget(
          scene: LavkooScene.card,
          title: getTranslated('no_cash_collected_yet', context)!,
          note: getTranslated('no_cash_collected_yet_note', context),
        );
      }

      return RefreshIndicator(
        onRefresh: () => deliveryManController.getDeliveryCollectedCashList(context, widget.deliveryMan!.id, 1),
        child: SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          child: PaginatedListViewWidget(
            scrollController: scrollController,
            totalSize: collected.totalSize,
            offset: int.parse(collected.offset.toString()),
            onPaginate: (int? offset) =>
                deliveryManController.getDeliveryCollectedCashList(context, widget.deliveryMan!.id, offset!),
            itemView: LavkooRowsWidget(margin: EdgeInsets.zero, children: [
              for (final (int index, row) in rows!.indexed)
                DeliveryManCollectedCashCardWidget(collectedCash: row, index: index),
            ]).animateSectionEntrance(index: 0),
          ),
        ),
      );
    });
  }
}
