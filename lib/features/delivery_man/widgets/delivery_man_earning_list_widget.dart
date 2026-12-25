import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_earning_view_all_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_earning_list_view_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManEarningListWidget extends StatefulWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManEarningListWidget({super.key, this.deliveryMan});

  @override
  State<DeliveryManEarningListWidget> createState() => _DeliveryManEarningListWidgetState();
}

class _DeliveryManEarningListWidgetState extends State<DeliveryManEarningListWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final earning = deliveryManController.deliveryManEarning;
      final List<RiderBalance> balances = earning?.balances ?? <RiderBalance>[];
      String written(double Function(RiderBalance balance) figure, double amount) => balances.isEmpty
          ? PriceConverter.convertPrice(context, amount)
          : RiderMoney.ofEach(context, balances, figure);

      return SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooNightPanelWidget(
            margin: EdgeInsets.zero,
            child: LavkooMainFigureWidget(
              name: getTranslated('total_earning', context)!,
              value: written((balance) => balance.totalEarn, earning?.totalEarn ?? 0),
            ),
          ).animateSectionEntrance(index: 0),
          const SizedBox(height: 12),
          LavkooFiguresWidget(margin: const EdgeInsets.only(bottom: 20), figures: [
            LavkooFigure(
              name: getTranslated('withdrawable_balance', context)!,
              value: written((balance) => balance.withdrawableBalance, earning?.withdrawableBalance ?? 0),
              icon: Icons.north_east_rounded,
            ),
            LavkooFigure(
              name: getTranslated('already_withdrawn', context)!,
              value: written((balance) => balance.totalWithdraw,
                  double.parse(earning?.deliveryMan?.wallet?.totalWithdraw ?? '0')),
              icon: Icons.done_all_rounded,
            ),
          ]).animateSectionEntrance(index: 1),
          LavkooSectionTitleWidget(
            title: getTranslated('earning_statement', context)!,
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
            onViewAll: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => DeliveryManEarningViewAllScreen(deliveryMan: widget.deliveryMan))),
          ),
          DeliverymanEarningListViewWidget(
              deliveryMan: widget.deliveryMan, scrollController: _scrollController),
        ]),
      );
    });
  }
}
