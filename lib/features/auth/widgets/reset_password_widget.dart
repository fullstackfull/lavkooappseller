import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';

class ResetPasswordWidget extends StatefulWidget {
  final String mobileNumber;
  final String otp;
  final String? token;
  const ResetPasswordWidget({super.key,required this.mobileNumber,required this.otp, this.token});

  @override
  ResetPasswordWidgetState createState() => ResetPasswordWidgetState();
}

class ResetPasswordWidgetState extends State<ResetPasswordWidget> {
  TextEditingController? _passwordController;
  TextEditingController? _confirmPasswordController;
  final FocusNode _newPasswordNode = FocusNode();
  final FocusNode _confirmPasswordNode = FocusNode();
  GlobalKey<FormState>? _formKeyReset;

  @override
  void initState() {
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    Provider.of<AuthController>(context, listen: false).validPassCheck('', isUpdate: false);
    if(Provider.of<AuthController>(context, listen: false).showPassView) {
      Provider.of<AuthController>(context, listen: false).showHidePass(isUpdate: false);
    }
    super.initState();
  }


  void resetPassword() async {
    String password = _passwordController!.text.trim();
    String confirmPassword = _confirmPasswordController!.text.trim();

    if (password.isEmpty) {
      showCustomSnackBarWidget(getTranslated('password_is_required', context), context, sanckBarType: SnackBarType.warning);
    } else if (confirmPassword.isEmpty) {
      showCustomSnackBarWidget(getTranslated('confirm_password_is_required', context), context, sanckBarType: SnackBarType.warning);
    } else if (!Provider.of<AuthController>(context, listen: false).isPasswordValid()) {
      showCustomSnackBarWidget(getTranslated('enter_valid_password', context), context, sanckBarType: SnackBarType.warning);
    } else if (password != confirmPassword) {
      showCustomSnackBarWidget(getTranslated('password_did_not_match', context), context, sanckBarType: SnackBarType.warning);
    } else {
      Provider.of<AuthController>(context, listen: false).resetPassword(widget.mobileNumber,widget.otp,
          password, confirmPassword, widget.token).then((value) {
        if(value.isSuccess) {
          showCustomSnackBarWidget(getTranslated('password_reset_successfully', Get.context!), Get.context!, sanckBarType: SnackBarType.success);
          Navigator.pushAndRemoveUntil(Get.context!, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false);
        }else {
          showCustomSnackBarWidget(value.message, Get.context!);
        }
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (bool didPop, Object? result){
        if(!didPop){
          Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const AuthScreen()));
        }
      },
      child: Form(
        key: _formKeyReset,
        child: Consumer<AuthController>(
          builder: (authContext, authProvider, _) => LavkooGateWidget(
            title: getTranslated('password_reset', context)!,
            noteUnder: widget.mobileNumber,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              CustomPasswordTextFieldWidget(
                border: true,
                hintTxt: getTranslated('new_password', context),
                focusNode: _newPasswordNode,
                nextNode: _confirmPasswordNode,
                controller: _passwordController,
                onChanged: (String? value) {
                  if(value != null && value.isNotEmpty){
                    if(!authProvider.showPassView){
                      authProvider.showHidePass();
                    }
                    authProvider.validPassCheck(value);
                  }else{
                    if(authProvider.showPassView){
                      authProvider.showHidePass();
                    }
                  }
                },
              ),
              if(authProvider.showPassView) const PassView(),
              const SizedBox(height: 14),

              CustomPasswordTextFieldWidget(
                border: true,
                hintTxt: getTranslated('confirm_password', context),
                textInputAction: TextInputAction.done,
                focusNode: _confirmPasswordNode,
                controller: _confirmPasswordController,
              ),
              const SizedBox(height: 24),

              authProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButtonWidget(onTap: resetPassword, btnTxt: getTranslated('reset_password', context)),
            ]),
          ),
        ),
      ),
    );
  }
}
