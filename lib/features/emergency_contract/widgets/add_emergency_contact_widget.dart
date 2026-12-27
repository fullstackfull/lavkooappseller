import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/models/emergency_contact_model.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class AddEmergencyContactWidget extends StatefulWidget {
  final ContactList? contactList;
  final int? index;
  const AddEmergencyContactWidget({super.key,  this.index, this.contactList});

  static Future<void> show(BuildContext context, {int? index, ContactList? contactList}) =>
      showLavkooSheet<void>(context, (_) => AddEmergencyContactWidget(index: index, contactList: contactList));

  @override
  State<AddEmergencyContactWidget> createState() => _AddEmergencyContactWidgetState();
}

class _AddEmergencyContactWidgetState extends State<AddEmergencyContactWidget> {
  TextEditingController contactNameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  FocusNode nameFocus = FocusNode();
  FocusNode phoneFocus = FocusNode();

  @override
  void initState() {
    final EmergencyContactController contacts = Provider.of<EmergencyContactController>(context, listen: false);
    contacts.setCountryDialCode(CountryCodeHelper.ofTheShop(context));

    if(widget.contactList != null){
      final String countryCode = CountryCodeHelper.getCountryCode(widget.contactList!.phone!) ?? CountryCodeHelper.ofTheShop(context);
      contacts.setCountryDialCode(countryCode);
      String phoneNumberOnly = CountryCodeHelper.extractPhoneNumber(countryCode, widget.contactList!.phone!);
      contactNameController.text = widget.contactList!.name!;
      phoneController.text = phoneNumberOnly;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final bool isUpdate = widget.contactList != null;

    return Consumer<EmergencyContactController>(builder: (context, contacts, _) {
      return LavkooSheetWidget(
        title: getTranslated(isUpdate ? 'edit_contact' : 'add_contact', context)!,
        actions: [
          CustomButtonWidget(
            btnTxt: getTranslated(isUpdate ? 'update' : 'add', context),
            isLoading: contacts.isLoading,
            onTap: () => _save(contacts),
          ),
        ],
        child: Column(children: [
          LavkooFieldWidget(
            name: getTranslated('contact_name', context)!,
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('contact_name', context),
              focusNode: nameFocus,
              nextNode: phoneFocus,
              textInputType: TextInputType.name,
              controller: contactNameController,
              textInputAction: TextInputAction.next,
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('phone', context)!,
            isRequired: true,
            margin: EdgeInsets.zero,
            child: Row(children: [
              CodePickerWidget(
                onChanged: (CountryCode countryCode) {
                  contacts.setCountryDialCode(countryCode.dialCode);
                },
                initialSelection: contacts.countryDialCode,
                favorite: [CountryCodeHelper.ofTheShop(context)],
                showDropDownButton: true,
                padding: EdgeInsets.zero,
                showFlagMain: true,
                textStyle: robotoMedium.copyWith(fontSize: 14, color: LavkooPalette.of(context).text),
              ),
              Expanded(
                child: CustomTextFieldWidget(
                  isPhoneNumber: true,
                  border: true,
                  hintText: getTranslated('phone', context),
                  focusNode: phoneFocus,
                  textInputType: TextInputType.phone,
                  controller: phoneController,
                  textInputAction: TextInputAction.done,
                ),
              ),
            ]),
          ),
        ]),
      );
    });
  }

  void _save(EmergencyContactController contacts) {
    final String name = contactNameController.text.trim();
    final String phone = phoneController.text.trim();

    if (name.isEmpty) {
      showCustomSnackBarWidget(getTranslated('contact_name_is_required', context), context, isToaster: true);
    } else if (phone.isEmpty) {
      showCustomSnackBarWidget(getTranslated('phone_is_required', context), context);
    } else if (phone.replaceAll(RegExp(r'\D'), '').length < 6) {
      showCustomSnackBarWidget(getTranslated('phone_number_is_not_valid', context), context);
    } else {
      contacts.addNewEmergencyContact(context, name, contacts.countryDialCode! + phone, widget.contactList?.id,
          isUpdate: widget.contactList != null);
    }
  }
}
