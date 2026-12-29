import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_detail_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/delivery_man_collect_cash_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The cash a delivery man carries for the shop, and the way to take it from him.
class DeliveryManWithdrawBalanceWidget extends StatelessWidget {
  const DeliveryManWithdrawBalanceWidget({super.key, this.deliveryManProvider});

  final DeliveryManController? deliveryManProvider;

  @override
  Widget build(BuildContext context) {
    final DeliveryManDetailsModel? details =
        deliveryManProvider?.deliveryManDetails;
    final List<RiderBalance> balances = details?.balances ?? <RiderBalance>[];
    final double held =
        double.tryParse('${details?.deliveryMan?.wallet?.cashInHand}') ?? 0;

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      litBy: held,
      child: Builder(
        builder: (BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooStageNameWidget(getTranslated('cash_in_hand', context)!,
                buttons: 0),
            const SizedBox(height: 8),
            for (final String amount in balances.isEmpty
                ? <String>[PriceConverter.convertPrice(context, held)]
                : <String>[
                    for (final RiderBalance balance in balances)
                      RiderMoney.ofBalance(
                          context, balance, balance.cashInHand)
                  ])
              LavkooFigureText(amount, size: balances.length > 1 ? 32 : 44),
            const SizedBox(height: 6),
            Text(_lastTaken(context),
                style: LavkooType.note
                    .copyWith(color: LavkooPalette.of(context).secondText)),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => showLavkooSheet<void>(
                context,
                (_) => CollectedCashFromDeliveryManDialog(
                  deliveryManId: details?.deliveryMan?.id,
                  balances: balances,
                  totalCashInHand: held,
                ),
              ),
              icon: const Icon(Icons.payments_outlined, size: 20),
              label: Text(getTranslated('collect_cash', context)!),
            ),
          ],
        ),
      ),
    );
  }

  String _lastTaken(BuildContext context) {
    final DateTime? day = DayNames.dateOnly(deliveryManProvider
        ?.collectedCashModel?.collectedCash?.firstOrNull?.createdAt);

    return day == null
        ? getTranslated('nothing_collected_yet', context)!
        : getTranslated('taken_from_him_last', context)!
            .replaceFirst('{day}', DayNames.near(context, day));
  }
}
