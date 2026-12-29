import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/collected_cash_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_collected_cash_card_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Every time cash was taken from a delivery man, the last one first.
class CollectedCashFromDeliveryManScreen extends StatefulWidget {
  const CollectedCashFromDeliveryManScreen({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  State<CollectedCashFromDeliveryManScreen> createState() =>
      _CollectedCashFromDeliveryManScreenState();
}

class _CollectedCashFromDeliveryManScreenState
    extends State<CollectedCashFromDeliveryManScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Future<void> _read(int page) => context
      .read<DeliveryManController>()
      .getDeliveryCollectedCashList(context, widget.deliveryMan!.id, page);

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final CollectedCashModel? taken = riders.collectedCashModel;

    return RefreshIndicator(
      onRefresh: () => _read(1),
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: taken == null
            ? LavkooUnreadWidget(
                why: riders.whyNotRead('cash'),
                again: () => _read(1),
                waiting: const LavkooBonesWidget(
                    height: 104, count: 5, padding: EdgeInsets.zero),
              )
            : (taken.collectedCash?.isEmpty ?? true)
                ? LavkooEmptyWidget(
                    scene: LavkooScene.card,
                    title: getTranslated('no_cash_collected_yet', context)!,
                    note: getTranslated('no_cash_collected_yet_note', context),
                  )
                : PaginatedListViewWidget(
                    scrollController: scrollController,
                    totalSize: taken.totalSize,
                    offset: int.tryParse('${taken.offset}'),
                    onPaginate: (int? page) => _read(page!),
                    itemView: _slips(context, taken.collectedCash!),
                  ),
      ),
    );
  }

  Widget _slips(BuildContext context, List<CollectedCash> rows) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int at, CollectedCash row) in rows.indexed)
            DeliveryManCollectedCashCardWidget(collectedCash: row)
                .animateListEntrance(at),
        ],
      );
}
