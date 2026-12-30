import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/features/bank_info/controllers/bank_info_controller.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_body.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

enum _Field { firstName, phone, password, confirmPassword }

/// Changes what the seller is called, how they are reached, their picture and their password. Its button is shut until something is
/// changed, and what is wrong is said under the field it is wrong in.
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
  final FocusNode _presentPasswordFocus = FocusNode();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _presentPasswordController =
      TextEditingController();

  /// What the shop said when it wanted the present password. A shop that wants none never makes the field appear.
  String? _whyThePresentPassword;

  /// Nothing where the number is kept without the code of a country.
  String _countryDialCode = '';
  bool _isFilled = false;
  Map<_Field, String> _faults = const <_Field, String>{};
  File? file;

  @override
  void initState() {
    super.initState();
    final AuthController auth =
        Provider.of<AuthController>(context, listen: false);
    auth.validPassCheck('', isUpdate: false);
    if (auth.showPassView) auth.showHidePass(isUpdate: false);
    if (Provider.of<ProfileController>(context, listen: false).userInfoModel ==
        null) {
      Provider.of<ProfileController>(context, listen: false).getSellerInfo();
    }
  }

  @override
  void dispose() {
    for (final ChangeNotifier used in <ChangeNotifier>[
      _fNameFocus,
      _lNameFocus,
      _phoneFocus,
      _passwordFocus,
      _confirmPasswordFocus,
      _presentPasswordFocus,
      _firstNameController,
      _lastNameController,
      _phoneController,
      _passwordController,
      _confirmPasswordController,
      _presentPasswordController,
    ]) {
      used.dispose();
    }
    super.dispose();
  }

  void _fill(ProfileController profile) {
    final ProfileInfoModel seller = profile.userInfoModel!;
    _isFilled = true;
    _firstNameController.text = seller.fName ?? '';
    _lastNameController.text = seller.lName ?? '';
    final String phone = seller.phone ?? '';
    _countryDialCode = CountryCodeHelper.getCountryCode(phone) ?? '';
    profile.setCountryDialCode(_countryDialCode);
    _phoneController.text = _countryDialCode.isEmpty
        ? phone
        : CountryCodeHelper.extractPhoneNumber(_countryDialCode, phone);
  }

  bool _isChanged(ProfileInfoModel seller) =>
      file != null ||
      _firstNameController.text != (seller.fName ?? '') ||
      _lastNameController.text != (seller.lName ?? '') ||
      '$_countryDialCode${_phoneController.text}' != (seller.phone ?? '') ||
      _passwordController.text.isNotEmpty ||
      _confirmPasswordController.text.isNotEmpty;

  Future<void> _choose() async {
    final XFile? chosen = await ImageValidationHelper.validateAndPickImage(
        source: ImageSource.gallery, context: context);
    if (chosen != null && mounted) setState(() => file = File(chosen.path));
  }

  Map<_Field, String> _whatIsMissing() {
    final String password = _passwordController.text;
    final bool isStrong = Provider.of<AuthController>(context, listen: false)
        .isPasswordValid();

    return <_Field, String>{
      if (_firstNameController.text.trim().isEmpty)
        _Field.firstName: getTranslated('enter_first_name', context)!,
      if (_phoneController.text.trim().isEmpty)
        _Field.phone: getTranslated('enter_phone_number', context)!,
      if (password.isNotEmpty && !isStrong)
        _Field.password: getTranslated('enter_valid_password', context)!,
      if (password != _confirmPasswordController.text)
        _Field.confirmPassword:
            getTranslated('password_did_not_match', context)!,
    };
  }

  Future<void> _updateUserAccount() async {
    FocusScope.of(context).unfocus();
    setState(() => _faults = _whatIsMissing());
    if (_faults.isNotEmpty) return LavkooHaptics.warning();

    final ProfileController profile =
        Provider.of<ProfileController>(context, listen: false);
    final ProfileInfoModel seller = profile.userInfoModel!;
    final ProfileInfoModel bank =
        Provider.of<BankInfoController>(context, listen: false).bankInfoOrEmpty;

    final bool isSaved = await profile.updateUserInfo(
      ProfileInfoModel(
        fName: _firstNameController.text,
        lName: _lastNameController.text,
        phone: '$_countryDialCode${_phoneController.text}',
      ),
      ProfileBody(
        sMethod: '_put',
        fName: _firstNameController.text,
        lName: _lastNameController.text,
        image: seller.image,
        bankName: bank.bankName ?? seller.bankName,
        branch: bank.branch ?? seller.branch,
        holderName: bank.holderName ?? seller.holderName,
        accountNo: bank.accountNo ?? seller.accountNo,
      ),
      file,
      Provider.of<AuthController>(context, listen: false).getUserToken(),
      _passwordController.text,
      presentPassword: _presentPasswordController.text,
    );
    if (!mounted) return;
    if (isSaved) return Navigator.of(context).pop();
    final String? why = profile.whyThePresentPassword;
    if (why == null) return;
    setState(() => _whyThePresentPassword = why);
    _presentPasswordFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController profile = Provider.of<ProfileController>(context);
    final ProfileInfoModel? seller = profile.userInfoModel;
    if (seller != null && !_isFilled) _fill(profile);

    return Scaffold(
      appBar: CustomAppBarWidget(
          isBackButtonExist: true,
          title: getTranslated('edit_profile', context)),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: seller == null
            ? const LavkooBonesWidget(
                height: 110, count: 4, padding: EdgeInsets.zero)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _picture(seller),
                  const SizedBox(height: 28),
                  _whoTheyAre(profile, seller),
                  const SizedBox(height: 12),
                  _newPassword(),
                ]),
      ),
      bottomNavigationBar: seller == null ? null : _save(profile, seller),
    );
  }

  Widget _picture(ProfileInfoModel seller) => Column(children: <Widget>[
        LavkooFaceWidget(
          size: 124,
          name: seller.fName ?? '',
          address: seller.imageFullUrl?.path,
          path: file?.path,
          onPick: _choose,
        ),
        const SizedBox(height: 10),
        const MediaGuidanceWidget(of: 'person', textAlign: TextAlign.center),
      ]);

  Widget _whoTheyAre(ProfileController profile, ProfileInfoModel seller) =>
      LavkooGroupWidget(
        title: getTranslated('personal_information', context)!,
        child: Column(children: <Widget>[
          LavkooTwoInARowWidget(children: <Widget>[
            _field(
              'first_name',
              fault: _faults[_Field.firstName],
              isRequired: true,
              child: CustomTextFieldWidget(
                border: true,
                textInputType: TextInputType.name,
                focusNode: _fNameFocus,
                nextNode: _lNameFocus,
                controller: _firstNameController,
              ),
            ),
            _field(
              'last_name',
              child: CustomTextFieldWidget(
                border: true,
                textInputType: TextInputType.name,
                focusNode: _lNameFocus,
                nextNode: _phoneFocus,
                controller: _lastNameController,
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _field(
            'phone',
            fault: _faults[_Field.phone],
            isRequired: true,
            child: Row(children: <Widget>[
              CodePickerWidget(
                onChanged: (CountryCode country) => setState(() {
                  _countryDialCode = country.dialCode ?? '';
                  profile.setCountryDialCode(_countryDialCode);
                }),
                initialSelection: profile.countryDialCode,
                favorite: <String>[profile.countryDialCode!],
                showDropDownButton: true,
                padding: EdgeInsets.zero,
                showFlagMain: true,
                textStyle: LavkooType.label
                    .copyWith(color: LavkooPalette.of(context).text),
              ),
              Expanded(
                child: CustomTextFieldWidget(
                  border: true,
                  textInputType: TextInputType.phone,
                  focusNode: _phoneFocus,
                  nextNode: _passwordFocus,
                  controller: _phoneController,
                  isPhoneNumber: true,
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          _emailThatStays(seller.email ?? ''),
        ]),
      );

  /// What they sign in with cannot be changed here, so it is not drawn as a field.
  Widget _emailThatStays(String email) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: <Widget>[
          Icon(Icons.mail_outline_rounded, size: 22, color: palette.mutedText),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(email,
                      textDirection: TextDirection.ltr,
                      style: LavkooType.words(
                          15, FontWeight.w700, palette.text)),
                  Text(getTranslated('your_email_stays_as_it_is', context)!,
                      style: LavkooType.note.copyWith(
                          fontSize: 13,
                          height: 1.5,
                          color: palette.mutedText)),
                ]),
          ),
        ]);
  }

  Widget _newPassword() {
    final AuthController auth = Provider.of<AuthController>(context);

    return LavkooGroupWidget(
      title: getTranslated('change_password', context)!,
      margin: EdgeInsets.zero,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('leave_empty_to_keep_your_password', context)!,
                style: LavkooType.note.copyWith(
                    height: 1.5, color: LavkooPalette.of(context).mutedText)),
            const SizedBox(height: 18),
            _field(
              'new_password',
              fault: _faults[_Field.password],
              child: CustomTextFieldWidget(
                border: true,
                controller: _passwordController,
                focusNode: _passwordFocus,
                isPassword: true,
                nextNode: _confirmPasswordFocus,
                onChanged: (String typed) {
                  if (typed.isNotEmpty != auth.showPassView) auth.showHidePass();
                  auth.validPassCheck(typed);
                },
              ),
            ),
            if (auth.showPassView) const PassView(),
            const SizedBox(height: 16),
            _field(
              'confirm_password',
              fault: _faults[_Field.confirmPassword],
              child: CustomTextFieldWidget(
                border: true,
                isPassword: true,
                controller: _confirmPasswordController,
                focusNode: _confirmPasswordFocus,
                textInputAction: TextInputAction.done,
              ),
            ),
            if (_whyThePresentPassword != null) ...<Widget>[
              const SizedBox(height: 16),
              _field(
                'present_password',
                note: _whyThePresentPassword,
                child: CustomTextFieldWidget(
                  border: true,
                  isPassword: true,
                  controller: _presentPasswordController,
                  focusNode: _presentPasswordFocus,
                  textInputAction: TextInputAction.done,
                ),
              ),
            ],
          ]),
    );
  }

  Widget _field(String name,
          {required Widget child,
          String? note,
          String? fault,
          bool isRequired = false}) =>
      LavkooFieldWidget(
        name: getTranslated(name, context)!,
        note: note,
        fault: fault,
        isRequired: isRequired,
        margin: EdgeInsets.zero,
        child: child,
      );

  Widget _save(ProfileController profile, ProfileInfoModel seller) =>
      ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[
          _firstNameController,
          _lastNameController,
          _phoneController,
          _passwordController,
          _confirmPasswordController,
        ]),
        builder: (BuildContext context, _) {
          final bool isChanged = _isChanged(seller);

          return LavkooBottomBarWidget(
            above: isChanged
                ? null
                : Text(getTranslated('change_something_to_update', context)!,
                    textAlign: TextAlign.center,
                    style: LavkooType.note
                        .copyWith(color: LavkooPalette.of(context).mutedText)),
            children: <Widget>[
              LavkooBusyButtonWidget(
                isBusy: profile.isLoading,
                onPressed: isChanged ? _updateUserAccount : null,
                text: getTranslated('update_profile', context)!,
              ),
            ],
          );
        },
      );
}
