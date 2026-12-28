import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// A new password after the code of the phone was right: the lock beside the field closes as its rules are met.
class ResetPasswordWidget extends StatefulWidget {
  final String mobileNumber;
  final String otp;
  final String? token;
  const ResetPasswordWidget(
      {super.key, required this.mobileNumber, required this.otp, this.token});

  @override
  ResetPasswordWidgetState createState() => ResetPasswordWidgetState();
}

class ResetPasswordWidgetState extends State<ResetPasswordWidget> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _newPasswordNode = FocusNode();
  final FocusNode _confirmPasswordNode = FocusNode();

  String? _passwordFault;
  String? _confirmFault;

  @override
  void initState() {
    super.initState();
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    auth.validPassCheck('', isUpdate: false);
    if (auth.showPassView) auth.showHidePass(isUpdate: false);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _newPasswordNode.dispose();
    _confirmPasswordNode.dispose();
    super.dispose();
  }

  Future<void> resetPassword() async {
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    final String password = _passwordController.text.trim();
    final String confirmPassword = _confirmPasswordController.text.trim();
    setState(() {
      _passwordFault = password.isEmpty
          ? getTranslated('password_is_required', context)
          : auth.isPasswordValid()
              ? null
              : getTranslated('enter_valid_password', context);
      _confirmFault = confirmPassword.isEmpty
          ? getTranslated('confirm_password_is_required', context)
          : password == confirmPassword
              ? null
              : getTranslated('password_did_not_match', context);
    });
    if (_passwordFault != null || _confirmFault != null) {
      return LavkooHaptics.warning();
    }

    final ResponseModel answer = await auth.resetPassword(widget.mobileNumber,
        widget.otp, password, confirmPassword, widget.token);
    if (!mounted) return;
    if (!answer.isSuccess) {
      setState(() => _passwordFault = answer.message);
      return;
    }
    showCustomSnackBarWidget(
        getTranslated('password_reset_successfully', context), context,
        sanckBarType: SnackBarType.success);
    await Navigator.pushAndRemoveUntil(
        Get.context!,
        MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
        (Route<dynamic> route) => false);
  }

  void _checkTheRules(String? typed) {
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    final String password = typed ?? '';
    if (password.isNotEmpty != auth.showPassView) auth.showHidePass();
    auth.validPassCheck(password);
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Provider.of<AuthController>(context);

    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) return;
        Navigator.of(Get.context!).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const AuthScreen()));
      },
      child: LavkooGateWidget(
        title: getTranslated('password_reset', context)!,
        noteUnder: widget.mobileNumber,
        standing: const LavkooSceneWidget(LavkooScene.lock,
            size: LavkooGateWidget.height),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooFieldWidget(
                name: getTranslated('new_password', context)!,
                fault: _passwordFault,
                margin: EdgeInsets.zero,
                child: CustomPasswordTextFieldWidget(
                  border: true,
                  focusNode: _newPasswordNode,
                  nextNode: _confirmPasswordNode,
                  controller: _passwordController,
                  onChanged: _checkTheRules,
                ),
              ),
              if (auth.showPassView) const PassView(),
              const SizedBox(height: 18),
              LavkooFieldWidget(
                name: getTranslated('confirm_password', context)!,
                fault: _confirmFault,
                child: CustomPasswordTextFieldWidget(
                  border: true,
                  textInputAction: TextInputAction.done,
                  focusNode: _confirmPasswordNode,
                  controller: _confirmPasswordController,
                ),
              ),
              const SizedBox(height: 10),
              LavkooBusyButtonWidget(
                isBusy: auth.isPhoneNumberVerificationButtonLoading,
                onPressed: resetPassword,
                text: getTranslated('reset_password', context)!,
              ),
            ]),
      ),
    );
  }
}
