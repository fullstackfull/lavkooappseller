import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_state_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/utill/shop_image_rules.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class ShopUpdateScreen extends StatefulWidget {
  const ShopUpdateScreen({super.key});

  @override
  ShopUpdateScreenState createState() => ShopUpdateScreenState();
}

class ShopUpdateScreenState extends State<ShopUpdateScreen> {

  final FocusNode _sNameFocus = FocusNode();
  final FocusNode _cNumberFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final TextEditingController _shopNameController = TextEditingController();
  final TextEditingController _contactNumberController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();



  File? file;
  final picker = ImagePicker();
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey<ScaffoldMessengerState>();

  void _choose() async {
    final pickedFile = await ImageValidationHelper.validateAndPickImage(
        source: ImageSource.gallery,
        context: context
    );

    if (pickedFile != null) {
      setState(() {
        file = File(pickedFile.path);
      });
    }
  }


  Future<void> _updateShop() async {
    String shopName = _shopNameController.text.trim();
    String contactNumber = _contactNumberController.text.trim();
    String address = _addressController.text.trim();

    if(Provider.of<ShopController>(context, listen: false).shopModel?.name == _shopNameController.text
        && Provider.of<ShopController>(context, listen: false).shopModel?.contact == _wholeNumber()
        && Provider.of<ShopController>(context, listen: false).shopModel?.address == _addressController.text && file == null &&
    Provider.of<AuthController>(context, listen: false).shopBanner == null &&
        Provider.of<AuthController>(context, listen: false).secondaryBanner == null &&
        Provider.of<AuthController>(context, listen: false).offerBanner == null) {
      showCustomSnackBarWidget(getTranslated('change_something_to_update', context), context, sanckBarType: SnackBarType.warning);
    }else if (shopName.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_first_name', context), context, sanckBarType: SnackBarType.warning );
    }else if (contactNumber.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_contact_number', context), context, sanckBarType: SnackBarType.warning);
    }else if (contactNumber.replaceAll(RegExp(r'\D'), '').length < 6) {
      showCustomSnackBarWidget(getTranslated('phone_number_is_not_valid', context), context, sanckBarType: SnackBarType.warning);
    }else if (address.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_address', context), context, sanckBarType: SnackBarType.warning);
    }else {
      if(Provider.of<ShopController>(context, listen: false).shopModel?.setupGuideApp != null && Provider.of<ShopController>(context, listen: false).shopModel?.setupGuideApp?['shop_setup'] != 1) {
        Provider.of<ShopController>(context, listen: false).updateTutorialFlow('shop_setup');
        Provider.of<ShopController>(context, listen: false).updateSetupGuideApp('shop_setup', 1);
      }
      ShopModel updateShopModel = Provider.of<ShopController>(context, listen: false).shopModel!;
      updateShopModel.name = _shopNameController.text;
      updateShopModel.contact = _wholeNumber();
      updateShopModel.address = _addressController.text;
      await Provider.of<ShopController>(context, listen: false).updateShopInfo(updateShopModel : updateShopModel, file : file);
    }
  }

  /// The number with the dial code chosen beside it. A number the seller wrote with its own code keeps it.
  String _wholeNumber() {
    final String number = _contactNumberController.text.trim();

    return number.startsWith('+') || number == _numberAsKept
        ? number
        : '${Provider.of<ShopController>(context, listen: false).countryDialCode}$number';
  }

  /// A number kept without a dial code is shown, and stays, as it is until it is changed.
  String? _numberAsKept;

  /// Puts back what the shop has.
  void _fillAsKept() {
    final ShopController shop = Provider.of<ShopController>(context, listen: false);
    final String contact = shop.shopModel?.contact ?? '';
    final String dialCode = contact.startsWith('+') ? CountryCodeHelper.getCountryCode(contact) ?? '' : '';

    shop.setCountryCode(dialCode.isEmpty ? CountryCodeHelper.ofTheShop(context) : dialCode, notify: false);
    _numberAsKept = dialCode.isEmpty ? contact : null;
    _contactNumberController.text = dialCode.isEmpty ? contact : contact.substring(dialCode.length);
    _shopNameController.text = shop.shopModel?.name ?? '';
    _addressController.text = shop.shopModel?.address ?? '';
  }

