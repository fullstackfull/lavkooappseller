import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a device is called in the list of sessions until the admin names it.
abstract final class PlatformAdminDeviceName {
  static const String base = 'Lavkoo Seller';

  /// The most the API takes.
  static const int maxLength = 100;

  static String suggested({TargetPlatform? platform}) => '$base (${_label(platform ?? defaultTargetPlatform)})';

  static String _label(TargetPlatform platform) => switch (platform) {
        TargetPlatform.android => 'Android',
        TargetPlatform.iOS => 'iOS',
        TargetPlatform.macOS => 'macOS',
        _ => platform.name,
      };
}

/// The platform admin's own sign-in: the admin's e-mail and password, and a name
/// for this phone.
///
/// Nothing here is the seller's login: it asks the platform admin API, it keeps
/// no e-mail and offers no "remember me", and a password stays in the field
/// only until the request has been sent.
class PlatformAdminSignInScreen extends StatefulWidget {
  const PlatformAdminSignInScreen({super.key});

  @override
  State<PlatformAdminSignInScreen> createState() => _PlatformAdminSignInScreenState();
}

class _PlatformAdminSignInScreenState extends State<PlatformAdminSignInScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _deviceName = TextEditingController(text: PlatformAdminDeviceName.suggested());
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _deviceNameFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _deviceName.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _deviceNameFocus.dispose();
    super.dispose();
  }

  /// What is wrong with what stands in each field, said beside it until it is put right.
  String? _emailFault;
  String? _passwordFault;
  String? _deviceNameFault;

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) =>
            LavkooGateWidget(
          plate: getTranslated('platform_admin_title', context),
          title: getTranslated('platform_admin_sign_in_title', context)!,
          note: getTranslated('platform_admin_sign_in_subtitle', context),
          onBack: () => Navigator.maybePop(context),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ..._whyHere(controller),
                ..._fields(),
                LavkooGrowWidget(child: _refusal(controller.signInFailure)),
                const SizedBox(height: 8),
                CustomButtonWidget(
                  backgroundColor: LavkooPalette.of(context).primary,
                  btnTxt: getTranslated('platform_admin_sign_in_button', context),
                  isLoading: controller.stage == PlatformAdminStage.signingIn,
                  onTap: _submit,
                ),
              ]),
        ),
      );

  /// Why somebody who was inside stands before the door again.
  List<Widget> _whyHere(PlatformAdminController controller) => <Widget>[
        if (controller.sessionEnded) ...<Widget>[
          PlatformAdminNote(
            text: getTranslated('platform_admin_session_ended', context)!,
            icon: Icons.lock_clock_outlined,
          ),
          const SizedBox(height: 18),
        ],
        if (controller.secondFactorEnd != null) ...<Widget>[
          PlatformAdminNote(
            text: PlatformAdminTexts.secondFactorEnd(
                context, controller.secondFactorEnd!),
            icon: Icons.timer_off_outlined,
          ),
          const SizedBox(height: 18),
        ],
      ];

  List<Widget> _fields() => <Widget>[
        LavkooFieldWidget(
          name: getTranslated('email', context)!,
          fault: _emailFault,
          child: CustomTextFieldWidget(
            border: true,
            prefixIcon: Icons.mail_outline_rounded,
            focusNode: _emailFocus,
            nextNode: _passwordFocus,
            textInputType: TextInputType.emailAddress,
            controller: _email,
            onChanged: (_) => _forgive(() => _emailFault = null),
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('password', context)!,
          fault: _passwordFault,
          // The hint of this field is empty, and a screen reader has to be told what is typed here.
          child: Semantics(
            label: getTranslated('password', context),
            child: CustomTextFieldWidget(
              border: true,
              isPassword: true,
              prefixIcon: Icons.lock_outline_rounded,
              focusNode: _passwordFocus,
              nextNode: _deviceNameFocus,
              controller: _password,
              onChanged: (_) => _forgive(() => _passwordFault = null),
            ),
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('platform_admin_device_name', context)!,
          note: getTranslated('platform_admin_device_name_note', context),
          fault: _deviceNameFault,
          child: CustomTextFieldWidget(
            border: true,
            prefixIcon: Icons.phone_android_outlined,
            focusNode: _deviceNameFocus,
            textInputAction: TextInputAction.done,
            maxSize: PlatformAdminDeviceName.maxLength,
            controller: _deviceName,
            onChanged: (_) => _forgive(() => _deviceNameFault = null),
            onFieldSubmit: (_) => _submit(),
          ),
        ),
      ];

  Widget _refusal(PlatformAdminFailure? failure) => failure == null
      ? const SizedBox(width: double.infinity)
      : Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: PlatformAdminFailureBanner(
            failure: failure,
            message: PlatformAdminTexts.signInFailure(context, failure),
          ),
        );

  void _forgive(VoidCallback forget) {
    if (_emailFault != null ||
        _passwordFault != null ||
        _deviceNameFault != null) {
      setState(forget);
    }
  }

  Future<void> _submit() async {
    final String email = _email.text.trim();
    final String password = _password.text;
    final String deviceName = _deviceName.text.trim();

    setState(() {
      _emailFault = _wrongWithTheEmail(email);
      _passwordFault =
          password.isEmpty ? getTranslated('enter_password', context) : null;
      _deviceNameFault = deviceName.isEmpty
          ? getTranslated('platform_admin_enter_device_name', context)
          : null;
    });
    if (_emailFault != null ||
        _passwordFault != null ||
        _deviceNameFault != null) {
      return LavkooHaptics.warning();
    }

    final bool signedIn =
        await Provider.of<PlatformAdminController>(context, listen: false)
            .signIn(email: email, password: password, deviceName: deviceName);

    if (!signedIn && mounted) _password.clear();
  }

  String? _wrongWithTheEmail(String email) => email.isEmpty
      ? getTranslated('enter_email_address', context)
      : EmailChecker.isNotValid(email)
          ? getTranslated('enter_valid_email', context)
          : null;
}
