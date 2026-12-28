import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/otp_verification_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/helper/number_checker_healper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Asks where to send the way back in: a link to the e-mail or a code to the phone, whichever the platform sends. Once a link is on
/// its way the same page says where to look for it.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final FocusNode _numberFocus = FocusNode();
  late String _countryCode;

  String? _fault;

  /// The address the link was sent to.
  String? _sentTo;

  ConfigModel get _config =>
      Provider.of<SplashController>(context, listen: false).configModel!;
  bool get _isByPhone => _config.forgotPasswordVerification == 'phone';

  @override
  void initState() {
    super.initState();
    _countryCode = CountryCodeHelper.ofTheShop(context);
    Provider.of<AuthController>(context, listen: false)
        .setCountryDialCode(_countryCode);
  }

  @override
  void dispose() {
    _controller.dispose();
    _numberController.dispose();
    _numberFocus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String typed =
        (_isByPhone ? _numberController : _controller).text.trim();
    if (typed.isEmpty) {
      return _sayFault(getTranslated(
          _isByPhone ? 'PHONE_MUST_BE_REQUIRED' : 'EMAIL_MUST_BE_REQUIRED',
          context)!);
    }
    setState(() => _fault = null);
    FocusScope.of(context).unfocus();

    final String to = _isByPhone ? '$_countryCode$typed' : typed;
    final ResponseModel? answer =
        await Provider.of<AuthController>(context, listen: false)
            .forgotPassword(
                to, _isByPhone && NumberCheckerHelper.isNumber(to), _config);
    if (!mounted || answer == null) return;

    if (!answer.isSuccess) {
      _sayFault(answer.message ??
          getTranslated(
              _isByPhone ? 'input_valid_phone_number' : 'enter_valid_email',
              context)!);
    } else if (_isByPhone) {
      await Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => VerificationScreen(to)));
    } else {
      setState(() => _sentTo = to);
    }
  }

  void _sayFault(String fault) {
    LavkooHaptics.warning();
    setState(() => _fault = fault);
  }

  @override
  Widget build(BuildContext context) =>
      _sentTo == null ? _ask() : _lookIntoYourMail();

  Widget _ask() {
    final bool isBusy = Provider.of<AuthController>(context).isLoading;

    return LavkooGateWidget(
      title: getTranslated('forget_password', context)!,
      note: getTranslated(
          _isByPhone
              ? 'enter_phone_number_for_password_reset'
              : 'enter_email_for_password_reset',
          context),
      standing: const LavkooSceneWidget(LavkooScene.lock,
          size: LavkooGateWidget.height),
      onBack: () => Navigator.maybePop(context),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooFieldWidget(
              name: getTranslated(_isByPhone ? 'phone' : 'email', context)!,
              fault: _fault,
              child: _isByPhone ? _number() : _address(),
            ),
            const SizedBox(height: 8),
            LavkooBusyButtonWidget(
              isBusy: isBusy,
              onPressed: _send,
              text: getTranslated(
                  _isByPhone ? 'send_otp' : 'send_email', context)!,
            ),
          ]),
    );
  }

  Widget _number() => CustomTextFieldWidget(
        border: true,
        controller: _numberController,
        focusNode: _numberFocus,
        isPhoneNumber: true,
        textInputAction: TextInputAction.done,
        textInputType: TextInputType.phone,
        showCodePicker: true,
        countryDialCode: _countryCode,
        onCountryChanged: (CountryCode country) {
          _countryCode = country.dialCode!;
          Provider.of<AuthController>(context, listen: false)
              .setCountryDialCode(_countryCode);
        },
      );

  Widget _address() => CustomTextFieldWidget(
        border: true,
        prefixIcon: Icons.mail_outline_rounded,
        controller: _controller,
        textInputAction: TextInputAction.done,
        textInputType: TextInputType.emailAddress,
      );

  Widget _lookIntoYourMail() {
    final bool isBusy = Provider.of<AuthController>(context).isLoading;

    return LavkooGateWidget(
      title: getTranslated('look_into_your_mail', context)!,
      note: getTranslated('recovery_link_sent', context),
      noteUnder: _sentTo,
      standing: const LavkooSceneWidget(LavkooScene.chat,
          size: LavkooGateWidget.height),
      onBack: () => setState(() => _sentTo = null),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: <Widget>[
            FilledButton(
                onPressed: () => Navigator.maybePop(context),
                child: Text(getTranslated('back_to_sign_in', context)!)),
            OutlinedButton(
              onPressed: isBusy ? null : _send,
              child: isBusy
                  ? const LavkooBusyMarkWidget()
                  : Text(getTranslated('send_it_again', context)!),
            ),
          ]),
    );
  }
}
