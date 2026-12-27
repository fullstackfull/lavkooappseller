import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';



class DeliveryManInfoWidget extends StatefulWidget {
  final bool isPassword;
  final DeliveryMan? deliveryMan;
  const DeliveryManInfoWidget({super.key, this.isPassword = false, this.deliveryMan});

  @override
  State<DeliveryManInfoWidget> createState() => _DeliveryManInfoWidgetState();
}

class _DeliveryManInfoWidgetState extends State<DeliveryManInfoWidget> {

  @override
  void initState() {
    super.initState();
    if (!widget.isPassword) {
      final String kept = (widget.deliveryMan?.countryCode ?? '').replaceAll('+', '').trim();
      Provider.of<DeliveryManController>(context, listen: false)
          .setCountryDialCode(kept.isEmpty ? CountryCodeHelper.ofTheShop(context) : '+$kept');
    }
    if(widget.deliveryMan != null && !widget.isPassword) {
      Provider.of<DeliveryManController>(context, listen: false).firstNameController.text = widget.deliveryMan!.fName!;
      Provider.of<DeliveryManController>(context, listen: false).lastNameController.text = widget.deliveryMan!.lName!;
      Provider.of<DeliveryManController>(context, listen: false).emailController.text = widget.deliveryMan!.email!;
      Provider.of<DeliveryManController>(context, listen: false).phoneController.text = widget.deliveryMan!.phone!;
      Provider.of<DeliveryManController>(context, listen: false).addressController.text = widget.deliveryMan!.address ?? '';
      Provider.of<DeliveryManController>(context, listen: false).identityNumber.text = widget.deliveryMan!.identityNumber!;
      Provider.of<DeliveryManController>(context, listen: false).setIdentityType(widget.deliveryMan!.identityType);
    }
    Provider.of<AuthController>(context, listen: false).validPassCheck('', isUpdate: false);
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthController, DeliveryManController>(
      builder: (context, authController, deliveryManController, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        children: widget.isPassword
            ? _account(context, authController, deliveryManController)
            : _person(context, deliveryManController),
      ),
    );
  }

  List<Widget> _person(BuildContext context, DeliveryManController deliveryManController) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DeliveryMan? rider = widget.deliveryMan;
    final List<ImageFullUrl> kept = rider?.identityImageFullUrl ?? <ImageFullUrl>[];

