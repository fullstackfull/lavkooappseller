import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_order_history_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_order_history_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The round of a delivery man, day by day: every order he was given is a stop on his road.
class DeliveryManOrderListScreen extends StatefulWidget {
  const DeliveryManOrderListScreen({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  State<DeliveryManOrderListScreen> createState() =>
      _DeliveryManOrderListScreenState();
}

class _DeliveryManOrderListScreenState
    extends State<DeliveryManOrderListScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Future<void> _read(int page) => context
      .read<DeliveryManController>()
      .getDeliveryManOrderList(context, page, widget.deliveryMan!.id,
          reload: false);

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final DeliveryManOrderHistoryModel? round = riders.deliverymanOrderList;

    return RefreshIndicator(
      onRefresh: () => _read(1),
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: round == null
            ? LavkooUnreadWidget(
                why: riders.whyNotRead('orders'),
                again: () => _read(1),
                waiting: const LavkooBonesWidget(
                    height: 84, count: 5, padding: EdgeInsets.only(top: 12)),
              )
            : (round.orders?.isEmpty ?? true)
                ? LavkooEmptyWidget(
                    scene: LavkooScene.receipt,
                    title: getTranslated('no_order_found', context)!,
                    note: getTranslated('no_rider_order_note', context),
                  )
                : PaginatedListViewWidget(
                    scrollController: scrollController,
                    totalSize: round.totalSize,
                    offset: int.tryParse('${round.offset}'),
                    onPaginate: (int? page) => _read(page!),
                    itemView: _days(context, _newestFirst(round.orders!)),
                  ),
      ),
    );
  }

  /// The server lists his orders by the last one he was given, and a day that came back further down would stand
  /// there twice.
  List<Order> _newestFirst(List<Order> orders) {
    DateTime dayOf(Order order) => _dayOf(order) ?? DateTime(0);
    final List<Order> sorted = <Order>[...orders];
    mergeSort(sorted,
        compare: (Order one, Order other) =>
            dayOf(other).compareTo(dayOf(one)));

    return sorted;
  }

  Widget _days(BuildContext context, List<Order> orders) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int at, Order order) in orders.indexed) ...<Widget>[
            if (_dayOf(order) case final DateTime day
                when at == 0 || _dayOf(orders[at - 1]) != day)
              Padding(
                padding: EdgeInsets.only(top: at == 0 ? 8 : 16, bottom: 14),
                child: Text(DayNames.near(context, day),
                    style: LavkooType.title.copyWith(
                        fontSize: 18, color: LavkooPalette.of(context).text)),
              ),
            DeliveryManOrderHistoryWidget(
              orderModel: order,
              isLast: at == orders.length - 1 ||
                  _dayOf(orders[at + 1]) != _dayOf(order),
            ).animateListEntrance(at),
          ],
        ],
      );

  DateTime? _dayOf(Order order) => DayNames.dateOnly(order.createdAt);
}
