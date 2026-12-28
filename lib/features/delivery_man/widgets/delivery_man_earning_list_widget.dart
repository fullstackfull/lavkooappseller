import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_earning_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_earning_view_all_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_earning_list_view_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a delivery man earned with this shop: all of it on the stage, what he took and may take, and the
/// last lines of his statement.
class DeliveryManEarningListWidget extends StatelessWidget {
  const DeliveryManEarningListWidget({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final DeliveryManEarningModel? earned = riders.deliveryManEarning;

    return RefreshIndicator(
      onRefresh: () => riders.getDeliveryManEarningList(
          context, 1, deliveryMan!.id,
          reload: false),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          if (earned != null) ...<Widget>[
            _Earned(earned: earned).animateSectionEntrance(index: 0),
            const SizedBox(height: 18),
          ],
          DeliverymanEarningListViewWidget(
            deliveryMan: deliveryMan,
            onWhole: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => DeliveryManEarningViewAllScreen(
                        deliveryMan: deliveryMan))),
          ).animateSectionEntrance(index: 1),
        ],
      ),
    );
  }
}

class _Earned extends StatelessWidget {
  const _Earned({required this.earned});

  final DeliveryManEarningModel earned;

  /// One line for each currency: they are never added.
  List<String> _written(BuildContext context, double amount,
          double Function(RiderBalance balance) figure) =>
      earned.balances.isEmpty
          ? <String>[PriceConverter.convertPrice(context, amount)]
          : <String>[
              for (final RiderBalance balance in earned.balances)
                RiderMoney.ofBalance(context, balance, figure(balance))
            ];

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        litBy: earned.totalEarn,
        child: Builder(
          builder: (BuildContext context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooStageNameWidget(getTranslated('total_earning', context)!,
                  buttons: 0),
              const SizedBox(height: 8),
              for (final String amount in _written(
                  context,
                  earned.totalEarn ?? 0,
                  (RiderBalance balance) => balance.totalEarn))
                LavkooFigureText(amount,
                    size: earned.balances.length > 1 ? 32 : 44),
              const LavkooDottedLineWidget(height: 30),
              _line(
                  context,
                  'withdrawable_balance',
                  _written(context, earned.withdrawableBalance ?? 0,
                      (RiderBalance balance) => balance.withdrawableBalance)),
              const SizedBox(height: 10),
              _line(
                  context,
                  'already_withdrawn',
                  _written(
                      context,
                      double.tryParse(
                              '${earned.deliveryMan?.wallet?.totalWithdraw}') ??
                          0,
                      (RiderBalance balance) => balance.totalWithdraw)),
            ],
          ),
        ),
      );

  Widget _line(BuildContext context, String name, List<String> amounts) =>
      LavkooFairLineWidget(
        words: Text(getTranslated(name, context)!,
            style: LavkooType.note
                .copyWith(color: LavkooPalette.of(context).secondText)),
        figure: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (final String amount in amounts)
              LavkooFigureText(amount, size: 19),
          ],
        ),
      );
}
