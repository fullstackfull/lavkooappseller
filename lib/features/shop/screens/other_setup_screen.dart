import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';
import '../../product_details/widgets/product_details_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class OtherSetupScreen extends StatefulWidget {
  const OtherSetupScreen({super.key});

  @override
  State<OtherSetupScreen> createState() => _OtherSetupScreenState();
}

class _OtherSetupScreenState extends State<OtherSetupScreen> {
  SplashController splashController = Provider.of<SplashController>(Get.context!, listen: false);
  ProfileController profileController = Provider.of<ProfileController>(Get.context!, listen: false);
  ShopController shopController = Provider.of<ShopController>(Get.context!, listen: false);

  final TextEditingController _minimumOrderAmountController = TextEditingController();
  final TextEditingController _freeDeliveryOverAmountController = TextEditingController();
  final TextEditingController _reOrderLevelController = TextEditingController();

  final TextEditingController _tinNumberController = TextEditingController();


  final FocusNode _minimumOrderAmountFocus = FocusNode();
  final FocusNode _freeDeliveryOverAmountFocus = FocusNode();
  final FocusNode _reOrderLevelFocus = FocusNode();

  bool freeDeliveryOn = false;

  @override
  void initState() {
    setInitialData();
    super.initState();
  }


  void setInitialData () {
    if(splashController.configModel?.minimumOrderAmountStatus == 1 && splashController.configModel?.minimumOrderAmountStatusBySeller ==1) {
      _minimumOrderAmountController.text = profileController.userInfoModel?.minimumOrderAmount?.toString() ?? '';
    }

    if(splashController.configModel?.freeDeliveryStatus == 1 && splashController.configModel?.freeDeliveryResponsibility == 'seller') {
      freeDeliveryOn =  profileController.userInfoModel?.freeOverDeliveryAmountStatus  == 1 ? true : false;
      _freeDeliveryOverAmountController.text = profileController.userInfoModel?.freeOverDeliveryAmount?.toString() ?? '';
    }

    if(shopController.shopModel?.taxIdentificationNumber != null) {
      _tinNumberController.text = shopController.shopModel?.taxIdentificationNumber ?? '';
    }

    if(shopController.shopModel?.tinExpireDate != null) {
      shopController.setExpireDate(DateTime.tryParse(shopController.shopModel?.tinExpireDate ?? ''));
    }

    if(shopController.shopModel?.reorderLevel != null) {
      _reOrderLevelController.text = shopController.shopModel?.reorderLevel.toString() ?? '';
    }
  }



