import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/delivery_man_collect_cash_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The cash a delivery man carries for the shop, and the way to take it from him.
class DeliveryManWithdrawBalanceWidget extends StatelessWidget {
  final DeliveryManController? deliveryManProvider;
  const DeliveryManWithdrawBalanceWidget({super.key, this.deliveryManProvider});

  @override
  Widget build(BuildContext context) {
    final details = deliveryManProvider?.deliveryManDetails;
    final List<RiderBalance> balances = details?.balances ?? <RiderBalance>[];
    final String? carried = details?.deliveryMan?.wallet?.cashInHand;
    final double cashInHand = carried == null ? 0 : double.parse(carried);
    final Color sheetColor = LavkooPalette.of(context).surface;

    return LavkooNightPanelWidget(
      margin: EdgeInsets.zero,
      child: Column(children: [
        LavkooMainFigureWidget(
          name: getTranslated('cash_in_hand', context)!,
          value: balances.isNotEmpty
              ? RiderMoney.ofEach(context, balances, (balance) => balance.cashInHand)
              : PriceConverter.convertPrice(context, cashInHand),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showModalBottomSheet(
              context: context,
              backgroundColor: sheetColor,
              isScrollControlled: true,
              builder: (_) => CollectedCashFromDeliveryManDialog(
                deliveryManId: details?.deliveryMan?.id,
                balances: balances,
                totalCashInHand: cashInHand,
              ),
            ),
            icon: const Icon(Icons.payments_outlined, size: 20),
            label: Text(getTranslated('collect_cash', context)!),
          ),
        ),
      ]),
    );
  }
}
