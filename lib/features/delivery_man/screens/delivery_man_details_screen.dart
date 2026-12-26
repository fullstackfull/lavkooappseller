import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/collect_cash_from_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_order_history_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_earning_list_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_review_list_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManDetailsScreen extends StatefulWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManDetailsScreen({super.key, this.deliveryMan});

  @override
  State<DeliveryManDetailsScreen> createState() => _DeliveryManDetailsScreenState();
}

class _DeliveryManDetailsScreenState extends State<DeliveryManDetailsScreen> with TickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 5, vsync: this);

  @override
  void initState() {
    super.initState();
    final DeliveryManController deliveryManController = Provider.of<DeliveryManController>(context, listen: false);
    final int? id = widget.deliveryMan!.id;
    deliveryManController.getDeliveryManDetails(id);
    deliveryManController.getDeliveryManOrderList(context, 1, id, reload: false);
    deliveryManController.getDeliveryManEarningList(context, 1, id);
    deliveryManController.getDeliveryManReviewList(context, 1, id);
    deliveryManController.getDeliveryCollectedCashList(context, id, 1);

    _tabs.addListener(() =>
        Provider.of<AuthController>(context, listen: false).setIndexForTabBar(_tabs.index, isNotify: true));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryMan? rider = widget.deliveryMan;

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('delivery_man_details', context)),
      body: Column(children: [
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: _tabs,
          builder: (BuildContext context, _) => LavkooChoicesWidget<int>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            choices: <int, String>{
              0: getTranslated('overview', context) ?? '',
              1: getTranslated('order_history', context) ?? '',
              2: getTranslated('earnings', context) ?? '',
              3: getTranslated('reviews', context) ?? '',
              4: getTranslated('collected_cash', context) ?? '',
            },
            chosen: _tabs.index,
            onChosen: _tabs.animateTo,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: TabBarView(controller: _tabs, children: [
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
