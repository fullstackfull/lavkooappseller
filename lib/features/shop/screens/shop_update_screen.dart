import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/door_of_the_shop.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_front_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_state_notice_widget.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/shop_image_rules.dart';

/// The front of the shop, changed where it hangs: the window and the mark take a new picture by a touch,
/// and the name over them follows what is typed.
class ShopUpdateScreen extends StatefulWidget {
  const ShopUpdateScreen({super.key});

  @override
  ShopUpdateScreenState createState() => ShopUpdateScreenState();
}

class ShopUpdateScreenState extends State<ShopUpdateScreen> {
  static const int _fewestDigits = 6;

  final FocusNode _cNumberFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  File? _logo;
  bool _isToldOff = false;

  /// A number kept without a dial code is shown, and stays, as it is until it is changed.
  String? _numberAsKept;

  @override
  void initState() {
    super.initState();
    _fillAsKept();
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _contactNumberController.dispose();
    _addressController.dispose();
    _cNumberFocus.dispose();
    _addressFocus.dispose();
    super.dispose();
  }

  void _fillAsKept() {
    final ShopController shops = context.read<ShopController>();
    final String contact = shops.shopModel?.contact ?? '';
    final String dialCode = contact.startsWith('+')
        ? CountryCodeHelper.getCountryCode(contact) ?? ''
        : '';

    shops.setCountryCode(
        dialCode.isEmpty ? CountryCodeHelper.ofTheShop(context) : dialCode,
        notify: false);
    _numberAsKept = dialCode.isEmpty ? contact : null;
    _contactNumberController.text =
        dialCode.isEmpty ? contact : contact.substring(dialCode.length);
    _shopNameController.text = shops.shopModel?.name ?? '';
    _addressController.text = shops.shopModel?.address ?? '';
    _isToldOff = false;
  }

  void _resetShop() {
    setState(() {
      _logo = null;
      _fillAsKept();
    });
    context.read<AuthController>().pickImage(false, false, true);
  }

  Future<void> _chooseLogo() async {
    final XFile? picked = await ImageValidationHelper.validateAndPickImage(
        source: ImageSource.gallery, context: context);
    if (picked != null && mounted) setState(() => _logo = File(picked.path));
  }

  /// The number with the dial code chosen beside it. A number the seller wrote with its own code keeps it.
  String _wholeNumber() {
    final String number = _contactNumberController.text.trim();

    return number.startsWith('+') || number == _numberAsKept
        ? number
        : '${context.read<ShopController>().countryDialCode}$number';
  }

  String? _faultOfTheName() =>
      _shopNameController.text.trim().isEmpty ? 'shop_name_is_required' : null;

  String? _faultOfTheNumber() {
    final String number = _contactNumberController.text.trim();
    if (number.isEmpty) return 'enter_contact_number';

    return number.replaceAll(RegExp(r'\D'), '').length < _fewestDigits
        ? 'phone_number_is_not_valid'
        : null;
  }

  String? _faultOfTheAddress() =>
      _addressController.text.trim().isEmpty ? 'enter_address' : null;

  bool _isAsKept(ShopModel? kept, AuthController pictures) =>
      kept?.name == _shopNameController.text &&
      kept?.contact == _wholeNumber() &&
      kept?.address == _addressController.text &&
      _logo == null &&
      pictures.shopBanner == null &&
      pictures.secondaryBanner == null &&
      pictures.offerBanner == null;

