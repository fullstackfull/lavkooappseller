import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/features/bank_info/widgets/bank_info_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/balance_statement_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_card_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_details_screen.dart';

class DeliveryManOverViewScreen extends StatelessWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManOverViewScreen({super.key, this.deliveryMan});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
        vertical: Dimensions.paddingSizeSmall,
      ),
      child: Consumer<DeliveryManController>(
          builder: (context, deliveryManProvider, _) {
        final List<RiderBalance> balances =
            deliveryManProvider.deliveryManDetails?.balances ??
                <RiderBalance>[];
        String? written(double Function(RiderBalance balance) figure) =>
            balances.isEmpty
                ? null
                : RiderMoney.ofEach(context, balances, figure);

        return Column(
          children: [
            DeliveryManCardWidget(deliveryMan: deliveryMan, isDetails: true),
            DeliveryManWithdrawBalanceWidget(
                deliveryManProvider: deliveryManProvider),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Container(
              decoration:
                  BoxDecoration(color: Theme.of(context).cardColor, boxShadow: [
                BoxShadow(
                    color:
                        Theme.of(context).primaryColor.withValues(alpha: .125),
                    blurRadius: 1,
                    spreadRadius: 1,
                    offset: const Offset(0, 1))
              ]),
              child: Column(
                children: [
                  BalanceStatementWidget(
                      icon: Images.currentBalance,
                      text: getTranslated('current_balance', context),
                      color: LavkooPalette.of(context).success,
                      amount: deliveryManProvider
                                  .deliveryManDetails?.deliveryMan?.wallet !=
                              null
                          ? double.parse(deliveryManProvider.deliveryManDetails!
                              .deliveryMan!.wallet!.currentBalance!)
                          : 0,
                      written: written((balance) => balance.currentBalance)),
                  const Divider(
                    thickness: .1,
                  ),
                  BalanceStatementWidget(
                      icon: Images.withdrawableBalance,
                      text: getTranslated('withdrawable_balance', context),
                      color: LavkooPalette.of(context).warning,
                      amount: deliveryManProvider
                                  .deliveryManDetails?.withdrawbaleBalance !=
                              null
                          ? deliveryManProvider
                              .deliveryManDetails!.withdrawbaleBalance
                          : 0,
                      written:
                          written((balance) => balance.withdrawableBalance)),
                  const Divider(
                    thickness: .1,
                  ),
                  BalanceStatementWidget(
                      icon: Images.pendingWithdraw,
                      text: getTranslated('pending_withdraw', context),
                      color: LavkooPalette.of(context).success,
                      amount: deliveryManProvider
                                  .deliveryManDetails?.deliveryMan?.wallet !=
                              null
                          ? double.parse(deliveryManProvider.deliveryManDetails!
                              .deliveryMan!.wallet!.pendingWithdraw!)
                          : 0,
                      written: written((balance) => balance.pendingWithdraw)),
                  const Divider(
                    thickness: .1,
                  ),
                  BalanceStatementWidget(
                      icon: Images.totalWithdrawn,
                      text: getTranslated('total_withdrawn', context),
                      color: Theme.of(context).primaryColor,
                      amount: deliveryManProvider
                                  .deliveryManDetails?.deliveryMan?.wallet !=
                              null
                          ? double.parse(deliveryManProvider.deliveryManDetails!
                              .deliveryMan!.wallet!.totalWithdraw!)
                          : 0,
                      written: written((balance) => balance.totalWithdraw)),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Padding(
              padding: const EdgeInsets.only(
                  right: Dimensions.paddingSizeSmall,
                  left: Dimensions.paddingSizeSmall,
                  bottom: Dimensions.paddingSizeMedium),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeSmall),
                      child: Text.rich(TextSpan(children: [
                        TextSpan(
                            text:
                                '${getTranslated('details_information', context)}',
                            style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                                color: Theme.of(context).primaryColor)),
                      ])))
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius:
                      BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                  boxShadow: [
                    BoxShadow(
                        color: Theme.of(context)
                            .primaryColor
                            .withValues(alpha: .125),
                        blurRadius: 1,
                        spreadRadius: 1,
                        offset: const Offset(0, 1))
                  ]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: Dimensions.paddingSizeSmall,
                  ),
                  InfoItem(
                      icon: Images.callIcon,
                      title:
                          '${deliveryManProvider.deliveryManDetails?.deliveryMan?.countryCode ?? ''} ${deliveryManProvider.deliveryManDetails?.deliveryMan?.phone ?? ''}'),
                  InfoItem(
                      icon: Images.emailIcon,
                      title: deliveryManProvider
                              .deliveryManDetails?.deliveryMan?.email ??
                          ''),
                  InfoItem(
                      icon: Images.address,
                      title: deliveryManProvider
                              .deliveryManDetails?.deliveryMan?.address ??
                          ''),
                  const SizedBox(
                    height: Dimensions.paddingSizeSmall,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeSmall,
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeSmall,
                  Dimensions.paddingSizeMedium),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeSmall),
                    child: Text(
                      getTranslated('bank_information', context)!,
                      style: robotoMedium.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontSize: Dimensions.fontSizeLarge),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: Theme.of(context).cardColor,
              child: BankInfoWidget(
                name: deliveryManProvider
                        .deliveryManDetails?.deliveryMan?.holderName ??
                    getTranslated('no_data_found', context),
                bank: deliveryManProvider
                        .deliveryManDetails?.deliveryMan?.bankName ??
                    getTranslated('no_data_found', context),
                branch: deliveryManProvider
                        .deliveryManDetails?.deliveryMan?.branch ??
                    getTranslated('no_data_found', context),
                accountNo: deliveryManProvider
                        .deliveryManDetails?.deliveryMan?.accountNo ??
                    getTranslated('no_data_found', context),
              ),
            ),
          ],
        );
      }),
    );
  }
}
