import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/delivery_man_collect_cash_widget.dart';

class DeliveryManWithdrawBalanceWidget extends StatelessWidget {
  final DeliveryManController? deliveryManProvider;
  const DeliveryManWithdrawBalanceWidget({super.key, this.deliveryManProvider});
  @override
  Widget build(BuildContext context) {
    final List<RiderBalance> balances =
        deliveryManProvider?.deliveryManDetails?.balances ?? <RiderBalance>[];
    bool darkMode =
        Provider.of<ThemeController>(context, listen: false).darkTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          vertical: Dimensions.paddingSizeSmall,
          horizontal: Dimensions.paddingSizeExtraSmall),
      color: Theme.of(context).cardColor,
      alignment: Alignment.center,
      child: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.width / 2.5,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault),
            margin: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey[darkMode ? 900 : 200]!,
                    spreadRadius: 0.5,
                    blurRadius: 0.3)
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: MediaQuery.of(context).size.width - 70,
              height: MediaQuery.of(context).size.width / 2.5,
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor.withValues(alpha: .10),
                  borderRadius: BorderRadius.only(
                      bottomRight: Radius.circular(
                          MediaQuery.of(context).size.width / 2.5))),
            ),
          ),
          Consumer<ProfileController>(builder: (context, seller, child) {
            return Container(
              height: MediaQuery.of(context).size.width / 2.5,
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault),
              margin: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeSmall),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                              width: Dimensions.iconSizeLarge,
                              height: Dimensions.iconSizeLarge,
                              child: Image.asset(Images.cardWhite)),
                          const SizedBox(width: Dimensions.paddingSizeDefault),
                          if (balances.isNotEmpty)
                            Flexible(
                                child: SizedBox(
                                    height:
                                        Dimensions.fontSizeWithdrawableAmount *
                                            2.5,
                                    child: FittedBox(
                                        child: Text(RiderMoney.ofEach(context, balances, (balance) => balance.cashInHand),
                                            textAlign: TextAlign.center,
                                            style: robotoBold.copyWith(
                                                color: Theme.of(context).colorScheme.onPrimary,
                                                fontSize: Dimensions
                                                    .fontSizeWithdrawableAmount)))))
                          else
                            Text(
                                PriceConverter.convertPrice(
                                    context,
                                    deliveryManProvider!.deliveryManDetails
                                                ?.deliveryMan?.wallet !=
                                            null
                                        ? double.parse(deliveryManProvider!.deliveryManDetails!.deliveryMan!.wallet!.cashInHand!)
                                        : 0),
                                style: robotoBold.copyWith(color: Theme.of(context).colorScheme.onPrimary, fontSize: Dimensions.fontSizeWithdrawableAmount)),
                        ],
                      ),
                      const SizedBox(
                        height: Dimensions.paddingSizeSmall,
                      ),
                      Text(getTranslated('cash_in_hand', context)!,
                          style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: Theme.of(context).colorScheme.onPrimary)),
                    ],
                  ),
                  const SizedBox(
                    height: Dimensions.paddingSizeLarge,
                  ),
                  InkWell(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault),
                      decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(
                              Dimensions.paddingSizeExtraSmall)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () => showModalBottomSheet(
                                backgroundColor: Colors.transparent,
                                isScrollControlled: true,
                                context: context,
                                builder: (_) =>
                                    CollectedCashFromDeliveryManDialog(
                                      deliveryManId: deliveryManProvider!
                                          .deliveryManDetails?.deliveryMan?.id,
                                      balances: balances,
                                      totalCashInHand: deliveryManProvider!
                                                  .deliveryManDetails
                                                  ?.deliveryMan
                                                  ?.wallet !=
                                              null
                                          ? double.parse(deliveryManProvider!
                                              .deliveryManDetails!
                                              .deliveryMan!
                                              .wallet!
                                              .cashInHand!)
                                          : 0,
                                    )),
                            child: Text(getTranslated('collect_cash', context)!,
                                style: robotoMedium.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontSize: Dimensions.fontSizeLarge)),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
