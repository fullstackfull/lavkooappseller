import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/bank_info/widgets/bank_info_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_detail_model.dart'
    show DeliveryManDetailsModel;
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_balance_widget.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What is between the shop and a delivery man: the cash he carries, what he earned, whether he may work,
/// and how he is reached and paid.
class DeliveryManOverViewScreen extends StatelessWidget {
  const DeliveryManOverViewScreen({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final DeliveryManDetailsModel? details = riders.deliveryManDetails;
    Future<void> read() => riders.getDeliveryManDetails(deliveryMan!.id);

    return RefreshIndicator(
      onRefresh: read,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: details == null
            ? <Widget>[
                LavkooUnreadWidget(
                  why: riders.whyNotRead('rider'),
                  again: read,
                  waiting: const Column(children: <Widget>[
                    LavkooBonesWidget(
                        of: LavkooBones.stage,
                        height: 220,
                        count: 1,
                        padding: EdgeInsets.only(bottom: 14)),
                    LavkooBonesWidget(
                        height: 190, count: 2, padding: EdgeInsets.zero),
                  ]),
                ),
              ]
            : <Widget>[
                DeliveryManWithdrawBalanceWidget(deliveryManProvider: riders)
                    .animateSectionEntrance(index: 0),
                const SizedBox(height: 14),
                ..._money(context, details),
                const SizedBox(height: 14),
                _known(context, riders, details)
                    .animateSectionEntrance(index: 2),
                LavkooSectionTitleWidget(
                    title: getTranslated('bank_information', context)!,
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 12)),
                BankInfoWidget(
                  name: details.deliveryMan?.holderName,
                  bank: details.deliveryMan?.bankName,
                  branch: details.deliveryMan?.branch,
                  accountNo: details.deliveryMan?.accountNo,
                ).animateSectionEntrance(index: 3),
              ],
      ),
    );
  }

  List<Widget> _money(BuildContext context, DeliveryManDetailsModel details) {
    if (details.balances.isEmpty) {
      double held(String? amount) => double.tryParse('$amount') ?? 0;
      final wallet = details.deliveryMan?.wallet;
      return <Widget>[
        _balance(
            context,
            (double amount) => PriceConverter.convertPrice(context, amount),
            current: held(wallet?.currentBalance),
            withdrawable: details.withdrawbaleBalance ?? 0,
            waiting: held(wallet?.pendingWithdraw),
            withdrawn: held(wallet?.totalWithdraw)),
      ];
    }

    return <Widget>[
      for (final RiderBalance balance in details.balances)
        _balance(
            context,
            (double amount) => RiderMoney.ofBalance(context, balance, amount),
            current: balance.currentBalance,
            withdrawable: balance.withdrawableBalance,
            waiting: balance.pendingWithdraw,
            withdrawn: balance.totalWithdraw,
            isOneOfSeveral: true),
    ];
  }

  Widget _balance(BuildContext context, String Function(double amount) written,
          {required double current,
          required double withdrawable,
          required double waiting,
          required double withdrawn,
          bool isOneOfSeveral = false}) =>
      RiderBalanceWidget(
        name: getTranslated('current_balance', context)!,
        whole: written(current),
        margin: EdgeInsets.only(bottom: isOneOfSeveral ? 12 : 0),
        parts: <(String, double, String)>[
          (
            getTranslated('withdrawable_balance', context)!,
            withdrawable,
            written(withdrawable)
          ),
          (
            getTranslated('pending_withdraw', context)!,
            waiting,
            written(waiting)
          ),
          (
            getTranslated('total_withdrawn', context)!,
            withdrawn,
            written(withdrawn)
          ),
        ],
      ).animateSectionEntrance(index: 1);

  Widget _known(BuildContext context, DeliveryManController riders,
      DeliveryManDetailsModel details) {
    final rider = details.deliveryMan;
    final String phone = riderPhone(rider?.countryCode, rider?.phone);
    final String email = rider?.email ?? '';

    return LavkooRowsWidget(
      title: getTranslated('details_information', context),
      margin: EdgeInsets.zero,
      children: <Widget>[
        LavkooSwitchRowWidget(
          title: getTranslated('delivery_man_may_work', context)!,
          note: getTranslated('delivery_man_may_work_note', context),
          icon: Icons.verified_user_outlined,
          value: rider?.isActive == 1,
          onChanged: rider == null
              ? null
              : (bool isOn) => riders.deliveryManStatusOnOff(
                  context, deliveryMan!.id, isOn ? 1 : 0),
        ),
        _way(context, Icons.call_outlined, 'phone', phone, 'tel:$phone'),
        _way(context, Icons.mail_outline_rounded, 'email_address', email,
            'mailto:$email'),
        _way(context, Icons.location_on_outlined, 'address',
            rider?.address ?? '', null),
      ],
    );
  }

  /// One way to reach him, which a touch takes where there is one to take.
  Widget _way(BuildContext context, IconData icon, String name, String value,
          String? opens) =>
      LavkooRowWidget(
        icon: icon,
        title: value.isEmpty
            ? getTranslated('not_given_yet', context)!
            : lavkooApart(value),
        note: getTranslated(name, context),
        onTap: value.isEmpty || opens == null
            ? null
            : () => openOutside(context, opens),
      );
}
