import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/faults_of_a_rider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_badge_widget.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One step of the form of a delivery man under his badge: who he is, or how he signs in.
class DeliveryManInfoWidget extends StatefulWidget {
  const DeliveryManInfoWidget(
      {super.key,
      this.isPassword = false,
      this.deliveryMan,
      required this.faults,
      required this.places,
      required this.onTyped});

  final bool isPassword;
  final DeliveryMan? deliveryMan;

  /// What is wrong, as the key of its words.
  final Map<RiderField, String> faults;

  /// Where each field stands, so that the page can lead to it.
  final Map<RiderField, GlobalKey> places;
  final ValueChanged<RiderField> onTyped;

  @override
  State<DeliveryManInfoWidget> createState() => _DeliveryManInfoWidgetState();
}

class _DeliveryManInfoWidgetState extends State<DeliveryManInfoWidget> {
  late final DeliveryManController _riders =
      context.read<DeliveryManController>();

  @override
  void initState() {
    super.initState();
    context.read<AuthController>().validPassCheck('', isUpdate: false);
    if (widget.isPassword) return;

    final String kept =
        (widget.deliveryMan?.countryCode ?? '').replaceAll('+', '').trim();
    _riders.setCountryDialCode(
        kept.isEmpty ? CountryCodeHelper.ofTheShop(context) : '+$kept');
    if (widget.deliveryMan != null) {
      _riders.setIdentityType(widget.deliveryMan!.identityType);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();

    // Everything is built at once, so that the page can lead to any field of it.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KeyedSubtree(
            key: widget.isPassword ? null : widget.places[RiderField.picture],
            child: RiderBadgeWidget(riders: riders, rider: widget.deliveryMan),
          ),
          if (widget.isPassword)
            ..._signIn(context, riders)
          else
            ..._person(context, riders),
        ],
      ),
    );
  }

  /// A field under its name with what is wrong of it.
  Widget _field(RiderField field, String name, Widget child,
          {bool isRequired = true, String? note, bool isLast = false}) =>
      LavkooFieldWidget(
        key: widget.places[field],
        name: getTranslated(name, context)!,
        isRequired: isRequired,
        note: note,
        fault: _faultOf(field),
        margin: EdgeInsets.only(bottom: isLast ? 0 : 18),
        child: child,
      );

  String? _faultOf(RiderField field) => widget.faults.containsKey(field)
      ? getTranslated(widget.faults[field], context)
      : null;

  Widget _words(RiderField? field, String name, TextEditingController kept,
          FocusNode node,
          {FocusNode? next,
          TextInputType type = TextInputType.name,
          int? lines,
          bool isPhone = false}) =>
      CustomTextFieldWidget(
        border: true,
        hintText: getTranslated(name, context),
        controller: kept,
        focusNode: node,
        nextNode: next,
        textInputType: type,
        maxLine: lines,
        isPhoneNumber: isPhone,
        textInputAction:
            next == null ? TextInputAction.done : TextInputAction.next,
        onChanged: field == null ? null : (_) => widget.onTyped(field),
      );

  List<Widget> _person(BuildContext context, DeliveryManController riders) =>
      <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (_faultOf(RiderField.picture) case final String fault)
                Text(fault,
                    style: LavkooType.note
                        .copyWith(color: LavkooPalette.of(context).error)),
              const MediaGuidanceWidget(of: 'person'),
            ],
          ),
        ),
        _heading(context, 'who_he_is'),
        LavkooTwoInARowWidget(children: <Widget>[
          _field(
              RiderField.firstName,
              'first_name',
              _words(RiderField.firstName, 'first_name',
                  riders.firstNameController, riders.firstNameNode,
                  next: riders.lastNameNode)),
          _field(
              RiderField.lastName,
              'last_name',
              _words(RiderField.lastName, 'last_name',
                  riders.lastNameController, riders.lastNameNode,
                  next: riders.phoneNode)),
        ]),
        _field(RiderField.phone, 'phone', _phone(context, riders)),
        _field(
            RiderField.email,
            'email_address',
            _words(RiderField.email, 'email_address', riders.emailController,
                riders.emailNode,
                next: riders.addressNode, type: TextInputType.emailAddress)),
        LavkooFieldWidget(
          name: getTranslated('address', context)!,
          child: _words(null, 'address', riders.addressController,
              riders.addressNode,
              next: riders.identityNumberNode,
              type: TextInputType.streetAddress,
              lines: 2),
        ),
        _heading(context, 'his_identity'),
        _field(RiderField.identityType, 'identity_type',
            _identityKinds(context, riders)),
        _field(
            RiderField.identityNumber,
            'identity_number',
            _words(RiderField.identityNumber, 'identity_number',
                riders.identityNumber, riders.identityNumberNode)),
        _field(RiderField.identityPicture, 'identity_image',
            _identityPictures(context, riders),
            isRequired: widget.deliveryMan == null, isLast: true),
      ];

  Widget _heading(BuildContext context, String name) =>
      LavkooSectionTitleWidget(
          title: getTranslated(name, context)!,
          padding: const EdgeInsets.fromLTRB(4, 26, 4, 14));

  Widget _phone(BuildContext context, DeliveryManController riders) =>
      Row(children: <Widget>[
        CodePickerWidget(
          onChanged: (CountryCode country) =>
              setState(() => riders.setCountryDialCode(country.dialCode)),
          initialSelection: riders.countryDialCode,
          favorite: <String>[riders.countryDialCode!],
          showDropDownButton: true,
          padding: EdgeInsets.zero,
          showFlagMain: true,
          textStyle: LavkooType.label
              .copyWith(fontSize: 14, color: LavkooPalette.of(context).text),
        ),
        Expanded(
          child: _words(RiderField.phone, 'enter_phone_number',
              riders.phoneController, riders.phoneNode,
              next: riders.emailNode,
              type: TextInputType.phone,
              isPhone: true),
        ),
      ]);

  Widget _identityKinds(BuildContext context, DeliveryManController riders) =>
      LavkooChoicesWidget<String>(
        padding: EdgeInsets.zero,
        choices: <String, String>{
          for (final String type in riders.identityTypeList)
            type: identityName(context, type),
        },
        chosen: riders.identityTypeList
            .where((String type) => isSameIdentity(type, riders.identityType))
            .firstOrNull,
        onChosen: (String type) {
          setState(() => riders.setIdentityType(type));
          widget.onTyped(RiderField.identityType);
        },
      );

  Widget _identityPictures(
          BuildContext context, DeliveryManController riders) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: <Widget>[
          LavkooTwoInARowWidget(children: <Widget>[
            for (final ImageFullUrl kept
                in widget.deliveryMan?.identityImageFullUrl ??
                    <ImageFullUrl>[])
              LavkooPhotoWidget(
                url: '${kept.path}',
                height: 108,
                width: double.infinity,
                corners: BorderRadius.circular(LavkooShape.button),
              ),
            for (final (int at, XFile? taken) in riders.identityImages.indexed)
              LavkooPhotoFieldWidget(
                height: 108,
                path: taken!.path,
                onPick: () => riders.pickImage(false, false),
                onRemove: () => riders.removeImage(at),
              ),
            LavkooPhotoFieldWidget(
              height: 108,
              onPick: () {
                riders.pickImage(false, false);
                widget.onTyped(RiderField.identityPicture);
              },
            ),
          ]),
          const MediaGuidanceWidget(of: 'identity_photo'),
        ],
      );

  List<Widget> _signIn(BuildContext context, DeliveryManController riders) {
    final AuthController auth = context.watch<AuthController>();
    final bool isNew = widget.deliveryMan == null;

    return <Widget>[
      _heading(context, 'sign_in_of_his_app'),
      Text(getTranslated('he_signs_in_with_this_phone', context)!,
          style: LavkooType.note
              .copyWith(color: LavkooPalette.of(context).secondText)),
      const SizedBox(height: 4),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text('${riders.countryDialCode} ${riders.phoneController.text}',
            textDirection: TextDirection.ltr,
            style: LavkooType.figure(22,
                weight: 400, color: LavkooPalette.of(context).text)),
      ),
      const SizedBox(height: 22),
      _field(
        RiderField.password,
        'password',
        CustomPasswordTextFieldWidget(
          border: true,
          hintTxt: getTranslated('password', context),
          textInputAction: TextInputAction.next,
          focusNode: riders.passwordNode,
          nextNode: riders.confirmPasswordNode,
          controller: riders.passwordController,
          onChanged: (String? value) {
            final bool isTyped = value != null && value.isNotEmpty;
            if (isTyped != auth.showPassView) auth.showHidePass();
            if (isTyped) auth.validPassCheck(value);
            widget.onTyped(RiderField.password);
          },
        ),
        isRequired: isNew,
        note: isNew
            ? null
            : getTranslated('leave_password_empty_to_keep_it', context),
      ),
      LavkooGrowWidget(
        child: auth.showPassView
            ? const Padding(
                padding: EdgeInsets.only(bottom: 18), child: PassView())
            : const SizedBox(width: double.infinity),
      ),
      _field(
        RiderField.confirmedPassword,
        'confirm_password',
        CustomPasswordTextFieldWidget(
          border: true,
          hintTxt: getTranslated('confirm_password', context),
          textInputAction: TextInputAction.done,
          focusNode: riders.confirmPasswordNode,
          controller: riders.confirmPasswordController,
          onChanged: (_) => widget.onTyped(RiderField.confirmedPassword),
        ),
        isRequired: isNew,
        isLast: true,
      ),
    ];
  }
}