  Future<void> _updateShop() async {
    final ShopController shops = context.read<ShopController>();
    final AuthController pictures = context.read<AuthController>();
    final ShopModel? kept = shops.shopModel;

    if (_isAsKept(kept, pictures)) {
      showCustomSnackBarWidget(
          getTranslated('change_something_to_update', context), context,
          sanckBarType: SnackBarType.warning);
      return;
    }
    final bool isFaulty =
        (_faultOfTheName() ?? _faultOfTheNumber() ?? _faultOfTheAddress()) !=
            null;
    setState(() => _isToldOff = isFaulty);
    if (isFaulty) return;

    if (kept?.setupGuideApp != null && kept?.setupGuideApp?['shop_setup'] != 1) {
      shops
        ..updateTutorialFlow('shop_setup')
        ..updateSetupGuideApp('shop_setup', 1);
    }
    final bool isTaken = await shops.updateShopInfo(
      updateShopModel: ShopModel(
        name: _shopNameController.text,
        contact: _wholeNumber(),
        address: _addressController.text,
        taxIdentificationNumber: kept?.taxIdentificationNumber,
        tinExpireDate: kept?.tinExpireDate,
      ),
      file: _logo,
    );
    if (isTaken && mounted) _resetShop();
  }

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();
    final AuthController pictures = context.watch<AuthController>();
    final ShopModel? shop = shops.shopModel;

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('edit_shop', context)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          ListenableBuilder(
            listenable: _shopNameController,
            builder: (BuildContext context, _) => ShopFrontWidget(
              name: _shopNameController.text,
              door: shop?.doorAt(DateTime.now()) ?? ShopDoor.open,
              cover: ShopPicture(
                  address: shop?.bannerFullUrl?.path,
                  path: pictures.shopBanner?.path),
              mark: ShopPicture(
                  address: shop?.imageFullUrl?.path, path: _logo?.path),
              onCover: () => pictures.pickImage(false, false, false),
              onMark: _chooseLogo,
            ),
          ),
          const SizedBox(height: 14),
          if (shop != null) ShopStateNoticeWidget(shop: shop),
          _sizes(context),
          const SizedBox(height: 22),
          ..._words(context, shops),
          ..._banners(context, shop, pictures),
        ],
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        OutlinedButton(
            onPressed: _resetShop,
            child: Text(getTranslated('reset', context)!)),
        CustomButtonWidget(
          isLoading: shops.isLoading,
          btnTxt: getTranslated('update_shop', context),
          onTap: _updateShop,
        ),
      ]),
    );
  }

  String? _said(String? fault) =>
      _isToldOff && fault != null ? getTranslated(fault, context) : null;

  /// What a picture of the front may be, for the two that are changed in their place.
  Widget _sizes(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: <Widget>[
          LavkooSectionTitleWidget(
              title: getTranslated('logo_cover', context)!,
              note: getTranslated('customize_your_business_logo', context),
              padding: const EdgeInsets.symmetric(horizontal: 4)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: <Widget>[
                _size(context,
                    name: getTranslated('shop_logo', context)!,
                    media: 'vendor_avatar',
                    size: ShopImageRules.inShopUpdate(ShopImageSlot.logo).sizeLabelKey,
                    ratio: ShopImageRules.inShopUpdate(ShopImageSlot.logo).ratioLabelKey),
                _size(context,
                    name: getTranslated('shop_cover', context)!,
                    media: 'vendor_cover',
                    size: ShopImageRules.inShopUpdate(ShopImageSlot.banner).sizeLabelKey,
                    ratio: ShopImageRules.inShopUpdate(ShopImageSlot.banner).ratioLabelKey),
              ],
            ),
          ),
        ],
      );

  Widget _size(BuildContext context,
          {required String name,
          required String media,
          required String size,
          required String? ratio}) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(name,
                style: LavkooType.label
                    .copyWith(color: LavkooPalette.of(context).text)),
            MediaGuidanceWidget(of: media, otherwise: _fits(size, ratio)),
          ],
        ),
      );

  List<Widget> _words(BuildContext context, ShopController shops) => <Widget>[
        LavkooFieldWidget(
          name: getTranslated('shop_name', context)!,
          fault: _said(_faultOfTheName()),
          isRequired: true,
          child: CustomTextFieldWidget(
            border: true,
            textInputType: TextInputType.name,
            nextNode: _cNumberFocus,
            controller: _shopNameController,
            onChanged: _typed,
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('contact_number', context)!,
          fault: _said(_faultOfTheNumber()),
          isRequired: true,
          child: CustomTextFieldWidget(
            border: true,
            focusNode: _cNumberFocus,
            nextNode: _addressFocus,
            controller: _contactNumberController,
            isPhoneNumber: true,
            countryDialCode: shops.countryDialCode,
            showCodePicker: true,
            onCountryChanged: (CountryCode code) {
              _numberAsKept = null;
              shops.setCountryCode(code.dialCode!);
            },
            isAmount: true,
            onChanged: _typed,
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('address', context)!,
          fault: _said(_faultOfTheAddress()),
          isRequired: true,
          child: CustomTextFieldWidget(
            border: true,
            maxLine: 2,
            textInputType: TextInputType.text,
            focusNode: _addressFocus,
            controller: _addressController,
            onChanged: _typed,
          ),
        ),
      ];

  void _typed(String _) {
    if (_isToldOff) setState(() {});
  }

  /// The size and the shape of a picture, in the words of the reader.
  String _fits(String size, String? ratio) =>
      '${getTranslated(size, context) ?? ''} '
      '${getTranslated(ratio, context) ?? ratio ?? ''}';

  Widget _banner(
    BuildContext context, {
    required String name,
    required String fits,
    required String? address,
    required String? path,
    required VoidCallback onPick,
    bool isRequired = false,
  }) =>
      LavkooFieldWidget(
        name: getTranslated(name, context)!,
        isRequired: isRequired,
        media: 'vendor_cover',
        note: fits,
        child: LavkooPhotoFieldWidget(
            address: address,
            path: path,
            onPick: onPick,
            width: double.infinity,
            height: 124),
      );

  /// The banners inside the shop, where the platform asks for them.
  List<Widget> _banners(
          BuildContext context, ShopModel? shop, AuthController pictures) =>
      <Widget>[
        if(ShopImageRules.inShopUpdate(ShopImageSlot.secondaryBanner).isAsked)
          _banner(
            context,
            name: 'store_secondary_banner',
            fits: _fits(ShopImageRules.inShopUpdate(ShopImageSlot.secondaryBanner).sizeLabelKey,
                ShopImageRules.inShopUpdate(ShopImageSlot.secondaryBanner).ratioLabel!),
            address: shop?.bottomBannerFullUrl?.path,
            path: pictures.secondaryBanner?.path,
            isRequired: true,
            onPick: () =>
                pictures.pickImage(false, false, false, secondary: true),
          ),
        if(ShopImageRules.inShopUpdate(ShopImageSlot.offerBanner).isAsked)
          _banner(
            context,
            name: 'offer_banner',
            fits: _fits(ShopImageRules.inShopUpdate(ShopImageSlot.offerBanner).sizeLabelKey,
                ShopImageRules.inShopUpdate(ShopImageSlot.offerBanner).ratioLabel!),
            address: shop?.offerBannerFullUrl?.path,
            path: pictures.offerBanner?.path,
            onPick: () => pictures.pickImage(false, false, false, offer: true),
          ),
      ];
}
