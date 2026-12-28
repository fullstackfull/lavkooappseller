import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/bank_info/screens/bank_editing_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/bank_info/controllers/bank_info_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/bank_info/widgets/bank_info_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';

class BankInfoScreen extends StatelessWidget {
  const BankInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Provider.of<BankInfoController>(context, listen: false).setWarningValue(true,isUpdate: false);
    return Scaffold(
      appBar: CustomAppBarWidget(title:getTranslated('bank_info', context), isBackButtonExist: true,),
        body: Consumer<BankInfoController>(
          builder: (context, bankProvider, child) {
            String name = bankProvider.bankInfoOrEmpty.holderName?? '';
            String bank = bankProvider.bankInfoOrEmpty.bankName?? '';
            String branch = bankProvider.bankInfoOrEmpty.branch?? '';
            String accountNo = bankProvider.bankInfoOrEmpty.accountNo?? '';
            return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
              if (bankProvider.showWarning)
                LavkooNoticeWidget(
                  icon: Icons.lightbulb_outline_rounded,
                  action: LavkooIconButtonWidget(
                    icon: Icons.close_rounded,
                    label: getTranslated('close', context)!,
                    onTap: () => bankProvider.setWarningValue(false, isUpdate: true),
                  ),
                  child: Text(getTranslated('you_should_fill_up', context)!),
                ).animateSectionEntrance(index: 0),
              BankInfoWidget(name: name, bank: bank, branch: branch, accountNo: accountNo)
                  .animateSectionEntrance(index: 1),
            ]);
          },
        ),
        bottomNavigationBar: Consumer<BankInfoController>(
          builder: (context, bankProvider, _) => LavkooBottomBarWidget(children: [
            CustomButtonWidget(
              btnTxt: getTranslated('edit_info', context),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute<void>(builder: (_) => BankEditingScreen(sellerModel: bankProvider.bankInfo))),
            ),
          ]),
        ));
  }
}
