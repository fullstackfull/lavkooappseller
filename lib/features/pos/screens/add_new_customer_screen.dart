import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/customer_body.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';

class AddNewCustomerScreen extends StatefulWidget {
  const AddNewCustomerScreen({super.key});

  @override
  State<AddNewCustomerScreen> createState() => _AddNewCustomerScreenState();
}

class _AddNewCustomerScreenState extends State<AddNewCustomerScreen> {

  final TextEditingController _fName = TextEditingController();
  final TextEditingController _lName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _country = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _zipCode = TextEditingController();
  final TextEditingController _address = TextEditingController();


  final FocusNode _fNameNode = FocusNode();
  final FocusNode _lNameNode = FocusNode();
  final FocusNode _emailNode = FocusNode();
  final FocusNode _phoneNode = FocusNode();
  final FocusNode _countryNode = FocusNode();
  final FocusNode _cityNode = FocusNode();
  final FocusNode _zipCodeNode = FocusNode();
  final FocusNode _addressNode = FocusNode();
  String? _countryDialCode = "+880";
  @override
  void initState() {
    _countryDialCode = CountryCode.fromCountryCode(Provider.of<SplashController>(context, listen: false).configModel!.countryCode!).dialCode;
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('add_new_customer', context), isBackButtonExist: true),
      body: Consumer<CartController>(
        builder: (context,customerProvider,_) {
          return Column(children: [
            Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
              LavkooGroupWidget(title: getTranslated('customer_information', context)!, child: Column(children: [
                _field('first_name', _fName, _fNameNode, next: _lNameNode),
                _field('last_name', _lName, _lNameNode, next: _emailNode),
                _field('email_address', _email, _emailNode, next: _phoneNode, type: TextInputType.emailAddress),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CodePickerWidget(
                    onChanged: (CountryCode countryCode) {
                      _countryDialCode = countryCode.dialCode;
                    },
                    initialSelection: _countryDialCode,
                    favorite: [_countryDialCode!],
                    showDropDownButton: true,
                    padding: EdgeInsets.zero,
                    showFlagMain: true,
                    textStyle: robotoRegular.copyWith(color: LavkooPalette.of(context).text),
                  ),
                  Expanded(child: _field('ENTER_MOBILE_NUMBER', _phone, _phoneNode, next: _countryNode, type: TextInputType.phone, isPhone: true)),
                ]),
              ])),
              const SizedBox(height: 12),
              LavkooGroupWidget(title: getTranslated('address', context)!, child: Column(children: [
                _field('country', _country, _countryNode, next: _cityNode),
                _field('city', _city, _cityNode, next: _zipCodeNode),
                _field('zip_code', _zipCode, _zipCodeNode, next: _addressNode),
                _field('address', _address, _addressNode),
              ])),
            ])),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: customerProvider.isLoading ? const Center(heightFactor: 1, child: CircularProgressIndicator()) :
              CustomButtonWidget(btnTxt: getTranslated('add', context),
                onTap: (){
                String firstName = _fName.text.trim();
                String lastName = _lName.text.trim();
                String email = _email.text.trim();
                String phone =  _phone.text.trim();
                String country = _country.text.trim();
                String city = _city.text.trim();
                String zip = _zipCode.text.trim();
                String address = _address.text.trim() ;

                if(firstName.isEmpty){
                  showCustomSnackBarWidget(getTranslated('first_name_is_required', context), context,  sanckBarType: SnackBarType.warning);
                }else if(lastName.isEmpty){
                  showCustomSnackBarWidget(getTranslated('last_name_is_required', context), context, sanckBarType: SnackBarType.warning);
                }else if(email.isEmpty){
                  showCustomSnackBarWidget(getTranslated('email_is_required', context), context, sanckBarType: SnackBarType.warning);
                }else if(email.isEmpty){
                  showCustomSnackBarWidget(getTranslated('email_name_is_required', context), context, sanckBarType: SnackBarType.warning);
                }else if (EmailChecker.isNotValid(email)) {
                  showCustomSnackBarWidget(getTranslated('email_is_ot_valid', context), context, sanckBarType: SnackBarType.warning);
                }else if(phone.isEmpty){
                  showCustomSnackBarWidget(getTranslated('phone_is_required', context), context, sanckBarType: SnackBarType.warning );
                }else if(country.isEmpty){
                  showCustomSnackBarWidget(getTranslated('country_is_required', context), context, sanckBarType: SnackBarType.warning);
                }else if(city.isEmpty){
                  showCustomSnackBarWidget(getTranslated('city_is_required', context), context, sanckBarType: SnackBarType.warning);
                }else if(zip.isEmpty){
                  showCustomSnackBarWidget(getTranslated('zip_is_required', context), context, sanckBarType: SnackBarType.warning);
                }else if(address.isEmpty){
                  showCustomSnackBarWidget(getTranslated('address_is_required', context), context, sanckBarType: SnackBarType.warning);
                }else{
                  phone = _countryDialCode! + phone;
                  CustomerBody customerBody = CustomerBody(
                    fName :  firstName,
                    lName: lastName,
                    email: email,
                    phone: phone,
                    country: country,
                    city: city,
                    zipCode: zip,
                    address: address

                  );
                  customerProvider.addNewCustomer(context, customerBody);
                }},),
            )
          ]);
        }
      ),
    );
  }

  Widget _field(String word, TextEditingController controller, FocusNode node, {FocusNode? next, TextInputType type = TextInputType.name, bool isPhone = false}) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: CustomTextFieldWidget(
          border: true,
          hintText: getTranslated(word, context),
          focusNode: node,
          nextNode: next,
          isPhoneNumber: isPhone,
          textInputType: type,
          controller: controller,
          textInputAction: next == null ? TextInputAction.done : TextInputAction.next,
          formProduct: true,
        ),
      );
}