  @override
  Widget build(BuildContext context) {
    final bool asksForAMinimum = splashController.configModel?.minimumOrderAmountStatus == 1 && splashController.configModel?.minimumOrderAmountStatusBySeller ==1;
    final bool asksForFreeDelivery = splashController.configModel?.freeDeliveryStatus == 1 && splashController.configModel?.freeDeliveryResponsibility == 'seller';
    final String symbol = Provider.of<SplashController>(context, listen: false).myCurrency?.symbol ?? '';

    return Consumer<ShopController>(
      builder: (context, shopController, child) => Scaffold(
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
          LavkooGroupWidget(
            title: getTranslated('order_setup', context)!,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated('here_you_can_configure_the_settings', context)!,
                  style: robotoRegular.copyWith(
                      fontSize: 13, height: 1.5, color: LavkooPalette.of(context).mutedText)),
              const SizedBox(height: 16),
              if (asksForAMinimum)
                LavkooFieldWidget(
                  name: '${getTranslated('minimum_order_amount', context)} ($symbol)',
                  isRequired: true,
                  child: CustomTextFieldWidget(
                    border: true,
                    textInputType: TextInputType.number,
                    focusNode: _minimumOrderAmountFocus,
                    nextNode: _freeDeliveryOverAmountFocus,
                    controller: _minimumOrderAmountController,
                  ),
                ),
              if (asksForFreeDelivery)
                LavkooFieldWidget(
                  name: '${getTranslated('free_delivery_over_amount', context)} ($symbol)',
                  isRequired: true,
                  trailing: Switch(
                    value: freeDeliveryOn,
                    onChanged: (value) => setState(() => freeDeliveryOn = value),
                  ),
                  child: CustomTextFieldWidget(
                    idDate: !freeDeliveryOn,
                    border: true,
                    textInputType: TextInputType.number,
                    focusNode: _freeDeliveryOverAmountFocus,
                    nextNode: _reOrderLevelFocus,
                    controller: _freeDeliveryOverAmountController,
                  ),
                ),
              LavkooFieldWidget(
                name: getTranslated('re_order_level', context)!,
                note: getTranslated('re_order_level_note', context),
                isRequired: true,
                margin: EdgeInsets.zero,
                child: CustomTextFieldWidget(
                  border: true,
                  textInputType: TextInputType.number,
                  focusNode: _reOrderLevelFocus,
                  controller: _reOrderLevelController,
                ),
              ),
            ]),
          ),
          LavkooGroupWidget(
            title: getTranslated('business_tin', context)!,
            child: Column(children: [
              LavkooFieldWidget(
                name: getTranslated('taxpayer_identification_number', context)!,
                child: CustomTextFieldWidget(
                  border: true,
                  textInputType: TextInputType.name,
                  controller: _tinNumberController,
                ),
              ),
              LavkooFieldWidget(
                name: getTranslated('expire_date', context)!,
                child: LavkooPickWidget(
                  hint: getTranslated('select_date', context)!,
                  value: DayNames.day(context, shopController.tinExpireDate),
                  onTap: () => shopController.pickTinExpireDate(context),
                ),
              ),
              LavkooFieldWidget(
                name: getTranslated('tin_certificate', context)!,
                media: 'vendor_document',
                note: getTranslated('tin_file_size', context),
                margin: EdgeInsets.zero,
                child: _certificate(context, shopController),
              ),
            ]),
          ),
        ]),
        bottomNavigationBar: LavkooBottomBarWidget(children: [
          CustomButtonWidget(
            backgroundColor: LavkooPalette.of(context).mutedText,
            btnTxt: getTranslated('reset', context),
            onTap: () => setState(setInitialData),
          ),
          CustomButtonWidget(
            isLoading: shopController.isLoading,
            btnTxt: getTranslated('save', context),
            onTap: () => _save(context, shopController),
          ),
        ]),
      ),
    );
  }

  /// The file just picked, else the one the server keeps, which can be looked at and downloaded.
  Widget _certificate(BuildContext context, ShopController shopController) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String kept = shopController.shopModel?.tinCertificateFullUrl?.path ?? '';
    final String keptName = shopController.shopModel?.tinCertificateFullUrl?.key ?? '';
    final bool isPicked = shopController.tinCertificateFile != null;

    return LavkooPickWidget(
      icon: Icons.upload_file_rounded,
      hint: getTranslated('upload_file', context)!,
      value: isPicked ? shopController.tinCertificateFile!.name : keptName,
      onTap: () => shopController.pickTinCertificateFile(),
      trailing: isPicked
          ? LavkooIconButtonWidget(
              icon: Icons.close_rounded,
              label: getTranslated('delete', context)!,
              color: palette.error,
              isBusy: shopController.isLoading,
              onTap: () => shopController.removeTinCertificateFile(),
            )
          : kept.isEmpty
              ? null
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  LavkooIconButtonWidget(
                    icon: Icons.visibility_outlined,
                    label: getTranslated('view', context)!,
                    onTap: () => showPreview(kept, '', keptName, context),
                  ),
                  LavkooIconButtonWidget(
                    icon: Icons.download_rounded,
                    label: getTranslated('download', context)!,
                    isBusy: shopController.isDownloadLoading,
                    onTap: () => shopController.previewDownload(url: kept, fileName: keptName),
                  ),
                ]),
    );
  }

  void _save(BuildContext context, ShopController shopProvider) {
    FocusScope.of(context).unfocus();
    if(freeDeliveryOn && _freeDeliveryOverAmountController.text.isEmpty) {
      showCustomSnackBarWidget(getTranslated('free_delivery_over_amount_is_empty', context), sanckBarType: SnackBarType.warning, context, isError: false);
    } else if(_reOrderLevelController.text.trim().isEmpty) {
      showCustomSnackBarWidget(getTranslated('reorder_level_is_empty', context), sanckBarType: SnackBarType.warning, context, isError: false);
    } else {
      if(Provider.of<ShopController>(context, listen: false).shopModel?.setupGuideApp != null && Provider.of<ShopController>(context, listen: false).shopModel?.setupGuideApp?['order_setup'] != 1) {
        Provider.of<ShopController>(context, listen: false).updateTutorialFlow('order_setup');
        Provider.of<ShopController>(context, listen: false).updateSetupGuideApp('order_setup', 1);
      }
      shopProvider.updateShopInfo(
        freeDeliveryOverAmount: _freeDeliveryOverAmountController.text.trim(),
        freeDeliveryStatus: freeDeliveryOn? "1" : "0",
        minimumOrderAmount: _minimumOrderAmountController.text.trim(),
        taxIdentificationNumber: _tinNumberController.text,
        tinExpireDate: shopController.tinExpireDate.toString(),
        tinCertificate: shopController.tinCertificateFile,
        stockLimit: _reOrderLevelController.text
      );
    }
  }
}
