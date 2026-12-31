import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_check_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/forget_password_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/registration_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_sign_in.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/member/screens/member_shell_screen.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_entry_button.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the door of the shop asks for, and the ways for somebody who has none of it: a forgotten password, a shop not opened yet, and
/// the door of the platform.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.howFarOpen, this.why});

  /// Told how much of what is asked for has been typed, from nothing to one.
  final ValueNotifier<double>? howFarOpen;

  /// Why somebody who was signed in is asked again.
  final String? why;

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _emailFault;
  String? _passwordFault;

  /// Why the platform did not let them in, where it is not the fault of a field.
  String? _refusal;

  /// Said until they try again.
  late String? _whyAskedAgain = widget.why;

  /// The shop is known and has only to wait for the platform.
  bool _hasToWait = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_tellTheDoor);
    _passwordController.addListener(_tellTheDoor);

    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    if (auth.isUnAuthorize) return;
    _emailController.text = auth.getUserEmail();
    // The password lives in the secure store of the phone, which answers late. On a slow phone it answers after the
    // seller has begun to type: what they typed stays.
    auth.primeCredentialCache().then((_) {
      if (mounted && _passwordController.text.isEmpty) {
        _passwordController.text = auth.getUserPassword();
      }
    });
    auth.setUnAuthorize(true, update: false);
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _tellTheDoor() {
    final ValueNotifier<double>? door = widget.howFarOpen;
    if (door == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      door.value =
          (EmailChecker.isNotValid(_emailController.text.trim()) ? 0 : .5) +
              (_passwordController.text.trim().length < 6 ? 0 : .5);
    });
  }

  String? _wrongWithTheEmail(String email) => email.isEmpty
      ? getTranslated('enter_email_address', context)
      : EmailChecker.isNotValid(email)
          ? getTranslated('enter_valid_email', context)
          : null;

  String? _wrongWithThePassword(String password) => password.isEmpty
      ? getTranslated('enter_password', context)
      : password.length < 6
          ? getTranslated('password_should_be', context)
          : null;

  Future<void> _enter() async {
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    setState(() {
      _refusal = null;
      _whyAskedAgain = null;
      _hasToWait = false;
      _emailFault = _wrongWithTheEmail(email);
      _passwordFault = _wrongWithThePassword(password);
    });
    if (_emailFault != null || _passwordFault != null) {
      return LavkooHaptics.warning();
    }

    final ApiResponse answer =
        await auth.login(context, emailAddress: email, password: password);
    if (answer.response?.statusCode != 200) return _sayWhy(answer);

    if (auth.isActiveRememberMe) {
      auth.saveUserNumberAndPassword(email, password);
    } else {
      await auth.clearUserEmailAndPassword();
    }

    final String? token = MemberSignIn.tokenIn(answer);
    await (token == null
        ? MemberSession.ofTheApp?.forget()
        : MemberSession.ofTheApp?.open(token));
    await Navigator.pushAndRemoveUntil(
      Get.context!,
      MaterialPageRoute<void>(
          builder: (_) => token == null
              ? const DashboardScreen()
              : const MemberShellScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _sayWhy(ApiResponse answer) {
    if (!mounted) return;
    LavkooHaptics.warning();
    setState(() {
      switch (answer.error) {
        case 'pending':
          _hasToWait = true;
          _refusal = getTranslated('your_account_is_in_review_process', context);
        case 'unauthorized':
          _passwordFault = getTranslated('invalid_credential', context);
        default:
          _refusal = ApiChecker.reasonOf(answer);
      }
    });
  }

  void _open(Widget page) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Provider.of<AuthController>(context);

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooFieldWidget(
            name: getTranslated('email', context)!,
            fault: _emailFault,
            child: CustomTextFieldWidget(
              border: true,
              prefixIcon: Icons.mail_outline_rounded,
              focusNode: _emailFocus,
              nextNode: _passwordFocus,
              textInputType: TextInputType.emailAddress,
              controller: _emailController,
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('password', context)!,
            fault: _passwordFault,
            margin: const EdgeInsets.only(bottom: 6),
            child: CustomTextFieldWidget(
              border: true,
              isPassword: true,
              prefixIcon: Icons.lock_outline_rounded,
              focusNode: _passwordFocus,
              textInputAction: TextInputAction.done,
              controller: _passwordController,
            ),
          ),
          _rememberedOrForgotten(auth),
          LavkooGrowWidget(child: _why()),
          const SizedBox(height: 14),
          LavkooBusyButtonWidget(
            isBusy: auth.isLoading,
            onPressed: _enter,
            text: getTranslated('login', context)!,
          ),
          const SizedBox(height: 30),
          _otherWays(),
        ],
      ),
    );
  }

  Widget _rememberedOrForgotten(AuthController auth) => Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            InkWell(
              borderRadius: BorderRadius.circular(LavkooShape.button),
              onTap: auth.toggleRememberMe,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 2),
                child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  LavkooCheckWidget(
                    isTicked: auth.isActiveRememberMe,
                    onTick: (_) => auth.toggleRememberMe(),
                  ),
                  Text(getTranslated('remember_me', context)!,
                      style: LavkooType.note
                          .copyWith(color: LavkooPalette.of(context).text)),
                ]),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4)),
              onPressed: () => _open(const ForgotPasswordScreen()),
              child: Text(getTranslated('forget_password', context)!),
            ),
          ]);

  Widget _why() {
    final String? why = _refusal ??
        (_whyAskedAgain == null
            ? null
            : getTranslated(_whyAskedAgain, context));
    if (why == null) return const SizedBox(width: double.infinity);
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNoticeWidget(
      margin: const EdgeInsets.only(top: 14),
      icon:
          _hasToWait ? Icons.hourglass_top_rounded : Icons.error_outline_rounded,
      color: _hasToWait ? null : palette.error,
      child: Text(why,
          style: LavkooType.note.copyWith(height: 1.5, color: palette.text)),
    );
  }

  Widget _otherWays() {
    final SplashController splash =
        Provider.of<SplashController>(context, listen: false);
    final bool mayOpenAShop = splash.configModel?.sellerRegistration == '1';

    return Column(children: <Widget>[
      if (mayOpenAShop)
        LavkooRowsWidget(margin: EdgeInsets.zero, children: <Widget>[
          LavkooRowWidget(
            icon: Icons.storefront_outlined,
            title: getTranslated('registration_here', context)!,
            note: getTranslated('dont_have_an_account', context),
            onTap: () => _open(const RegistrationScreen()),
          ),
        ]),
      const SizedBox(height: 10),
      TextButton(
        style: TextButton.styleFrom(
            foregroundColor: LavkooPalette.of(context).secondText),
        onPressed: () => _open(HtmlViewScreen(
            page: _pageNamed(
                'terms-and-conditions', splash.defaultBusinessPages))),
        child: Text(getTranslated('terms_and_condition', context)!),
      ),
      const PlatformAdminEntryButton(),
    ]);
  }

  BusinessPageModel? _pageNamed(String slug, List<BusinessPageModel>? pages) =>
      pages
          ?.where((BusinessPageModel page) => page.slug == slug)
          .lastOrNull;
}
