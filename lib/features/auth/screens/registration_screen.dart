import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/file_of_a_new_shop.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/models/register_model.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/how_full_the_file_is_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/info_field_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/register_successfull_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/tabs_of_the_file_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/utill/shop_image_rules.dart';

/// The file of somebody who wants to open a shop: two sheets behind each other, the account and the shop, and a ring that closes as
/// they fill. What is wrong is said beside the field it is wrong in, and the page goes there.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  /// The number the controller knows the sheet of the account by; the sheet of the shop is the other one.
  static const int _account = 1;
  static const int _shop = 0;
  static const int _largestCertificate = 2 * 1024 * 1024;

  final Map<AskedOfAShop, GlobalKey> _places = <AskedOfAShop, GlobalKey>{
    for (final AskedOfAShop asked in AskedOfAShop.values) asked: GlobalKey(),
  };
  Map<AskedOfAShop, String> _faults = const <AskedOfAShop, String>{};
  String? _refusal;

  AuthController get _auth =>
      Provider.of<AuthController>(context, listen: false);
  ShopController get _papers =>
      Provider.of<ShopController>(context, listen: false);

  @override
  void initState() {
    super.initState();
    _auth
      ..setIndexForTabBar(_account, isNotify: false)
      ..setCountryDialCode(CountryCodeHelper.ofTheShop(context))
      ..emptyRegistrationData();
  }

  bool _lacksTheSecondBanner(AuthController authController) =>
      (authController.secondaryBanner == null &&
          ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).isAsked);

  FileOfANewShop _fileOf(AuthController auth) => FileOfANewShop(auth,
      lacksTheSecondBanner: _lacksTheSecondBanner(auth));

  void _goBack() {
    if (_auth.selectionTabIndex != _account) {
      _auth.setIndexForTabBar(_account);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
          (Route<dynamic> route) => false);
    }
  }

  /// Whether a sheet may be left behind; if not, the page goes to what is wrong with it.
  bool _isInOrder({required bool isOfTheAccount}) {
    final Map<AskedOfAShop, String> faults =
        _fileOf(_auth).faults(context, isOfTheAccount: isOfTheAccount);
    _show(faults);

    return faults.isEmpty;
  }

  /// Says every fault where it is and goes to the first of them.
  void _show(Map<AskedOfAShop, String> faults, {String? refusal}) {
    setState(() {
      _faults = faults;
      _refusal = refusal;
    });
    if (faults.isEmpty) return;

    LavkooHaptics.warning();
    final AskedOfAShop first =
        AskedOfAShop.values.firstWhere(faults.containsKey);
    _auth.setIndexForTabBar(first.isOfTheAccount ? _account : _shop);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? place = _places[first]?.currentContext;
      if (place == null || !place.mounted) return;
      Scrollable.ensureVisible(place,
          alignment: .2, duration: LavkooMotion.of(context).duration);
    });
  }

  void _toTheShop() {
    FocusScope.of(context).unfocus();
    if (_isInOrder(isOfTheAccount: true)) _auth.setIndexForTabBar(_shop);
  }

  Future<bool> _isCertificateTooLarge() async {
    final XFile? certificate = _papers.tinCertificateFile;

    return certificate != null &&
        await certificate.length() > _largestCertificate;
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!_isInOrder(isOfTheAccount: false)) return;
    final bool isTooLarge = await _isCertificateTooLarge();
    if (!mounted) return;
    if (isTooLarge) {
      return _show(<AskedOfAShop, String>{
        AskedOfAShop.certificate:
            '${getTranslated('single_file_size_can_not_be_more_than', context)} ${lavkooApart('2 MB')}',
      });
    }

    final ApiResponse answer = await _auth.registration(
        context, _application(), _papers.tinCertificateFile);
    if (answer.response?.statusCode == 200) {
      return showCupertinoModalPopup<void>(
          context: Get.context!,
          barrierDismissible: false,
          builder: (_) => const RegisterSuccessfulWidget());
    }
    if (!mounted) return;
    final RefusedFile refused = RefusedFile.of(answer);
    _show(refused.faults,
        refusal: refused.faults.isEmpty
            ? getTranslated(refused.reason ?? 'something_went_wrong', context)
            : null);
  }

  RegisterModel _application() {
    String of(TextEditingController words) => words.text.trim();
    final AuthController auth = _auth;

    return RegisterModel(
      fName: of(auth.firstNameController),
      lName: of(auth.lastNameController),
      phone: '${auth.countryDialCode}${of(auth.phoneController)}',
      email: of(auth.emailController),
      password: of(auth.passwordController),
      confirmPassword: of(auth.confirmPasswordController),
      shopName: of(auth.shopNameController),
      shopAddress: of(auth.shopAddressController),
      businessTin: of(auth.tinNumberController),
      tinExpireDate: _papers.tinExpireDate?.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Provider.of<AuthController>(context);
    final bool isAccount = auth.selectionTabIndex == _account;
    final bool isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('shop_application', context),
            isBackButtonExist: true,
            onBackPressed: _goBack),
        body: _whenSomethingIsTyped(
          auth,
          (BuildContext context) {
            final FileOfANewShop file = _fileOf(auth);

            return Column(children: <Widget>[
              LavkooGrowWidget(
                child: isTyping
                    ? const SizedBox(width: double.infinity)
                    : HowFullTheFileIsWidget(
                        filled: file.filled, all: FileOfANewShop.all.length),
              ),
              TabsOfTheFileWidget(
                isAccountOpen: isAccount,
                isAccountFull: file.isFull(isOfTheAccount: true),
                isShopFull: file.isFull(isOfTheAccount: false),
                onAccount: () => auth.setIndexForTabBar(_account),
                onShop: _toTheShop,
              ),
              Expanded(
                child: ColoredBox(
                  color: LavkooPalette.of(context).surface,
                  child: InfoFieldVIewWidget(
                    key: ValueKey<bool>(isAccount),
                    isShopInfo: !isAccount,
                    faults: _faults,
                    places: _places,
                  ),
                ),
              ),
            ]);
          },
        ),
        bottomNavigationBar: isAccount ? _next() : _submit(auth),
      ),
    );
  }

  Widget _whenSomethingIsTyped(AuthController auth, WidgetBuilder page) =>
      ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          auth.emailController,
          auth.phoneController,
          auth.passwordController,
          auth.confirmPasswordController,
          auth.firstNameController,
          auth.lastNameController,
          auth.shopNameController,
          auth.shopAddressController,
        ]),
        builder: (BuildContext context, _) => page(context),
      );

  Widget _next() => LavkooBottomBarWidget(children: <Widget>[
        FilledButton(
            onPressed: _toTheShop,
            child: Text(getTranslated('proceed_to_next', context)!)),
      ]);

  Widget _submit(AuthController auth) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isAgreed = auth.isTermsAndCondition ?? false;
    final String? above = isAgreed
        ? _refusal
        : getTranslated('agree_to_the_terms_to_send', context);

    return LavkooBottomBarWidget(
      above: above == null
          ? null
          : Text(above,
              textAlign: TextAlign.center,
              style: LavkooType.note.copyWith(
                  height: 1.4,
                  color: isAgreed ? palette.error : palette.mutedText)),
      children: <Widget>[
        LavkooBusyButtonWidget(
          isBusy: auth.isLoading,
          onPressed: isAgreed ? _send : null,
          text: getTranslated('send_the_application', context)!,
        ),
      ],
    );
  }
}
