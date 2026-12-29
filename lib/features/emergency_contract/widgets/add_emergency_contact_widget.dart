import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/models/emergency_contact_model.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Writes down a number for an emergency, or changes one.
class AddEmergencyContactWidget extends StatefulWidget {
  const AddEmergencyContactWidget({super.key, this.index, this.contactList});

  final ContactList? contactList;
  final int? index;

  static Future<void> show(BuildContext context,
          {int? index, ContactList? contactList}) =>
      showLavkooSheet<void>(
          context,
          (_) => AddEmergencyContactWidget(
              index: index, contactList: contactList));

  @override
  State<AddEmergencyContactWidget> createState() =>
      _AddEmergencyContactWidgetState();
}

class _AddEmergencyContactWidgetState extends State<AddEmergencyContactWidget> {
  final TextEditingController contactNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final FocusNode nameFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();
  late final EmergencyContactController _contacts =
      context.read<EmergencyContactController>();
  String? _faultOfTheName;
  String? _faultOfThePhone;

  @override
  void initState() {
    super.initState();
    final String ofTheShop = CountryCodeHelper.ofTheShop(context);
    final ContactList? contact = widget.contactList;
    final String code = contact == null
        ? ofTheShop
        : CountryCodeHelper.getCountryCode(contact.phone!) ?? ofTheShop;
    _contacts.setCountryDialCode(code);
    if (contact != null) {
      contactNameController.text = contact.name!;
      phoneController.text =
          CountryCodeHelper.extractPhoneNumber(code, contact.phone!);
    }
  }

  @override
  void dispose() {
    contactNameController.dispose();
    phoneController.dispose();
    nameFocus.dispose();
    phoneFocus.dispose();
    super.dispose();
  }

  void _save() {
    final String name = contactNameController.text.trim();
    final String phone = phoneController.text.trim();
    setState(() {
      _faultOfTheName = name.isEmpty
          ? getTranslated('contact_name_is_required', context)
          : null;
      _faultOfThePhone = phone.isEmpty
          ? getTranslated('phone_is_required', context)
          : phone.replaceAll(RegExp(r'\D'), '').length < 6
              ? getTranslated('phone_number_is_not_valid', context)
              : null;
    });
    if (_faultOfTheName != null || _faultOfThePhone != null) return;

    _contacts.addNewEmergencyContact(context, name,
        _contacts.countryDialCode! + phone, widget.contactList?.id,
        isUpdate: widget.contactList != null);
  }

  @override
  Widget build(BuildContext context) {
    final EmergencyContactController contacts =
        context.watch<EmergencyContactController>();
    final bool isUpdate = widget.contactList != null;

    return LavkooSheetWidget(
      title: getTranslated(isUpdate ? 'edit_contact' : 'add_contact', context)!,
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated(isUpdate ? 'update' : 'add', context)!,
          isBusy: contacts.isLoading,
          onPressed: _save,
        ),
      ],
      child: Column(children: <Widget>[
        LavkooFieldWidget(
          name: getTranslated('contact_name', context)!,
          isRequired: true,
          fault: _faultOfTheName,
          child: CustomTextFieldWidget(
            border: true,
            hintText: getTranslated('contact_name', context),
            focusNode: nameFocus,
            nextNode: phoneFocus,
            textInputType: TextInputType.name,
            controller: contactNameController,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => _faultOfTheName = null),
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('phone', context)!,
          isRequired: true,
          fault: _faultOfThePhone,
          margin: EdgeInsets.zero,
          child: Row(children: <Widget>[
            CodePickerWidget(
              onChanged: (CountryCode country) =>
                  contacts.setCountryDialCode(country.dialCode),
              initialSelection: contacts.countryDialCode,
              favorite: <String>[CountryCodeHelper.ofTheShop(context)],
              showDropDownButton: true,
              padding: EdgeInsets.zero,
              showFlagMain: true,
              textStyle: LavkooType.label.copyWith(
                  fontSize: 14, color: LavkooPalette.of(context).text),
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
                onChanged: (_) => setState(() => _faultOfThePhone = null),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