    return [
      LavkooGroupWidget(
        title: getTranslated('who_he_is', context)!,
        child: Column(children: [
          LavkooFaceWidget(
            name: rider?.fName ?? '',
            address: rider?.imageFullUrl?.path,
            path: deliveryManController.profileImage?.path,
            size: 104,
            onPick: () => deliveryManController.pickImage(true, false),
          ),
          const SizedBox(height: 8),
          Text('${getTranslated('profile_image', context)} (1:1)${rider == null ? ' *' : ''}',
              style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
          const MediaGuidanceWidget(of: 'person', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          LavkooFieldWidget(
            name: getTranslated('first_name', context)!,
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('first_name', context),
              focusNode: deliveryManController.firstNameNode,
              nextNode: deliveryManController.lastNameNode,
              textInputType: TextInputType.name,
              controller: deliveryManController.firstNameController,
              textInputAction: TextInputAction.next,
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('last_name', context)!,
            isRequired: true,
            margin: EdgeInsets.zero,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('last_name', context),
              focusNode: deliveryManController.lastNameNode,
              nextNode: deliveryManController.emailNode,
              textInputType: TextInputType.name,
              controller: deliveryManController.lastNameController,
              textInputAction: TextInputAction.next,
            ),
          ),
        ]),
      ),
      LavkooGroupWidget(
        title: getTranslated('how_to_reach_him', context)!,
        child: Column(children: [
          LavkooFieldWidget(
            name: getTranslated('phone', context)!,
            isRequired: true,
            child: Row(children: [
              CodePickerWidget(
                onChanged: (CountryCode countryCode) {
                  deliveryManController.setCountryDialCode(countryCode.dialCode);
                },
                initialSelection: deliveryManController.countryDialCode,
                favorite: [deliveryManController.countryDialCode!],
                showDropDownButton: true,
                padding: EdgeInsets.zero,
                showFlagMain: true,
                textStyle: robotoMedium.copyWith(fontSize: 14, color: palette.text),
              ),
              Expanded(
                child: CustomTextFieldWidget(
                  hintText: getTranslated('enter_phone_number', context),
                  controller: deliveryManController.phoneController,
                  focusNode: deliveryManController.phoneNode,
                  nextNode: deliveryManController.addressNode,
                  isPhoneNumber: true,
                  border: true,
                  textInputAction: TextInputAction.next,
                  textInputType: TextInputType.phone,
                ),
              ),
            ]),
          ),
          LavkooFieldWidget(
            name: getTranslated('email_address', context)!,
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('email_address', context),
              focusNode: deliveryManController.emailNode,
              nextNode: deliveryManController.phoneNode,
              textInputType: TextInputType.emailAddress,
              controller: deliveryManController.emailController,
              textInputAction: TextInputAction.next,
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('address', context)!,
            margin: EdgeInsets.zero,
            child: CustomTextFieldWidget(
              controller: deliveryManController.addressController,
              border: true,
              maxLine: 2,
              hintText: getTranslated('address', context),
              focusNode: deliveryManController.addressNode,
              textInputType: TextInputType.name,
              textInputAction: TextInputAction.done,
            ),
          ),
        ]),
      ),
      LavkooGroupWidget(
        title: getTranslated('his_identity', context)!,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooFieldWidget(
            name: getTranslated('identity_type', context)!,
            note: deliveryManController.identityType == null
                ? getTranslated('select_identity_type', context)
                : null,
            child: LavkooChoicesWidget<String>(
              padding: EdgeInsets.zero,
              choices: <String, String>{
                for (final String type in deliveryManController.identityTypeList) type: _identityName(context, type),
              },
              chosen: deliveryManController.identityTypeList
                  .where((String type) => _isSameIdentity(type, deliveryManController.identityType))
                  .firstOrNull,
              onChosen: (String type) => setState(() => deliveryManController.setIdentityType(type)),
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('identity_number', context)!,
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('identity_number', context),
              focusNode: deliveryManController.identityNumberNode,
              textInputType: TextInputType.name,
              controller: deliveryManController.identityNumber,
              textInputAction: TextInputAction.done,
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('identity_image', context)!,
            isRequired: rider == null,
            margin: EdgeInsets.zero,
            child: Column(children: [
              for (final ImageFullUrl image in kept)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(LavkooShape.button),
                    child: CustomImageWidget(
                        image: '${image.path}', height: 120, width: double.infinity, fit: BoxFit.cover),
                  ),
                ),
              for (final (int index, XFile? image) in deliveryManController.identityImages.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Stack(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(LavkooShape.button),
                      child: Image.file(File(image!.path),
                          height: 120, width: double.infinity, fit: BoxFit.cover),
                    ),
                    PositionedDirectional(
                      top: 4,
                      end: 4,
                      child: IconButton(
                        tooltip: getTranslated('delete', context),
                        style: IconButton.styleFrom(backgroundColor: palette.surface),
                        onPressed: () => deliveryManController.removeImage(index),
                        icon: Icon(Icons.delete_outline_rounded, size: 20, color: palette.error),
                      ),
                    ),
                  ]),
                ),
              LavkooPhotoFieldWidget(
                  height: 104, onPick: () => deliveryManController.pickImage(false, false)),
              const SizedBox(height: 8),
              const MediaGuidanceWidget(of: 'identity_photo'),
            ]),
          ),
        ]),
      ),
    ];
  }

  List<Widget> _account(
      BuildContext context, AuthController authController, DeliveryManController deliveryManController) {
    return [
      LavkooGroupWidget(
        title: getTranslated('sign_in_of_his_app', context)!,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooFactWidget(
            name: getTranslated('he_signs_in_with_this_phone', context)!,
            valueWidget: Text(
              '${deliveryManController.countryDialCode} ${deliveryManController.phoneController.text}',
              textDirection: TextDirection.ltr,
              style: robotoBold.copyWith(fontSize: 15, color: LavkooPalette.of(context).text),
            ),
          ),
          const SizedBox(height: 16),
          LavkooFieldWidget(
            name: getTranslated('password', context)!,
            isRequired: widget.deliveryMan == null,
            note: widget.deliveryMan == null ? null : getTranslated('leave_password_empty_to_keep_it', context),
            child: CustomPasswordTextFieldWidget(
              border: true,
              hintTxt: getTranslated('password', context),
              textInputAction: TextInputAction.next,
              focusNode: deliveryManController.passwordNode,
              nextNode: deliveryManController.confirmPasswordNode,
              controller: deliveryManController.passwordController,
              onChanged: (value) {
                final bool isTyped = value != null && value.isNotEmpty;
                if (isTyped != authController.showPassView) authController.showHidePass();
                if (isTyped) authController.validPassCheck(value);
              },
            ),
          ),
          if (authController.showPassView)
            const Padding(padding: EdgeInsets.only(bottom: 16), child: PassView()),
          LavkooFieldWidget(
            name: getTranslated('confirm_password', context)!,
            isRequired: widget.deliveryMan == null,
            margin: EdgeInsets.zero,
            child: CustomPasswordTextFieldWidget(
              border: true,
              hintTxt: getTranslated('confirm_password', context),
              textInputAction: TextInputAction.done,
              focusNode: deliveryManController.confirmPasswordNode,
              controller: deliveryManController.confirmPasswordController,
            ),
          ),
        ]),
      ),
    ];
  }

  static bool _isSameIdentity(String type, String? given) =>
      given != null && type.toLowerCase().replaceAll(' ', '_') == given.toLowerCase().replaceAll(' ', '_');

  /// The names the server knows are English; the seller reads them in his own words.
  static String _identityName(BuildContext context, String type) =>
      getTranslated(
          switch (type) {
            'Passport' => 'passport',
            'Driving Licence' => 'driving_license',
            'Nid' => 'nid',
            _ => 'company_id',
          },
          context) ??
      type;
}
