import 'dart:async';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/enums/from_page.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/reset_password_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class VerificationScreen extends StatefulWidget {
  final String mobileNumber;
  final String? session;

  const VerificationScreen(this.mobileNumber,  {super.key, this.session});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  Timer? _timer;
  int? _seconds = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _seconds = Provider.of<SplashController>(context, listen: false).configModel?.otpResendTime ?? 1;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = _seconds! - 1;
      if(_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final ConfigModel configModel =  Provider.of<SplashController>(context, listen: false).configModel!;

    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<AuthController>(
      builder: (context, authProvider, child) => LavkooGateWidget(
        title: getTranslated('verification', context)!,
        note: getTranslated('please_enter_4_digit_code', context),
        noteUnder: widget.mobileNumber,
        onBack: () => Navigator.pop(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The digits of a code are read from the left in every language.
            Directionality(
              textDirection: TextDirection.ltr,
              child: PinCodeTextField(
                length: 6,
                appContext: context,
                obscureText: false,
                showCursor: true,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                textStyle: robotoBold.copyWith(fontSize: 20, color: palette.text),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  fieldHeight: 56,
                  fieldWidth: 46,
                  borderWidth: 1,
                  selectedBorderWidth: 2,
                  borderRadius: BorderRadius.circular(LavkooShape.input),
                  selectedColor: palette.primary,
                  selectedFillColor: palette.surface,
                  inactiveFillColor: palette.surface,
                  inactiveColor: palette.border,
                  activeColor: palette.primary,
                  activeFillColor: palette.surface,
                ),
                animationDuration: const Duration(milliseconds: 300),
                backgroundColor: Colors.transparent,
                enableActiveFill: true,
                onChanged: authProvider.updateVerificationCode,
                beforeTextPaste: (text) {
                  return true;
                },
              ),
            ),

            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(getTranslated('i_didnt_receive_the_code', context)!.trim(),
                  style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText),
                ),
                if (_seconds! > 0) Text('${(_seconds! ~/ 60).toString().padLeft(2, '0')}:${(_seconds! % 60).toString().padLeft(2, '0')}',
                  style: robotoBold.copyWith(fontSize: 14, color: palette.text),
                ) else if (authProvider.resendButtonLoading) const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ) else TextButton(
                  onPressed: () {
                    Provider.of<AuthController>(context, listen: false)
                        .forgotPassword(widget.mobileNumber, true, configModel, fromPage: FromPage.verification)
                        .then((value) {
                      if (value!.isSuccess) {
                        _startTimer();
                        showCustomSnackBarWidget(getTranslated('resend_code_successful', Get.context!), Get.context!, isError: false, sanckBarType: SnackBarType.success);
                      } else {
                        showCustomSnackBarWidget(value.message, Get.context!);
                      }
                    });
                  },
                  child: Text(getTranslated('resend_code', context)!),
                ),
              ],
            ),
            const SizedBox(height: 24),

            if (authProvider.isEnableVerificationCode)
              if (authProvider.isPhoneNumberVerificationButtonLoading) const Center(child: CircularProgressIndicator())
              else if (!authProvider.resendButtonLoading) CustomButtonWidget(
                btnTxt: getTranslated('verify', context),
                onTap: () {
                  bool phoneVerification = Provider.of<SplashController>(context,listen: false).
                  configModel!.forgotPasswordVerification =='phone';

                  bool firebaseVerification = Provider.of<SplashController>(context,listen: false).
                  configModel!.vendorForgotPasswordSmsMethod == 'firebase';

                  if(phoneVerification) {
                    if(firebaseVerification) {
                      authProvider.firebaseOtpVerification(phoneNumber: widget.mobileNumber, session: widget.session ?? '', otp: authProvider.verificationCode);
                    } else {
                      Provider.of<AuthController>(context, listen: false).verifyOtp(widget.mobileNumber).then((value) {
                        if(value.isSuccess) {
                          Navigator.pushAndRemoveUntil(
                              Get.context!, MaterialPageRoute(
                              builder: (_) => ResetPasswordWidget(mobileNumber: widget.mobileNumber, otp: authProvider.verificationCode)), (route) => false);
                        } else {
                          showCustomSnackBarWidget(getTranslated('input_valid_otp', Get.context!), Get.context!,  sanckBarType: SnackBarType.error);
                        }
                      });
                    }
                  }

                },
              ),
          ],
        ),
      ),
    );
  }
}
