import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_second_factor_formatters.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Asks for the second factor again and answers whether it was proved.
///
/// True when the server accepted the code, null when the admin closed the dialog
/// without one. The caller then asks for what the server refused all over again:
/// nothing about the request is held here.
///
/// The barrier does not close it. A tap beside a dialog with a half-typed code
/// in it would throw the code away, and there is a button that says Cancel.
Future<bool?> showPlatformStepUpDialog(
  BuildContext context,
  PlatformAdminController controller,
) =>
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) =>
          PlatformAdminStepUpDialog(controller: controller),
    );

/// Carries out [act], and where the server wants the second factor proved again asks for it and carries [act] out once more.
///
/// Answers the refusal that is left, or null when the act was done. A dialog closed without a code leaves the server's refusal.
Future<PlatformAdminFailure?> withAFreshProof(
  BuildContext context,
  PlatformAdminController controller,
  Future<PlatformAdminFailure?> Function() act,
) async {
  // The row the act was asked from is drawn anew when a refusal appears above it, so what follows stands on the navigator.
  final BuildContext standing = Navigator.of(context).context;
  final PlatformAdminFailure? failure = await act();
  if (failure?.kind != PlatformAdminFailureKind.stepUpRequired ||
      !standing.mounted) {
    return failure;
  }

  final bool isProved =
      await showPlatformStepUpDialog(standing, controller) ?? false;

  return isProved ? await act() : failure;
}

/// Proving the second factor again, on the session already in hand.
///
/// This is not the second step of the sign-in: there is a session, a token and a
/// grant, and what the server wants is a proof made minutes rather than hours
/// ago, for the one request that asks for one. So there is no challenge here to
/// hold or to run out, no count of the tries a challenge allows, and **a code
/// that is refused does not end the session** -- the admin stays signed in and
/// may type the next code the authenticator shows.
///
/// What is typed obeys the rules of the second step verbatim, because it is the
/// same secret: the same formatters, the same shape checked before anything is
/// sent, the keyboard asked not to correct, suggest or remember it, no part in
/// autofill, and the field emptied when the dialog is left.
/// `platform_admin_source_rules_test` holds this file to each of those.
class PlatformAdminStepUpDialog extends StatefulWidget {
  final PlatformAdminController controller;

  const PlatformAdminStepUpDialog({super.key, required this.controller});

  @override
  State<PlatformAdminStepUpDialog> createState() =>
      _PlatformAdminStepUpDialogState();
}

class _PlatformAdminStepUpDialogState extends State<PlatformAdminStepUpDialog> {
  final TextEditingController _code = TextEditingController();
  final FocusNode _codeFocus = FocusNode();

  /// Both ways are offered, and the authenticator first. A step-up has no
  /// challenge, so the server names no list of methods for it: it takes either.
  PlatformAdminMfaMethod _method = PlatformAdminMfaMethod.totp;

  @override
  void dispose() {
    _code.clear();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  bool get _usingRecoveryCode => _method == PlatformAdminMfaMethod.recoveryCode;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge)),
      insetPadding: const EdgeInsets.all(Dimensions.topSpace),
      child: SizedBox(
        width: 500,
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (BuildContext context, _) {
              final PlatformAdminFailure? failure =
                  widget.controller.stepUpFailure;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getTranslated('platform_admin_step_up_required', context)!,
                    style: titilliumBold.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Text(
                    getTranslated(
                        'platform_admin_step_up_required_hint', context)!,
                    style: robotoRegular.copyWith(
                        fontSize: 13.5,
                        color: Theme.of(context).hintColor),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  if (failure != null) ...[
                    PlatformAdminFailureBanner(
                      failure: failure,
                      message:
                          PlatformAdminTexts.stepUpFailure(context, failure),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                  ],
                  _codeField(context),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Center(
                    child: TextButton(
                      onPressed:
                          widget.controller.isSteppingUp ? null : _switchMethod,
                      child: Text(
                        _usingRecoveryCode
                            ? getTranslated(
                                'platform_admin_mfa_use_code', context)!
                            : getTranslated(
                                'platform_admin_mfa_use_recovery', context)!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  _buttons(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _codeField(BuildContext context) {
    return CustomTextFieldWidget(
      key: ValueKey<PlatformAdminMfaMethod>(_method),
      border: true,
      prefixIcon:
          _usingRecoveryCode ? Icons.vpn_key_outlined : Icons.pin_outlined,
      hintText: _usingRecoveryCode
          ? getTranslated('platform_admin_mfa_recovery_hint', context)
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
      onFieldSubmit: (_) => _submit(),
    );
  }

  Widget _buttons(BuildContext context) {
    return Row(children: [
      Expanded(
        child: TextButton(
          onPressed: widget.controller.isSteppingUp
              ? null
              : () => Navigator.pop(context),
          child: Text(getTranslated('cancel', context)!),
        ),
      ),
      const SizedBox(width: Dimensions.paddingSizeSmall),
      Expanded(
        child: ElevatedButton(
          onPressed: widget.controller.isSteppingUp ? null : _submit,
          child: widget.controller.isSteppingUp
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(
                  getTranslated('platform_admin_mfa_verify_button', context)!),
        ),
      ),
    ]);
  }

  void _switchMethod() {
    setState(() {
      _method = _usingRecoveryCode
          ? PlatformAdminMfaMethod.totp
          : PlatformAdminMfaMethod.recoveryCode;
      _code.clear();
    });
  }

  Future<void> _submit() async {
    final String? value = _usingRecoveryCode
        ? PlatformSecondFactorInput.recoveryCode(_code.text)
        : PlatformSecondFactorInput.code(_code.text);

    // Nothing that cannot be right is sent: a malformed attempt counts towards
    // the same lockout a wrong code counts towards.
    if (value == null) {
      showCustomSnackBarWidget(
        _usingRecoveryCode
            ? getTranslated('platform_admin_mfa_enter_recovery', context)
            : getTranslated('platform_admin_mfa_enter_code', context),
        context,
        sanckBarType: SnackBarType.warning,
      );
      return;
    }

    final PlatformAdminFailure? failure =
        await widget.controller.stepUp(method: _method, code: value);
    if (!mounted) return;

    if (failure == null) {
      Navigator.pop(context, true);
      return;
    }

    // A code that was refused is not tried again; one that never got an answer
    // is kept, to be sent again.
    if (failure.kind == PlatformAdminFailureKind.unauthenticated) _code.clear();
  }
}
