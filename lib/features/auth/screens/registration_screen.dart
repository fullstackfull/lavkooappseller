import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/models/register_model.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/info_field_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/register_successfull_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/shop_image_rules.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';


class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> with TickerProviderStateMixin{
  TabController? _tabController;
  int selectedIndex = 0;

  AuthController authController =  Provider.of<AuthController>(Get.context!, listen: false);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);
    Provider.of<AuthController>(context, listen: false).setIndexForTabBar(1, isNotify: false);

    _tabController?.addListener((){
      switch (_tabController!.index){
        case 0:
          Provider.of<AuthController>(context, listen: false).setIndexForTabBar(1, isNotify: true);
          break;
        case 1:
          Provider.of<AuthController>(context, listen: false).setIndexForTabBar(0, isNotify: true);
          break;
      }
    });
    Provider.of<AuthController>(Get.context!, listen: false).setCountryDialCode(CountryCode.fromCountryCode(Provider.of<SplashController>(context, listen: false).configModel!.countryCode ?? '+880').dialCode);
    Provider.of<AuthController>(Get.context!, listen: false).emptyRegistrationData();
  }

  void _goBack() {
    if(_tabController?.index == 1) {
      _tabController?.index = 0;
      Provider.of<AuthController>(Get.context!, listen: false).setIndexForTabBar(1);
    }else if (Navigator.of(Get.context!).canPop()){
      Navigator.of(context).pop();
    }else {
      Navigator.pushAndRemoveUntil(Get.context!, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if(!didPop) _goBack();
      },

      child: Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('shop_application', context), isBackButtonExist: true, onBackPressed: _goBack),
        body: Consumer<AuthController>(
          builder: (authContext,authController, _) => Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(children: [
                _Step(number: 1, name: getTranslated('create_an_account', context)!, isReached: true),
                const SizedBox(width: 10),
                _Step(number: 2, name: getTranslated('shop_info', context)!, isReached: authController.selectionTabIndex != 1),
              ]),
            ),
            Expanded(child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              controller: _tabController,
              children: const [
                InfoFieldVIewWidget(),
                InfoFieldVIewWidget(isShopInfo: true,),
              ],
            )),
          ]),
        ),

        bottomNavigationBar: Consumer<AuthController>(
            builder: (context, authController, _) {
              return Column(mainAxisSize: MainAxisSize.min, children: [


                authController.isLoading? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ) :
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: LavkooShape.bar(context),
                    child:(authController.selectionTabIndex ==1) ?
                    CustomButtonWidget(btnTxt: getTranslated('proceed_to_next', context), onTap: (){
                      if(authController.emailController.text.trim().isEmpty) {
                        showCustomSnackBarWidget(getTranslated('email_is_required', context), context,  sanckBarType: SnackBarType.warning);
                      }
                      else if (EmailChecker.isNotValid(authController.emailController.text.trim())) {
                        showCustomSnackBarWidget(getTranslated('email_is_ot_valid', context), context,  sanckBarType: SnackBarType.warning);
                      }else if(authController.phoneController.text.trim().isEmpty){
                        showCustomSnackBarWidget(getTranslated('phone_is_required', context), context,  sanckBarType: SnackBarType.warning);
                      }
                      else if(authController.phoneController.text.trim().length<8){
                        showCustomSnackBarWidget(getTranslated('phone_number_is_not_valid', context), context,  sanckBarType: SnackBarType.warning);
                      }else if(authController.passwordController.text.trim().isEmpty){
                        showCustomSnackBarWidget(getTranslated('password_is_required', context), context,  sanckBarType: SnackBarType.warning);
                      }
                      else if(authController.passwordController.text.trim().length<8){
                        showCustomSnackBarWidget(getTranslated('password_minimum_length_is_6', context), context,  sanckBarType: SnackBarType.warning);
                      }
                      else if(authController.confirmPasswordController.text.trim().isEmpty){
                        showCustomSnackBarWidget(getTranslated('confirm_password_is_required', context), context,  sanckBarType: SnackBarType.warning);
                      }else if(authController.passwordController.text.trim() != authController.confirmPasswordController.text.trim()){
                        showCustomSnackBarWidget(getTranslated('password_is_mismatch', context), context,  sanckBarType: SnackBarType.warning);
                      } else if (authController.passwordController.text.trim().isNotEmpty && !authController.isPasswordValid()) {
                        showCustomSnackBarWidget(getTranslated('enter_valid_password', context), context, sanckBarType: SnackBarType.warning);
                      } else{
                        _tabController!.animateTo((_tabController!.index + 1) % 2);
                        selectedIndex = _tabController!.index + 1;
                        authController.setIndexForTabBar(selectedIndex);
                      }
                    }):

                    Row(children: [
                        Expanded(
                          child: CustomButtonWidget(
                            backgroundColor: !authController.isTermsAndCondition!? LavkooPalette.of(context).mutedText: LavkooPalette.of(context).primary,
                            btnTxt: getTranslated('submit', context), onTap: !authController.isTermsAndCondition!? null: () async {
                            if(authController.firstNameController.text.trim().isEmpty){
                              showCustomSnackBarWidget(getTranslated('first_name_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.lastNameController.text.trim().isEmpty){
                              showCustomSnackBarWidget(getTranslated('last_name_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.firstNameController.text.trim().isEmpty){
                              showCustomSnackBarWidget(getTranslated('first_name_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.lastNameController.text.trim().isEmpty){
                              showCustomSnackBarWidget(getTranslated('last_name_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.sellerProfileImage == null){
                              showCustomSnackBarWidget(getTranslated('profile_image_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.emailController.text.trim().isEmpty){
                              showCustomSnackBarWidget(getTranslated('email_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            } else if (EmailChecker.isNotValid(authController.emailController.text.trim())) {
                              showCustomSnackBarWidget(getTranslated('email_is_ot_valid', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.phoneController.text.trim().isEmpty){
                              showCustomSnackBarWidget(getTranslated('phone_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            } else if(authController.phoneController.text.trim().length<8){
                              showCustomSnackBarWidget(getTranslated('phone_number_is_not_valid', context), context,  sanckBarType: SnackBarType.warning);
                            }
                            else if(authController.shopNameController.text.trim().isEmpty){
                            showCustomSnackBarWidget(getTranslated('shop_name_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.shopAddressController.text.trim().isEmpty){
                            showCustomSnackBarWidget(getTranslated('shop_address_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.shopLogo == null){
                            showCustomSnackBarWidget(getTranslated('shop_logo_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.shopBanner == null){
                            showCustomSnackBarWidget(getTranslated('shop_banner_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(authController.secondaryBanner == null && ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).isAsked){
                              showCustomSnackBarWidget(getTranslated('secondary_banner_is_required', context), context,  sanckBarType: SnackBarType.warning);
                            }else if(Provider.of<ShopController>(context, listen: false).tinCertificateFile != null && (( await Provider.of<ShopController>(context, listen: false).tinCertificateFile?.length() ?? 0) > (2 * 1024 * 1024)) ) {
                              showCustomSnackBarWidget(getTranslated('single_file_size_can_not_be_more_than', Get.context!), Get.context!,  sanckBarType: SnackBarType.warning);
                            } else {
                              RegisterModel registerModel =  RegisterModel(
                                fName: authController.firstNameController.text.trim(),
                                lName: authController.lastNameController.text.trim(),
                                phone: "${authController.countryDialCode}${authController.phoneController.text.trim()}",
                                email: authController.emailController.text.trim(),
                                password: authController.passwordController.text.trim(),
                                confirmPassword: authController.confirmPasswordController.text.trim(),
                                shopName: authController.shopNameController.text.trim(),
                                shopAddress: authController.shopAddressController.text.trim(),
                                businessTin: authController.tinNumberController.text.trim(),
                                tinExpireDate: Provider.of<ShopController>(Get.context!, listen: false).tinExpireDate?.toString(),
                              );
                              authController.registration(Get.context!, registerModel, Provider.of<ShopController>(Get.context!, listen: false).tinCertificateFile).then((value){
                                if(value.response?.statusCode == 200){
                                  showCupertinoModalPopup( context: Get.context!,
                                    barrierDismissible: false,
                                    builder: (_) => const RegisterSuccessfulWidget());
                                }
                              });
                            }
                          }),

                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
        ),
      ),
    );
  }
}

/// How far along the application is: a line that fills, and the name of the part under it.
class _Step extends StatelessWidget {
  const _Step({required this.number, required this.name, required this.isReached});

  final int number;
  final String name;
  final bool isReached;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        height: 4,
        decoration: BoxDecoration(
          color: isReached ? palette.primary : palette.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(height: 8),
      Text('$number. $name', style: robotoMedium.copyWith(
        fontSize: 13.5,
        color: isReached ? palette.primary : palette.mutedText,
      )),
    ]));
  }
}
