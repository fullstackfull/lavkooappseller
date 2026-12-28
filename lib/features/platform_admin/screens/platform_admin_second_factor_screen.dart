import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_code_field.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_second_factor_formatters.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The second step of the platform admin's sign-in: the code of an authenticator app, or one of the recovery codes.
///
/// The password was accepted and there is no session yet. What the server gave for this step is held by the
/// controller, in memory, and is never given to this screen; nothing typed here is kept, sent anywhere
/// but to the server, or put in a route, and the field is emptied when the screen is left. The keyboard is
/// asked not to correct, suggest or remember what is typed, and the field takes no part in autofill.
class PlatformAdminSecondFactorScreen extends StatefulWidget {
  const PlatformAdminSecondFactorScreen({super.key});

  @override
  State<PlatformAdminSecondFactorScreen> createState() => _PlatformAdminSecondFactorScreenState();
}

class _PlatformAdminSecondFactorScreenState extends State<PlatformAdminSecondFactorScreen> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _codeFocus = FocusNode();
  late final PlatformAdminController _controller;
  late PlatformAdminMfaMethod _method;
  Timer? _timer;

  /// What is wrong with the shape of what was typed, before it was sent anywhere.
  String? _fault;

  @override
  void initState() {
    super.initState();
    _controller = Provider.of<PlatformAdminController>(context, listen: false);
    _method = _controller.secondFactorMethods.contains(PlatformAdminMfaMethod.totp)
        ? PlatformAdminMfaMethod.totp
        : PlatformAdminMfaMethod.recoveryCode;
    _controller.addListener(_planNextLook);
    _planNextLook();
  }

  @override
  void dispose() {
    _controller.removeListener(_planNextLook);
    _timer?.cancel();
    _code.clear();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  bool get _usingRecoveryCode => _method == PlatformAdminMfaMethod.recoveryCode;

  /// Looks at the clock when the controller next has something to say about it: the wait the API asked for ends, or the challenge does.
  void _planNextLook() {
    _timer?.cancel();
    final Duration? next = _controller.secondFactorNextCheck;
    if (next != null) _timer = Timer(next, _lookAtTheClock);
  }

  void _lookAtTheClock() {
    _controller.expireSecondFactorIfOver();
    if (!mounted) return;

    setState(() {});
    _planNextLook();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _controller.cancelSecondFactor();
      },
      child: Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final PlatformAdminFailure? failure = controller.secondFactorFailure;
          final bool waiting = controller.secondFactorWait != null;
          final bool canSwitch = controller.secondFactorMethods.length == PlatformAdminMfaMethod.values.length;

          return LavkooGateWidget(
            plate: getTranslated('platform_admin_title', context),
            standing: const LavkooSceneWidget(LavkooScene.lock,
                size: LavkooGateWidget.height),
            title: getTranslated('platform_admin_mfa_title', context)!,
            note: _usingRecoveryCode
                ? getTranslated('platform_admin_mfa_subtitle_recovery', context)
                : getTranslated('platform_admin_mfa_subtitle_totp', context),
            onBack: _controller.cancelSecondFactor,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PlatformCodeField(
                    controller: _code,
                    focusNode: _codeFocus,
                    isRecoveryCode: _usingRecoveryCode,
                    fault: _fault ??
                        (failure == null
                            ? null
                            : PlatformAdminTexts.secondFactorFailure(
                                context, failure,
                                triesLeft: controller.secondFactorTriesLeft)),
                    field: _codeField(context),
                  ),
                  const SizedBox(height: 26),
                  CustomButtonWidget(
                    backgroundColor: waiting
                        ? LavkooPalette.of(context).mutedText
                        : LavkooPalette.of(context).primary,
                    btnTxt: getTranslated(
                        'platform_admin_mfa_verify_button', context),
                    isLoading: controller.isVerifyingSecondFactor,
                    onTap: waiting ? null : _submit,
                  ),
                  const SizedBox(height: 14),
                  if (canSwitch)
                    TextButton(
                      onPressed: controller.isVerifyingSecondFactor
                          ? null
                          : _switchMethod,
                      child: Text(
                        _usingRecoveryCode
                            ? getTranslated(
                                'platform_admin_mfa_use_code', context)!
                            : getTranslated(
                                'platform_admin_mfa_use_recovery', context)!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  TextButton(
                    style: TextButton.styleFrom(
                        foregroundColor: LavkooPalette.of(context).secondText),
                    onPressed: controller.isVerifyingSecondFactor
                        ? null
                        : controller.cancelSecondFactor,
                    child: Text(
                      getTranslated(
                          'platform_admin_mfa_back_to_sign_in', context)!,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ]),
          );
        },
      ),
    );
  }

  Widget _codeField(BuildContext context) {
    return CustomTextFieldWidget(
      key: ValueKey<PlatformAdminMfaMethod>(_method),
      border: true,
      prefixIcon: _usingRecoveryCode ? Icons.vpn_key_outlined : null,
      hintText: _usingRecoveryCode
          ? 'abcde-fghij'
          : getTranslated('platform_admin_mfa_code_hint', context),
      focusNode: _codeFocus,
      controller: _code,
      textInputType:
          _usingRecoveryCode ? TextInputType.text : TextInputType.number,
      textInputAction: TextInputAction.done,
      inputFormatters: <TextInputFormatter>[
        _usingRecoveryCode
            ? platformRecoveryCodeInputFormatter
            : const PlatformCodeInputFormatter(),
      ],
      maxSize: _usingRecoveryCode
          ? platformRecoveryCodeMaxLength
          : PlatformSecondFactorInput.codeLength,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      onChanged: (_) => _forgetTheFault(),
      onFieldSubmit: (_) => _submit(),
    );
  }

  void _forgetTheFault() {
    if (_fault != null) setState(() => _fault = null);
  }

  void _switchMethod() {
    setState(() {
      _method = _usingRecoveryCode ? PlatformAdminMfaMethod.totp : PlatformAdminMfaMethod.recoveryCode;
      _fault = null;
      _code.clear();
    });
  }

  Future<void> _submit() async {
    final String? value = _usingRecoveryCode
        ? PlatformSecondFactorInput.recoveryCode(_code.text)
        : PlatformSecondFactorInput.code(_code.text);

    if (value == null) {
      LavkooHaptics.warning();
      setState(() => _fault = _usingRecoveryCode
          ? getTranslated('platform_admin_mfa_enter_recovery', context)
          : getTranslated('platform_admin_mfa_enter_code', context));
      return;
    }

    await _controller.verifySecondFactor(method: _method, code: value);

    // A code that was refused is not tried again. One that never got an answer is kept, to be sent again.
    if (mounted && _controller.secondFactorFailure?.kind == PlatformAdminFailureKind.unauthenticated) _code.clear();
  }
}
