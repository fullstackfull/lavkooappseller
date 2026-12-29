import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_earning_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/earning_card_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The statement of what a delivery man earned, on the paper of a receipt: its last lines, or all of it
/// day by day.
class DeliverymanEarningListViewWidget extends StatelessWidget {
  const DeliverymanEarningListViewWidget(
      {super.key, this.deliveryMan, this.scrollController, this.onWhole});

  final DeliveryMan? deliveryMan;

  /// The page that is scrolled where the whole statement is read.
  final ScrollController? scrollController;

  /// Opens the whole statement; only its last lines are shown then.
  final VoidCallback? onWhole;

  static const int _last = 5;

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final DeliveryManEarningModel? earned = riders.deliveryManEarning;
    if (earned == null) {
      return LavkooUnreadWidget(
        why: riders.whyNotRead('earnings'),
        again: () =>
            riders.getDeliveryManEarningList(context, 1, deliveryMan!.id),
        waiting: const LavkooBonesWidget(
            height: 64, count: 5, padding: EdgeInsets.zero),
      );
    }
    final List<Earning> orders = earned.orders ?? <Earning>[];
    if (orders.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.receipt,
        title: getTranslated('no_order_found', context)!,
        note: getTranslated('no_rider_order_note', context),
      );
    }
    if (onWhole != null) return _lastLines(context, orders);

    return PaginatedListViewWidget(
      scrollController: scrollController!,
      onPaginate: (int? page) => riders.getDeliveryManEarningList(
          context, page!, deliveryMan!.id,
          reload: false),
      totalSize: earned.totalSize,
      offset: int.tryParse('${earned.offset}'),
      itemView: _byDays(context, orders),
    );
  }

  Widget _lastLines(BuildContext context, List<Earning> orders) =>
      LavkooReceiptWidget(
        head: Text(getTranslated('earned_last', context)!,
            style: LavkooType.title
                .copyWith(fontSize: 18, color: LavkooPalette.of(context).text)),
        lines: <Widget>[
          for (final Earning order in orders.take(_last))
            EarningCardWidget(earning: order, isWithDay: true),
        ],
        foot: orders.length > _last
            ? TextButton(
                onPressed: onWhole,
                child: Text(getTranslated('whole_statement', context)!))
            : null,
      );

  Widget _byDays(BuildContext context, List<Earning> orders) =>
      LavkooReceiptWidget(lines: <Widget>[
        for (final (int at, Earning order) in orders.indexed) ...<Widget>[
          if (_dayOf(order) case final DateTime day
              when at == 0 || _dayOf(orders[at - 1]) != day) ...<Widget>[
            if (at > 0) const LavkooDottedLineWidget(),
            Text(DayNames.near(context, day),
                style: LavkooType.note
                    .copyWith(color: LavkooPalette.of(context).secondText)),
          ],
          EarningCardWidget(earning: order),
        ],
      ]);

  DateTime? _dayOf(Earning order) => DayNames.dateOnly(order.updatedAt);
}
