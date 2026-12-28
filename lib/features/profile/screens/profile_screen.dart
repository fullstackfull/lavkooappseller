import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_body.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/bank_info/controllers/bank_info_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String? _countryDialCode = '+880';

  File? file;
  final picker = ImagePicker();
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey<ScaffoldMessengerState>();

  void _choose() async {
    final pickedFile = await ImageValidationHelper.validateAndPickImage(
      source: ImageSource.gallery,
      context: context
    );

    if(pickedFile != null) {
      setState(() {
        file = File(pickedFile.path);
      });
    }
  }

  Future<void> _updateUserAccount() async {
    String firstName = _firstNameController.text.trim();
    String lastName = _firstNameController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    String password0 = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    if(Provider.of<ProfileController>(context, listen: false).userInfoModel!.fName == _firstNameController.text
        && Provider.of<ProfileController>(context, listen: false).userInfoModel!.lName == _lastNameController.text
        && Provider.of<ProfileController>(context, listen: false).userInfoModel!.phone == _phoneController.text && file == null
    && _passwordController.text.isEmpty && _confirmPasswordController.text.isEmpty) {
      showCustomSnackBarWidget(getTranslated('change_something_to_update', context), context, sanckBarType: SnackBarType.warning);

    }else if (firstName.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_first_name', context), context, sanckBarType: SnackBarType.warning);

    }else if (lastName.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_first_name', context), context, sanckBarType: SnackBarType.warning);

    }else if (phoneNumber.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_phone_number', context), context, sanckBarType: SnackBarType.warning);
    }

    else if((password0.isNotEmpty && password0.length < 6)
        || (confirmPassword.isNotEmpty && confirmPassword.length < 6)) {
      showCustomSnackBarWidget(getTranslated('password_be_at_least', context), context, sanckBarType: SnackBarType.warning);
    }

    else if(password0 != confirmPassword) {
      showCustomSnackBarWidget(getTranslated('password_did_not_match', context), context, sanckBarType: SnackBarType.warning);

    }
    else if(password0.isNotEmpty && !Provider.of<AuthController>(context, listen: false).isPasswordValid()) {
      showCustomSnackBarWidget(getTranslated('enter_valid_password', context), context, sanckBarType: SnackBarType.warning);
    }

    else {
      ProfileInfoModel updateUserInfoModel = Provider.of<ProfileController>(context, listen: false).userInfoModel!;
      updateUserInfoModel.fName = _firstNameController.text;
      updateUserInfoModel.lName = _lastNameController.text;
      updateUserInfoModel.phone = _countryDialCode! + _phoneController.text;
      String password = _passwordController.text;

      ProfileInfoModel bank = Provider.of<BankInfoController>(context, listen: false).bankInfoOrEmpty;
      ProfileBody sellerBody = ProfileBody(
          sMethod: '_put', fName: _firstNameController.text, lName: _lastNameController.text,
        image: updateUserInfoModel.image,
          bankName: bank.bankName, branch: bank.branch, holderName: bank.holderName, accountNo: bank.accountNo,
      );

      await Provider.of<ProfileController>(context, listen: false).updateUserInfo(
        updateUserInfoModel, sellerBody, file, Provider.of<AuthController>(context, listen: false).getUserToken(), password);
    }
  }

  @override
  void initState() {
    super.initState();
    Provider.of<AuthController>(context, listen: false).validPassCheck('', isUpdate: false);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: CustomAppBarWidget(isBackButtonExist: true, title: getTranslated('edit_profile', context)),
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      body: Consumer<AuthController>(
        builder: (context, authController, child) {
          return Consumer<ProfileController>(
            builder: (context, profile, child) {
              if(_firstNameController.text.isEmpty || _lastNameController.text.isEmpty) {
                _firstNameController.text = profile.userInfoModel!.fName!;
                _lastNameController.text = profile.userInfoModel!.lName!;
                if (profile.userInfoModel!.phone != null) {
                String countryCode = CountryCodeHelper.getCountryCode(profile.userInfoModel!.phone!)!;
                _countryDialCode = countryCode;
                profile.setCountryDialCode(_countryDialCode);
                String phoneNumberOnly = CountryCodeHelper.extractPhoneNumber(countryCode, profile.userInfoModel!.phone!);
                _phoneController.text = phoneNumberOnly;
                }
              }
              return ListView(padding: const EdgeInsets.fromLTRB(16, 20, 16, 24), children: [
                Center(
                  child: LavkooFaceWidget(
                    size: 104,
                    name: profile.userInfoModel!.fName ?? '',
                    address: profile.userInfoModel!.imageFullUrl?.path,
                    path: file?.path,
                    onPick: _choose,
                  ),
                ),
                const SizedBox(height: 8),
                const MediaGuidanceWidget(of: 'person', textAlign: TextAlign.center),
                const SizedBox(height: 20),
                LavkooGroupWidget(
                  title: getTranslated('personal_information', context)!,
                  child: Column(children: [
                    LavkooFieldWidget(
                      name: getTranslated('first_name', context)!,
                      isRequired: true,
                      child: CustomTextFieldWidget(
                        border: true,
                        textInputType: TextInputType.name,
                        focusNode: _fNameFocus,
                        nextNode: _lNameFocus,
                        hintText: profile.userInfoModel!.fName ?? '',
                        controller: _firstNameController,
                      ),
                    ),
                    LavkooFieldWidget(
                      name: getTranslated('last_name', context)!,
                      child: CustomTextFieldWidget(
                        border: true,
                        textInputType: TextInputType.name,
                        focusNode: _lNameFocus,
                        nextNode: _phoneFocus,
                        hintText: profile.userInfoModel!.lName,
                        controller: _lastNameController,
                      ),
                    ),
                    LavkooFieldWidget(
                      name: getTranslated('phone', context)!,
                      isRequired: true,
                      child: Row(children: [
                        CodePickerWidget(
                          onChanged: (CountryCode countryCode) {
                            _countryDialCode = countryCode.dialCode;
                            profile.setCountryDialCode(_countryDialCode);
                          },
                          initialSelection: profile.countryDialCode,
                          favorite: [profile.countryDialCode!],
                          showDropDownButton: true,
                          padding: EdgeInsets.zero,
                          showFlagMain: true,
                          textStyle: robotoRegular.copyWith(fontSize: 14, color: LavkooPalette.of(context).text),
                        ),
                        Expanded(
                          child: CustomTextFieldWidget(
                            border: true,
                            textInputType: TextInputType.phone,
                            focusNode: _phoneFocus,
                            nextNode: _passwordFocus,
                            hintText: profile.userInfoModel!.phone ?? "",
                            controller: _phoneController,
                            isPhoneNumber: true,
                          ),
                        ),
                      ]),
                    ),
                    LavkooFieldWidget(
                      name: getTranslated('email_address', context)!,
                      note: getTranslated('your_email_stays_as_it_is', context),
                      margin: EdgeInsets.zero,
                      child: CustomTextFieldWidget(
                        idDate: true,
                        hintText: profile.userInfoModel!.email ?? "",
                        border: true,
                      ),
                    ),
                  ]),
                ),
                LavkooGroupWidget(
                  title: getTranslated('change_password', context)!,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(getTranslated('leave_empty_to_keep_your_password', context)!,
                        style: robotoRegular.copyWith(
                            fontSize: 13, height: 1.5, color: LavkooPalette.of(context).mutedText)),
                    const SizedBox(height: 16),
                    LavkooFieldWidget(
                      name: getTranslated('password', context)!,
                      child: CustomTextFieldWidget(
                        border: true,
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        isPassword: true,
                        nextNode: _confirmPasswordFocus,
                        textInputAction: TextInputAction.next,
                        onChanged: (value){
                          if(value.isNotEmpty){
                            if(!authController.showPassView) {
                              authController.showHidePass();
                            }
                            authController.validPassCheck(value);
                          }else{
                            if(authController.showPassView){
                              authController.showHidePass();
                            }
                          }
                        },
                      ),
                    ),
                    if (authController.showPassView)
                      const Padding(padding: EdgeInsets.only(bottom: 16), child: PassView()),
                    LavkooFieldWidget(
                      name: getTranslated('confirm_password', context)!,
                      margin: EdgeInsets.zero,
                      child: CustomTextFieldWidget(
                        border: true,
                        isPassword: true,
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocus,
                        textInputAction: TextInputAction.done,
                      ),
                    ),
                  ]),
                ),
              ]);
            },
          );
        }
      ),
      bottomNavigationBar: Consumer<ProfileController>(
        builder: (context, profile, child) => LavkooBottomBarWidget(children: [
          CustomButtonWidget(
            isLoading: profile.isLoading,
            onTap: _updateUserAccount,
            btnTxt: getTranslated('update_profile', context),
          ),
        ]),
      ),
    );
  }
}
