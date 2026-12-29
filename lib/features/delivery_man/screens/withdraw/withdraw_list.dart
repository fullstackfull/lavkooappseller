import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What delivery men ask to be paid, as the server lists it.
class WithdrawListView extends StatefulWidget {
  const WithdrawListView({super.key});

  @override
  State<WithdrawListView> createState() => _WithdrawListViewState();
}

class _WithdrawListViewState extends State<WithdrawListView> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();

    return SingleChildScrollView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: _inside(context, riders),
    );
  }

  Widget _inside(BuildContext context, DeliveryManController riders) {
    final List<Withdraws> asked = riders.withdrawList;
    if (asked.isNotEmpty) {
      return PaginatedListViewWidget(
        scrollController: _scroll,
        totalSize: riders.withdrawsInAll,
        offset: riders.pageOfWithdraws,
        onPaginate: (int? page) => riders.getDeliveryManWithdrawList(
            page!, riders.withdrawState,
            reload: false),
        itemView: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final (int at, Withdraws withdraw) in asked.indexed)
              WithdrawCardWidget(
                key: ValueKey<int?>(withdraw.id),
                withdraw: withdraw,
                index: at,
              ).animateListEntrance(at),
          ],
        ),
      );
    }
    if (riders.isLoading || riders.whyNotRead('withdraws') != null) {
      return LavkooUnreadWidget(
        why: riders.whyNotRead('withdraws'),
        again: () => riders.getDeliveryManWithdrawList(1, riders.withdrawState),
        waiting: const LavkooBonesWidget(
            height: 128, count: 5, padding: EdgeInsets.zero),
      );
    }

    return LavkooEmptyWidget(
      scene: LavkooScene.card,
      title: getTranslated('no_withdraw_request_yet', context)!,
      note: getTranslated('no_withdraw_request_yet_note', context),
    );
  }
}
