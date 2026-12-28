import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/bank_info/widgets/bank_info_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_approve_deny_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_card.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class WithdrawDetailsScreen extends StatefulWidget {
  final Withdraws? withdraw;
  final int? index;
  const WithdrawDetailsScreen({super.key, this.withdraw, this.index});

  @override
  State<WithdrawDetailsScreen> createState() => _WithdrawDetailsScreenState();
}

class _WithdrawDetailsScreenState extends State<WithdrawDetailsScreen> {
  final TextEditingController noteController = TextEditingController();

  @override
  void initState() {
    Provider.of<DeliveryManController>(context, listen: false)
        .getDeliveryManWithdrawDetails(context, widget.withdraw!.id);
    super.initState();
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  void _answer(DeliveryManController deliveryManController, {required bool isApprove}) {
    showLavkooSheet<void>(context, (BuildContext context) => ApproveAndDenyWidget(
        note: noteController,
        isApprove: isApprove,
        title: getTranslated(
            isApprove ? 'approve_this_withdraw_request' : 'deny_this_withdraw_request', context),
        onYesPressed: () => deliveryManController.deliveryManWithdrawApprovedDenied(
            context, widget.withdraw!.id, noteController.text.trim(), isApprove ? 1 : 2, widget.index),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      final rider = deliveryManController.details?.deliveryMen;

      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('withdraw_details', context)),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
          WithdrawCardWidget(withdraw: widget.withdraw, isDetails: true).animateSectionEntrance(index: 0),
          if (rider == null)
            const LavkooBonesWidget(height: 180, count: 2, padding: EdgeInsets.zero)
          else ...[
            LavkooRowsWidget(title: getTranslated('delivery_man_info', context), children: [
              LavkooRowWidget(
                icon: Icons.person_outline_rounded,
                title: '${rider.fName ?? ''} ${rider.lName ?? ''}'.trim(),
              ),
              LavkooRowWidget(icon: Icons.call_outlined, title: (rider.phone?.isNotEmpty ?? false) ? '\u2066${rider.phone}\u2069' : _given(context, null)),
              LavkooRowWidget(icon: Icons.mail_outline_rounded, title: _given(context, rider.email)),
            ]).animateSectionEntrance(index: 1),
            LavkooSectionTitleWidget(
              title: getTranslated('bank_info', context)!,
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
            ),
            BankInfoWidget(
              name: rider.holderName,
              bank: rider.bankName,
              branch: rider.branch,
              accountNo: rider.accountNo,
            ).animateSectionEntrance(index: 2),
          ],
        ]),
        bottomNavigationBar: rider == null || widget.withdraw?.approved != 0
            ? null
            : LavkooBottomBarWidget(children: [
                CustomButtonWidget(
                  btnTxt: getTranslated('deny', context),
                  backgroundColor: palette.error.withValues(alpha: .12),
                  fontColor: palette.error,
                  onTap: () => _answer(deliveryManController, isApprove: false),
                ),
                CustomButtonWidget(
                  btnTxt: getTranslated('approve', context),
                  onTap: () => _answer(deliveryManController, isApprove: true),
                ),
              ]),
      );
    });
  }

  String _given(BuildContext context, String? value) =>
      (value?.isNotEmpty ?? false) ? value! : getTranslated('not_given_yet', context)!;
}
