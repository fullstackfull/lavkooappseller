import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/title_row_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_earning_view_all_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_earning_list_view_widget.dart';

class DeliveryManEarningListWidget extends StatefulWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManEarningListWidget({super.key, this.deliveryMan});

  @override
  State<DeliveryManEarningListWidget> createState() =>
      _DeliveryManEarningListWidgetState();
}

class _DeliveryManEarningListWidgetState
    extends State<DeliveryManEarningListWidget> {
  final ScrollController _scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Consumer<DeliveryManController>(
          builder: (context, earningProvider, _) {
        String totalWithDrawn = earningProvider
                .deliveryManEarning?.deliveryMan?.wallet?.totalWithdraw ??
            '0';
        final List<RiderBalance> balances =
            earningProvider.deliveryManEarning?.balances ?? <RiderBalance>[];
        String? written(double Function(RiderBalance balance) figure) =>
            balances.isEmpty
                ? null
                : RiderMoney.ofEach(context, balances, figure);

        return Column(
          children: [
            EarningItemCard(
                amount: earningProvider.deliveryManEarning?.totalEarn ?? 0,
                written: written((balance) => balance.totalEarn),
                title: 'total_earning',
                icon: Images.totalEarning),
            EarningItemCard(
                amount:
                    earningProvider.deliveryManEarning?.withdrawableBalance ??
                        0,
                written: written((balance) => balance.withdrawableBalance),
                title: 'withdrawable_balance',
                icon: Images.withdrawableBalanceIcon),
            EarningItemCard(
                amount: double.parse(totalWithDrawn),
                written: written((balance) => balance.totalWithdraw),
                title: 'already_withdrawn',
                icon: Images.alreadyWithdrawnIcon),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeMedium,
                  vertical: Dimensions.paddingSizeExtraSmall),
              child: TitleRowWidget(
                title: getTranslated('earning_statement', context),
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DeliveryManEarningViewAllScreen(
                              deliveryMan: widget.deliveryMan)));
                },
              ),
            ),
            DeliverymanEarningListViewWidget(
              deliveryMan: widget.deliveryMan,
              scrollController: _scrollController,
            ),
          ],
        );
      }),
    );
  }
}

class EarningItemCard extends StatelessWidget {
  final double? amount;

  /// What is written in place of [amount]: a line for each currency held.
  final String? written;
  final String? title;
  final String? icon;
  const EarningItemCard(
      {super.key, this.amount, this.written, this.title, this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeMedium, 0,
          Dimensions.paddingSizeMedium, Dimensions.paddingSizeSmall),
      child: Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius:
                BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
            boxShadow: [
              BoxShadow(
                  color: Theme.of(context).primaryColor.withValues(alpha: .125),
                  blurRadius: 1,
                  spreadRadius: 1,
                  offset: const Offset(0, 1))
            ]),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  written ?? PriceConverter.convertPrice(context, amount),
                  style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeMaxLarge,
                      color: Theme.of(context).textTheme.bodyLarge?.color),
                ),
                const SizedBox(
                  height: Dimensions.paddingSizeMedium,
                ),
                Text(getTranslated(title, context)!,
                    style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: Theme.of(context).hintColor))
              ],
            ),
            SizedBox(
              width: Dimensions.iconSizeExtraLarge,
              child: Image.asset(icon!),
            ),
          ],
        ),
      ),
    );
  }
}
