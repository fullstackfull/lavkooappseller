import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';

import 'delete_account_warning_dialog.dart';

class SignOutConfirmationDialogWidget extends StatelessWidget {
  final bool isDelete;
  const SignOutConfirmationDialogWidget({super.key, this.isDelete = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: getTranslated(isDelete ? 'want_to_delete_account' : 'want_to_sign_out', context) ?? '',
      actions: [
        CustomButtonWidget(
          btnTxt: getTranslated('no', context),
          backgroundColor: palette.mutedText,
          onTap: () => Navigator.pop(context),
        ),
        CustomButtonWidget(
          btnTxt: getTranslated('yes', context),
          backgroundColor: palette.error,
          onTap: () {
            if(isDelete){
              Provider.of<ProfileController>(context, listen: false).deleteCustomerAccount(context).then((condition) {
                if(condition.response?.statusCode == null){
                  Navigator.of(Get.context!).pop();
                  showDialog(context: Get.context!, builder: (_) => const DeleteAccountWarningDialogWidget());
                }else if(condition.response?.statusCode == 200){
                  Navigator.pop(Get.context!);
                  Provider.of<AuthController>(Get.context!,listen: false).clearSharedData();
                  Navigator.of(Get.context!).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const AuthScreen()), (route) => false);
                }
              });
            }
            else{
              Provider.of<ProductController>(context,listen: false).removeCookies();
              Provider.of<AuthController>(context, listen: false).clearSharedData();
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const AuthScreen()), (route) => false);
            }
          },
        ),
      ],
      child: Text(getTranslated(isDelete ? 'if_once_you_delete_your' : 'need_to_sign_in_again', context) ?? '',
        style: robotoRegular.copyWith(fontSize: 14.5, height: 1.6, color: palette.mutedText),
      ),
    );
  }
}
