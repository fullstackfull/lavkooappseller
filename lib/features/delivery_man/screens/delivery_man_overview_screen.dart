import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/bank_info/widgets/bank_info_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_card_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class DeliveryManOverViewScreen extends StatelessWidget {
  final DeliveryMan? deliveryMan;
  const DeliveryManOverViewScreen({super.key, this.deliveryMan});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final details = deliveryManController.deliveryManDetails;
      final rider = details?.deliveryMan;
      final wallet = rider?.wallet;
      final List<RiderBalance> balances = details?.balances ?? <RiderBalance>[];
      String written(double Function(RiderBalance balance) figure, double? amount) => balances.isEmpty
          ? PriceConverter.convertPrice(context, amount ?? 0)
          : RiderMoney.ofEach(context, balances, figure);
      double held(String? amount) => amount == null ? 0 : double.parse(amount);

      return ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 24), children: [
        DeliveryManCardWidget(deliveryMan: deliveryMan, isDetails: true).animateSectionEntrance(index: 0),
        DeliveryManWithdrawBalanceWidget(deliveryManProvider: deliveryManController).animateSectionEntrance(index: 1),
        const SizedBox(height: 12),
        LavkooFiguresWidget(margin: const EdgeInsets.only(bottom: 20), figures: [
          LavkooFigure(
            name: getTranslated('current_balance', context)!,
            value: written((balance) => balance.currentBalance, held(wallet?.currentBalance)),
            icon: Icons.account_balance_wallet_outlined,
          ),
          LavkooFigure(
            name: getTranslated('withdrawable_balance', context)!,
            value: written((balance) => balance.withdrawableBalance, details?.withdrawbaleBalance),
            icon: Icons.north_east_rounded,
          ),
          LavkooFigure(
            name: getTranslated('pending_withdraw', context)!,
            value: written((balance) => balance.pendingWithdraw, held(wallet?.pendingWithdraw)),
            icon: Icons.hourglass_top_rounded,
          ),
          LavkooFigure(
            name: getTranslated('total_withdrawn', context)!,
            value: written((balance) => balance.totalWithdraw, held(wallet?.totalWithdraw)),
            icon: Icons.done_all_rounded,
          ),
        ]).animateSectionEntrance(index: 2),
        LavkooRowsWidget(title: getTranslated('details_information', context), children: [
          LavkooSwitchRowWidget(
            title: getTranslated('delivery_man_may_work', context)!,
            note: getTranslated('delivery_man_may_work_note', context),
            icon: Icons.verified_user_outlined,
            value: rider?.isActive == 1,
            onChanged: rider == null
                ? null
                : (bool value) =>
                    deliveryManController.deliveryManStatusOnOff(context, deliveryMan!.id, value ? 1 : 0),
          ),
          _Known(
            icon: Icons.call_outlined,
            name: getTranslated('phone', context)!,
            value: '${rider?.countryCode ?? ''} ${rider?.phone ?? ''}'.trim(),
            isLatin: true,
          ),
          _Known(
            icon: Icons.mail_outline_rounded,
            name: getTranslated('email_address', context)!,
            value: rider?.email ?? '',
            isLatin: true,
          ),
          _Known(
            icon: Icons.location_on_outlined,
            name: getTranslated('address', context)!,
            value: rider?.address ?? '',
          ),
        ]).animateSectionEntrance(index: 3),
        LavkooSectionTitleWidget(
          title: getTranslated('bank_information', context)!,
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
        ),
        BankInfoWidget(
          name: rider?.holderName,
          bank: rider?.bankName,
          branch: rider?.branch,
          accountNo: rider?.accountNo,
        ).animateSectionEntrance(index: 4),
      ]);
    });
  }
}

class _Known extends StatelessWidget {
  const _Known({required this.icon, required this.name, required this.value, this.isLatin = false});

  final IconData icon;
  final String name;
  final String value;
  final bool isLatin;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(children: [
        Icon(icon, size: 22, color: palette.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
            const SizedBox(height: 2),
            SelectableText(
              value.isEmpty ? getTranslated('not_given_yet', context)! : value,
              textDirection: isLatin && value.isNotEmpty ? TextDirection.ltr : null,
              style: robotoMedium.copyWith(
                  fontSize: 15, color: value.isEmpty ? palette.mutedText : palette.text),
            ),
          ]),
        ),
      ]),
    );
  }
}
