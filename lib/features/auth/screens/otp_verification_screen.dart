import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/enums/from_page.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/clock_of_the_code_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/reset_password_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The code that was sent to the phone: six arched windows that light up one after the other, and a clock that says when a new code
/// may be asked for.
class VerificationScreen extends StatefulWidget {
  final String mobileNumber;
  final String? session;

  const VerificationScreen(this.mobileNumber, {super.key, this.session});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const int _digits = 6;

  Timer? _timer;
  int _seconds = 0;
  bool _isWrong = false;

  ConfigModel get _config =>
      Provider.of<SplashController>(context, listen: false).configModel!;
  int get _wait => _config.otpResendTime ?? 1;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds = _wait;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      setState(() => _seconds--);
      if (_seconds <= 0) timer.cancel();
    });
  }

  Future<void> _sendAgain() async {
    final ResponseModel? answer =
        await Provider.of<AuthController>(context, listen: false)
            .forgotPassword(widget.mobileNumber, true, _config,
                fromPage: FromPage.verification);
    if (!mounted || answer == null) return;
    if (!answer.isSuccess) {
      showCustomSnackBarWidget(answer.message, context);
      return;
    }
    setState(_startTimer);
    showCustomSnackBarWidget(
        getTranslated('resend_code_successful', context), context,
        isError: false, sanckBarType: SnackBarType.success);
  }

  Future<void> _verify() async {
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    if (_config.forgotPasswordVerification != 'phone') return;
    setState(() => _isWrong = false);

    final bool isRight = _config.vendorForgotPasswordSmsMethod == 'firebase'
        ? await auth.firebaseOtpVerification(
            phoneNumber: widget.mobileNumber,
            session: widget.session ?? '',
            otp: auth.verificationCode)
        : await _isTheCodeOfTheShop(auth);
    if (isRight || !mounted) return;
    LavkooHaptics.warning();
    setState(() => _isWrong = true);
  }

  Future<bool> _isTheCodeOfTheShop(AuthController auth) async {
    final ResponseModel answer = await auth.verifyOtp(widget.mobileNumber);
    if (!answer.isSuccess) return false;
    await Navigator.pushAndRemoveUntil(
        Get.context!,
        MaterialPageRoute<void>(
            builder: (_) => ResetPasswordWidget(
                mobileNumber: widget.mobileNumber, otp: auth.verificationCode)),
        (Route<dynamic> route) => false);

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Provider.of<AuthController>(context);

    return LavkooGateWidget(
      title: getTranslated('enter_the_code', context)!,
      note: getTranslated('please_enter_4_digit_code', context),
      noteUnder: widget.mobileNumber,
      standing: const LavkooSceneWidget(LavkooScene.chat,
          size: LavkooGateWidget.height),
      onBack: () => Navigator.pop(context),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // The digits of a code are read from the left in every language.
            Directionality(
                textDirection: TextDirection.ltr, child: _windows(auth)),
            LavkooGrowWidget(child: _wrong()),
            const SizedBox(height: 10),
            LavkooBusyButtonWidget(
              isBusy: auth.isPhoneNumberVerificationButtonLoading,
              onPressed: auth.isEnableVerificationCode &&
                      !auth.resendButtonLoading
                  ? _verify
                  : null,
              text: getTranslated('verify', context)!,
            ),
            const SizedBox(height: 26),
            _another(auth),
          ]),
    );
  }

  Widget _windows(AuthController auth) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) {
        final double width = (room.maxWidth / _digits - 7).clamp(30, 50);

        return PinCodeTextField(
          length: _digits,
          appContext: context,
          showCursor: true,
          cursorColor: palette.accent,
          keyboardType: TextInputType.number,
          animationType: AnimationType.fade,
          textStyle:
              LavkooType.figure(25, weight: 500, color: palette.text),
          pinTheme: PinTheme(
            shape: PinCodeFieldShape.box,
            fieldHeight: 64,
            fieldWidth: width,
            borderWidth: 1,
            selectedBorderWidth: 2,
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(width / 2),
                bottom: const Radius.circular(8)),
            selectedColor: palette.accent,
            selectedFillColor: palette.surface,
            inactiveColor: palette.strongBorder,
            inactiveFillColor: palette.surface,
            activeColor: _isWrong ? palette.error : palette.accent,
            activeFillColor: Color.alphaBlend(
                palette.accent.withValues(alpha: .24), palette.surface),
          ),
          animationDuration: const Duration(milliseconds: 160),
          backgroundColor: Colors.transparent,
          enableActiveFill: true,
          onChanged: (String typed) {
            if (_isWrong) setState(() => _isWrong = false);
            auth.updateVerificationCode(typed);
          },
          beforeTextPaste: (_) => true,
        );
      },
    );
  }

  Widget _wrong() => _isWrong
      ? Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(getTranslated('input_valid_otp', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.label
                  .copyWith(color: LavkooPalette.of(context).error)),
        )
      : const SizedBox(width: double.infinity);

  Widget _another(AuthController auth) {
    if (_seconds > 0) {
      return ClockOfTheCodeWidget(
          seconds: _seconds,
          whole: _wait,
          words: getTranslated('i_didnt_receive_the_code', context)!.trim());
    }

    return Center(
      child: auth.resendButtonLoading
          ? const LavkooBusyMarkWidget()
          : OutlinedButton.icon(
              onPressed: _sendAgain,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(getTranslated('resend_code', context)!)),
    );
  }
}
