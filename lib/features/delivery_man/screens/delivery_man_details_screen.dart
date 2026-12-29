import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/collect_cash_from_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_order_history_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_earning_list_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_review_list_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_face_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_state_widget.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The page of one delivery man: who he is with the call beside him, and under it his money, his round,
/// what he earned, how he was judged and the cash that was taken from him.
class DeliveryManDetailsScreen extends StatefulWidget {
  const DeliveryManDetailsScreen({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  State<DeliveryManDetailsScreen> createState() =>
      _DeliveryManDetailsScreenState();
}

class _DeliveryManDetailsScreenState extends State<DeliveryManDetailsScreen>
    with TickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 5, vsync: this);

  @override
  void initState() {
    super.initState();
    final DeliveryManController riders = context.read<DeliveryManController>();
    final int? id = widget.deliveryMan!.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      riders
        ..getDeliveryManDetails(id)
        ..getDeliveryManOrderList(context, 1, id)
        ..getDeliveryManEarningList(context, 1, id)
        ..getDeliveryManReviewList(context, 1, id)
        ..getDeliveryCollectedCashList(context, id, 1);
    });
    _tabs.addListener(() => context
        .read<AuthController>()
        .setIndexForTabBar(_tabs.index, isNotify: true));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryMan rider = widget.deliveryMan!;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('delivery_man_details', context)),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 12, 14),
          child: _Head(rider: rider),
        ),
        AnimatedBuilder(
          animation: _tabs,
          builder: (BuildContext context, _) => LavkooChoicesWidget<int>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            choices: <int, String>{
              0: getTranslated('overview', context)!,
              1: getTranslated('order_history', context)!,
              2: getTranslated('earnings', context)!,
              3: getTranslated('reviews', context)!,
              4: getTranslated('collected_cash', context)!,
            },
            chosen: _tabs.index,
            onChosen: _tabs.animateTo,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: TabBarView(controller: _tabs, children: <Widget>[
            DeliveryManOverViewScreen(deliveryMan: rider),
            DeliveryManOrderListScreen(deliveryMan: rider),
            DeliveryManEarningListWidget(deliveryMan: rider),
            DeliveryManReviewListWidget(deliveryMan: rider),
            CollectedCashFromDeliveryManScreen(deliveryMan: rider),
          ]),
        ),
      ]),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.rider});

  final DeliveryMan rider;

  @override
  Widget build(BuildContext context) => Row(children: <Widget>[
        RiderFaceWidget(
            name: rider.fullName,
            address: rider.imageFullUrl?.path,
            isWorking: rider.isWorkingNow,
            size: 78),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 7,
            children: <Widget>[
              LavkooNameText(rider.fullName,
                  maxLines: 2,
                  style: LavkooType.pageTitle
                      .copyWith(color: LavkooPalette.of(context).text)),
              RiderStateWidget(rider: rider),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(spacing: 8, children: <Widget>[
          if (rider.fullPhone.isNotEmpty)
            LavkooRoundButtonWidget(
              icon: Icons.call_rounded,
              look: LavkooRoundLook.lamp,
              label: '${getTranslated('call', context)} ${rider.fullName}',
              onTap: () => openOutside(context, 'tel:${rider.fullPhone}'),
            ),
          LavkooRoundButtonWidget(
            icon: Icons.edit_outlined,
            label: getTranslated('edit_profile', context)!,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) =>
                        AddNewDeliveryManScreen(deliveryMan: rider))),
          ),
        ]),
      ]);
}
