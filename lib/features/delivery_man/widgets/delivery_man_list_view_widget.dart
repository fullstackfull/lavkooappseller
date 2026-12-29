import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_card_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Every delivery man of the shop. Where the whole list is here, those who work now stand first.
class DeliveryManListViewWidget extends StatefulWidget {
  const DeliveryManListViewWidget({super.key, required this.searched});

  /// The name that is looked for, or nothing.
  final String searched;

  @override
  State<DeliveryManListViewWidget> createState() =>
      _DeliveryManListViewWidgetState();
}

class _DeliveryManListViewWidgetState extends State<DeliveryManListViewWidget> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final List<DeliveryMan>? listed = riders.listOfDeliveryMan;

    return SingleChildScrollView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: listed == null
          ? LavkooUnreadWidget(
              why: riders.whyNotRead('riders'),
              again: () => riders.deliveryManListURI(1, widget.searched,
                  isUpdate: true),
              waiting: const LavkooBonesWidget(
                  height: 88, count: 6, padding: EdgeInsets.zero),
            )
          : listed.isEmpty
              ? _nobody(context)
              : PaginatedListViewWidget(
                  scrollController: _scroll,
                  totalSize: riders.ridersInAll,
                  offset: riders.pageOfRiders,
                  onPaginate: (int? page) async =>
                      riders.deliveryManListURI(page!, widget.searched),
                  itemView: _list(context, listed,
                      areAllHere: listed.length >= riders.ridersInAll),
                ),
    );
  }

  Widget _nobody(BuildContext context) => widget.searched.isEmpty
      ? LavkooEmptyWidget(
          scene: LavkooScene.van,
          title: getTranslated('no_deliveryman_found', context)!,
          note: getTranslated('no_deliveryman_found_note', context),
        )
      : LavkooEmptyWidget(
          scene: LavkooScene.searchNone,
          title: getTranslated('no_deliveryman_found', context)!,
          note: lavkooApart(widget.searched),
        );

  Widget _list(BuildContext context, List<DeliveryMan> listed,
      {required bool areAllHere}) {
    final List<DeliveryMan> inOrder = areAllHere
        ? <DeliveryMan>[
            ...listed.where((DeliveryMan rider) => rider.isWorkingNow),
            ...listed.where((DeliveryMan rider) => !rider.isWorkingNow),
          ]
        : listed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final (int at, DeliveryMan rider) in inOrder.indexed) ...<Widget>[
          if (at > 0) const LavkooDottedLineWidget(height: 1),
          DeliveryManCardWidget(
                  key: ValueKey<int?>(rider.id), deliveryMan: rider)
              .animateListEntrance(at),
        ],
      ],
    );
  }
}
