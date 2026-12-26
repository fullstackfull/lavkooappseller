import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_entry_button.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/registration_screen.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/forget_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  TextEditingController? _emailController;
  TextEditingController? _passwordController;
  GlobalKey<FormState>? _formKeyLogin;

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();

    if(_emailController == null) {
      _emailController = TextEditingController();
      _passwordController = TextEditingController();
    }

    if(!Provider.of<AuthController>(context, listen: false).isUnAuthorize) {
      final AuthController authController = Provider.of<AuthController>(context, listen: false);
      _emailController!.text = authController.getUserEmail();
      // The password now lives in the Keystore/Keychain, which is async-only,
      // so prefill it once the secure store has been read.
      authController.primeCredentialCache().then((_) {
        // On a slow phone the store answers after the seller has begun to type: what they typed stays.
        if (mounted && _passwordController!.text.isEmpty) {
          setState(() => _passwordController!.text = authController.getUserPassword());
        }
      });
      authController.setUnAuthorize(true, update: false);
    }
  }

  @override
  void dispose() {
    _emailController!.dispose();
    _passwordController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<AuthController>(
      builder: (context, authProvider, child) => Form(
        key: _formKeyLogin,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextFieldWidget(
                border: true,
                prefixIcon: Icons.email_outlined,
                hintText: getTranslated('enter_email_address', context),
                focusNode: _emailFocus,
                nextNode: _passwordFocus,
                textInputType: TextInputType.emailAddress,
                controller: _emailController,
              ),
              const SizedBox(height: 14),

              CustomTextFieldWidget(
                border: true,
                isPassword: true,
                prefixIcon: Icons.lock_outline_rounded,
                hintText: getTranslated('password_hint', context),
                focusNode: _passwordFocus,
                textInputAction: TextInputAction.done,
                controller: _passwordController,
              ),
              const SizedBox(height: 4),

              Row(children: [
                Expanded(child: InkWell(
                  borderRadius: BorderRadius.circular(LavkooShape.button),
                  onTap: () => authProvider.toggleRememberMe(),
                  child: Row(children: [
                    Checkbox(
                      value: authProvider.isActiveRememberMe,
                      onChanged: (_) => authProvider.toggleRememberMe(),
                    ),
                    Flexible(child: Text(getTranslated('remember_me', context)!,
                      style: robotoRegular.copyWith(fontSize: 14, color: palette.text),
                    )),
                  ]),
                )),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                  ),
                  child: Text(getTranslated('forget_password', context)!),
                ),
              ]),
              const SizedBox(height: 16),

              if (authProvider.isLoading) const Center(child: SizedBox.square(
                dimension: LavkooShape.touch,
                child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
              )) else CustomButtonWidget(
                btnTxt: getTranslated('login', context),
                onTap: () async {
                  String email = _emailController!.text.trim();
                  String password = _passwordController!.text.trim();
                  if (email.isEmpty) {
                    showCustomSnackBarWidget(
                      getTranslated('enter_email_address', context),
                      context,
                      sanckBarType: SnackBarType.warning,
                    );
                  } else if (EmailChecker.isNotValid(email)) {
                    showCustomSnackBarWidget(
                      getTranslated('enter_valid_email', context),
                      context,
                      sanckBarType: SnackBarType.warning,
                    );
                  } else if (password.isEmpty) {
                    showCustomSnackBarWidget(
                      getTranslated('enter_password', context),
                      context,
                      sanckBarType: SnackBarType.warning,
                    );
                  } else if (password.length < 6) {
                    showCustomSnackBarWidget(
                      getTranslated('password_should_be', context),
                      context,
                      sanckBarType: SnackBarType.warning,
                    );
                  } else {
                    authProvider.login(
                      context,
                      emailAddress: email,
                      password: password,
                    ).then((status) async {
                      if (status.response?.statusCode == 200) {
                        if (authProvider.isActiveRememberMe) {
                          authProvider.saveUserNumberAndPassword(email, password);
                        } else {
                          authProvider.clearUserEmailAndPassword();
                        }
                        Navigator.pushAndRemoveUntil(
                          Get.context!,
                          MaterialPageRoute(builder: (_) => const DashboardScreen()),
                          (route) => false,
                        );
                      }
                    });
                  }
                },
              ),

              if (Provider.of<SplashController>(context, listen: false).configModel!.sellerRegistration == "1") Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(getTranslated('dont_have_an_account', context)!,
                      style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const RegistrationScreen()),
                      ),
                      child: Text(getTranslated('registration_here', context)!),
                    ),
                  ],
                ),
              ),

              Consumer<SplashController>(
                builder: (context, splashController, _) => TextButton(
                  style: TextButton.styleFrom(foregroundColor: palette.mutedText),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HtmlViewScreen(
                        page: getPageBySlug('terms-and-conditions', splashController.defaultBusinessPages),
                      ),
                    ),
                  ),
                  child: Text(getTranslated('terms_and_condition', context)!),
                ),
              ),

              const PlatformAdminEntryButton(),
            ],
          ),
        ),
      ),
    );
  }

  BusinessPageModel? getPageBySlug(String slug, List<BusinessPageModel>? pagesList) {
    BusinessPageModel? pageModel;
    if (pagesList != null && pagesList.isNotEmpty) {
      for (var page in pagesList) {
        if (page.slug == slug) {
          pageModel = page;
        }
      }
    }
    return pageModel;
  }
}