  void _resetShop() {
    setState(() {
      file = null;
      _fillAsKept();
    });
    Provider.of<AuthController>(context, listen: false).pickImage(false,false, true);
  }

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
    _sNameFocus.dispose();
    _cNumberFocus.dispose();
    _addressFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('edit_shop',context),

      ),
      key: _scaffoldKey,
      body: Consumer<ShopController>(
        builder: (context, shop, child) {
          return Consumer<AuthController>(
            builder: (context, authProvider, _) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ShopStateNoticeWidget(shop: shop.shopModel),
                LavkooGroupWidget(
                  title: getTranslated('basic_info', context)!,
                  child: Column(children: [
                    LavkooFieldWidget(
                      name: getTranslated('shop_name', context)!,
                      isRequired: true,
                      child: CustomTextFieldWidget(
                        border: true,
                        textInputType: TextInputType.name,
                        focusNode: _sNameFocus,
                        nextNode: _cNumberFocus,
                        controller: _shopNameController,
                      ),
                    ),
                    LavkooFieldWidget(
                      name: getTranslated('contact_number', context)!,
                      isRequired: true,
                      child: CustomTextFieldWidget(
                        border: true,
                        focusNode: _cNumberFocus,
                        nextNode: _addressFocus,
                        controller: _contactNumberController,
                        isPhoneNumber: true,
                        countryDialCode: shop.countryDialCode,
                        showCodePicker: true,
                        onCountryChanged: (CountryCode countryCode) {
                          _numberAsKept = null;
                          shop.setCountryCode(countryCode.dialCode!);
                        },
                        isAmount: true,
                      ),
                    ),
                    LavkooFieldWidget(
                      name: getTranslated('address', context)!,
                      isRequired: true,
                      margin: EdgeInsets.zero,
                      child: CustomTextFieldWidget(
                        border: true,
                        maxLine: 1,
                        textInputType: TextInputType.text,
                        focusNode: _addressFocus,
                        controller: _addressController,
                      ),
                    ),
                  ]),
                ),
                LavkooGroupWidget(
                  title: getTranslated('logo_cover', context)!,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(getTranslated('customize_your_business_logo', context)!,
                        style: robotoRegular.copyWith(
                            fontSize: 13, height: 1.5, color: LavkooPalette.of(context).mutedText)),
                    const SizedBox(height: 16),
                    _picture(
                      name: getTranslated('shop_logo', context)!,
                      size: getTranslated(ShopImageRules.inShopUpdate(ShopImageSlot.logo).sizeLabelKey, context) ?? '',
                      ratio: getTranslated(ShopImageRules.inShopUpdate(ShopImageSlot.logo).ratioLabelKey, context) ?? '',
                      address: shop.shopModel?.imageFullUrl?.path,
                      path: file?.path,
                      onPick: _choose,
                      isSquare: true,
                      media: 'vendor_avatar',
                    ),
                    _picture(
                      name: getTranslated('shop_cover', context)!,
                      size: getTranslated(ShopImageRules.inShopUpdate(ShopImageSlot.banner).sizeLabelKey, context) ?? '',
                      ratio: getTranslated(ShopImageRules.inShopUpdate(ShopImageSlot.banner).ratioLabelKey, context) ?? '',
                      address: shop.shopModel?.bannerFullUrl?.path,
                      path: authProvider.shopBanner?.path,
                      onPick: () => authProvider.pickImage(false, false, false),
                    ),
                    if(ShopImageRules.inShopUpdate(ShopImageSlot.secondaryBanner).isAsked)
                      _picture(
                        name: getTranslated('store_secondary_banner', context)!,
                        size: getTranslated(ShopImageRules.inShopUpdate(ShopImageSlot.secondaryBanner).sizeLabelKey, context) ?? '',
                        ratio: ShopImageRules.inShopUpdate(ShopImageSlot.secondaryBanner).ratioLabel!,
                        address: shop.shopModel?.bottomBannerFullUrl?.path,
                        path: authProvider.secondaryBanner?.path,
                        onPick: () => authProvider.pickImage(false, false, false, secondary: true),
                      ),
                    if(ShopImageRules.inShopUpdate(ShopImageSlot.offerBanner).isAsked)
                      _picture(
                        name: getTranslated('offer_banner', context)!,
                        size: getTranslated(ShopImageRules.inShopUpdate(ShopImageSlot.offerBanner).sizeLabelKey, context) ?? '',
                        ratio: ShopImageRules.inShopUpdate(ShopImageSlot.offerBanner).ratioLabel!,
                        address: shop.shopModel?.offerBannerFullUrl?.path,
                        path: authProvider.offerBanner?.path,
                        onPick: () => authProvider.pickImage(false, false, false, offer: true),
                        isRequired: false,
                      ),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Consumer<ShopController>(
        builder: (context, shopProvider, _) => LavkooBottomBarWidget(children: [
          CustomButtonWidget(
            backgroundColor: LavkooPalette.of(context).mutedText,
            btnTxt: getTranslated('reset', context),
            onTap: () => _resetShop(),
          ),
          CustomButtonWidget(
            isLoading: shopProvider.isLoading,
            btnTxt: getTranslated('update_shop', context),
            onTap: () => _updateShop(),
          ),
        ]),
      ),
    );
  }

  Widget _picture({
    required String name,
    required String size,
    required String ratio,
    String media = 'vendor_cover',
    required String? address,
    required String? path,
    required VoidCallback onPick,
    bool isSquare = false,
    bool isRequired = true,
  }) =>
      LavkooFieldWidget(
        name: name,
        isRequired: isRequired,
        media: media,
        note: '$size $ratio',
        child: LavkooPhotoFieldWidget(
          address: address,
          path: path,
          onPick: onPick,
          width: isSquare ? 124 : double.infinity,
          height: 124,
        ),
      );
}
