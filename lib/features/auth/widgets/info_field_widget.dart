import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/utill/shop_image_rules.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';



class InfoFieldVIewWidget extends StatefulWidget {
  final bool isShopInfo;
  const InfoFieldVIewWidget({super.key, this.isShopInfo = false});

  @override
  State<InfoFieldVIewWidget> createState() => _InfoFieldVIewWidgetState();
}

class _InfoFieldVIewWidgetState extends State<InfoFieldVIewWidget> {
  String? _countryDialCode = "+880";
  String currency = '',  country = '', selectedTimeZone = '';

  @override
  void initState() {
    super.initState();

    final authController = Provider.of<AuthController>(context, listen: false);

      _countryDialCode = CountryCode.fromCountryCode(Provider.of<SplashController>(context, listen: false).configModel!.countryCode!).dialCode;
      if (authController.countryDialCode != _countryDialCode) {
        _countryDialCode = authController.countryDialCode;
      }

    authController.validPassCheck(authController.passwordController.text, isUpdate: false);
    if(authController.passwordController.text.isEmpty && authController.showPassView){
      authController.showHidePass(isUpdate: false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (authContext, authProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: widget.isShopInfo ? _shop(authProvider) : _account(authProvider),
        );
      }
    );
  }

  Widget _account(AuthController authProvider) {
    return LavkooCardWidget(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Field(title: getTranslated('email', context)!, child: CustomTextFieldWidget(
        border: true,
        hintText: getTranslated('email_hint', context),
        focusNode: authProvider.emailNode,
        nextNode: authProvider.phoneNode,
        textInputType: TextInputType.emailAddress,
        controller: authProvider.emailController,
        textInputAction: TextInputAction.next,
      )),

      _Field(title: getTranslated('phone', context)!, child: Row(children: [
        CodePickerWidget(
          onChanged: (CountryCode countryCode) {
            _countryDialCode = countryCode.dialCode;
            authProvider.setCountryDialCode(_countryDialCode);
          },
          initialSelection: _countryDialCode,
          favorite: [authProvider.countryDialCode!],
          showDropDownButton: true,
          padding: EdgeInsets.zero,
          showFlagMain: true,
          textStyle: robotoRegular.copyWith(color: LavkooPalette.of(context).text),
          dialogTextStyle: robotoRegular.copyWith(fontSize: 14, color: LavkooPalette.of(context).text),
        ),
        Expanded(child: CustomTextFieldWidget(
          border: true,
          hintText: getTranslated('mobile_hint', context),
          controller: authProvider.phoneController,
          focusNode: authProvider.phoneNode,
          nextNode: authProvider.passwordNode,
          isPhoneNumber: true,
          textInputAction: TextInputAction.next,
          textInputType: TextInputType.phone,
        )),
      ])),

      _Field(title: getTranslated('new_password', context)!, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CustomPasswordTextFieldWidget(
          border: true,
          hintTxt: getTranslated('enter_your_password', context),
          textInputAction: TextInputAction.next,
          focusNode: authProvider.passwordNode,
          nextNode: authProvider.confirmPasswordNode,
          controller: authProvider.passwordController,
          onChanged: (value) {
                if(value != null && value.isNotEmpty){
                  if(!authProvider.showPassView){
                    authProvider.showHidePass();
                  }
                  authProvider.validPassCheck(value);
                }else{
                  if(authProvider.showPassView){
                    authProvider.showHidePass();
                  }
                }
              }
        ),
        if(authProvider.showPassView) const PassView(),
      ])),

      _Field(isLast: true, title: getTranslated('confirm_password', context)!, child: CustomPasswordTextFieldWidget(
        border: true,
        hintTxt: getTranslated('confirm_password', context),
        textInputAction: TextInputAction.done,
        focusNode: authProvider.confirmPasswordNode,
        controller: authProvider.confirmPasswordController,
      )),
    ]));
  }

  Widget _shop(AuthController authProvider) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      LavkooGroupWidget(title: getTranslated('seller_information', context)!, child: Column(children: [
        _Field(isRequired: true, title: getTranslated('first_name', context)!, child: CustomTextFieldWidget(
          border: true,
          hintText: getTranslated('first_name_hint', context),
          focusNode: authProvider.firstNameNode,
          nextNode: authProvider.lastNameNode,
          textInputType: TextInputType.name,
          controller: authProvider.firstNameController,
          textInputAction: TextInputAction.next,
        )),
        _Field(isRequired: true, title: getTranslated('last_name', context)!, child: CustomTextFieldWidget(
          border: true,
          hintText: getTranslated('last_name_hint', context),
          focusNode: authProvider.lastNameNode,
          nextNode: authProvider.emailNode,
          textInputType: TextInputType.name,
          controller: authProvider.lastNameController,
          textInputAction: TextInputAction.next,
        )),
        _Picture(
          isPerson: true,
          name: getTranslated('store_logo', context)!,
          ratio: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.profileImage).ratioLabelKey, context)!,
          size: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.profileImage).sizeLabelKey, context)!,
          path: authProvider.sellerProfileImage?.path,
          onTap: () => authProvider.pickImage(true,false, false),
        ),
      ])),

      LavkooGroupWidget(title: getTranslated('shop_info', context)!, child: Column(children: [
        _Field(isRequired: true, title: getTranslated('shop_name', context)!, child: CustomTextFieldWidget(
          border: true,
          hintText: getTranslated('store_name_hint', context),
          focusNode: authProvider.shopNameNode,
          nextNode: authProvider.shopAddressNode,
          textInputType: TextInputType.name,
          controller: authProvider.shopNameController,
          textInputAction: TextInputAction.next,
        )),
        _Field(isRequired: true, title: getTranslated('shop_address', context)!, child: CustomTextFieldWidget(
          border: true,
          hintText: getTranslated('address_hint', context),
          focusNode: authProvider.shopAddressNode,
          textInputType: TextInputType.name,
          controller: authProvider.shopAddressController,
          textInputAction: TextInputAction.done,
        )),
        _Picture(
          name: getTranslated('store_image', context)!,
          ratio: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.logo).ratioLabelKey, context)!,
          size: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.logo).sizeLabelKey, context)!,
          path: authProvider.shopLogo?.path,
          onTap: () => authProvider.pickImage(false,true, false),
        ),
        const SizedBox(height: 16),
        _Picture(
          isWide: true,
          name: getTranslated('store_banner', context)!,
          ratio: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.banner).ratioLabelKey, context)!,
          size: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.banner).sizeLabelKey, context)!,
          path: authProvider.shopBanner?.path,
          onTap: () => authProvider.pickImage(false,false, false),
        ),
        ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).isAsked ? Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _Picture(
            isWide: true,
            name: getTranslated('secondary_banner', context)!,
            ratio: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).ratioLabelKey, context)!,
            size: getTranslated(ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).sizeLabelKey, context)!,
            path: authProvider.secondaryBanner?.path,
            onTap: () => authProvider.pickImage(false,false, false, secondary: true),
          ),
        ) : const SizedBox.shrink(),
      ])),

      Consumer<ShopController>(builder: (context, shopController, child) {
        final bool hasFile = shopController.tinCertificateFile != null;

        return LavkooGroupWidget(
          title: getTranslated('taxpayer_identification_number', context)!,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CustomTextFieldWidget(
              border: true,
              isDescription: true,
              textInputType: TextInputType.text,
              hintText: getTranslated('enter_tin_number', context),
              controller: authProvider.tinNumberController,
              showIconDecorationColor: false,
            ),
            const SizedBox(height: 16),

            _Field(title: getTranslated('expire_date', context) ?? '', child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.text,
                backgroundColor: palette.surface,
                alignment: AlignmentDirectional.centerStart,
                minimumSize: const Size.fromHeight(LavkooShape.touch),
                side: BorderSide(color: palette.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LavkooShape.input)),
              ),
              onPressed: () => shopController.pickTinExpireDate(context),
              icon: Icon(Icons.calendar_today_outlined, size: 20, color: palette.primary),
              label: Text(shopController.tinExpireDate != null
                  ? DateConverter.stringToLocalDateOnly(shopController.tinExpireDate.toString())
                  : getTranslated('select_date', context) ?? ''),
            )),

            Text(getTranslated('tin_certificate', context) ?? '', style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
            MediaGuidanceWidget(of: 'vendor_document', otherwise: getTranslated('tin_file_size', context), style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText)),
            const SizedBox(height: 10),
            _Slot(
              height: 96,
              isFilled: hasFile,
              onTap: hasFile ? null : () => shopController.pickTinCertificateFile(),
              child: Stack(children: [
                Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(hasFile ? Icons.description_outlined : Icons.upload_file_outlined, color: palette.primary),
                  const SizedBox(height: 6),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 48), child: Text(
                    hasFile ? shopController.tinCertificateFile?.name ?? '' : shopController.shopModel?.tinCertificateFullUrl?.key ?? getTranslated('upload_file', context)!,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(fontSize: 14, color: palette.text),
                  )),
                ])),
                if(hasFile) PositionedDirectional(top: 0, end: 0, child: shopController.isLoading
                    ? const Padding(padding: EdgeInsets.all(14), child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                    : IconButton(
                        tooltip: getTranslated('delete', context),
                        onPressed: shopController.removeTinCertificateFile,
                        icon: Icon(Icons.delete_outline_rounded, color: palette.error),
                      ),
                ),
              ]),
            ),
          ]),
        );
      }),

      Row(children: [
        Checkbox(
          value: authProvider.isTermsAndCondition,
          onChanged: authProvider.updateTermsAndCondition,
        ),
        Expanded(child: Consumer<SplashController>(
          builder: (context, splashController, _) => Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(getTranslated('i_agree_to_your', context)!, style: robotoRegular.copyWith(fontSize: 14, color: palette.text)),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HtmlViewScreen(
                page : getPageBySlug('terms-and-conditions', splashController.defaultBusinessPages),
              ))),
              child: Text(getTranslated('terms_and_condition', context)!),
            ),
          ]),
        )),
      ]),
    ]);
  }

  BusinessPageModel? getPageBySlug(String slug, List<BusinessPageModel>? pagesList) {
    BusinessPageModel? pageModel;
    if(pagesList != null && pagesList.isNotEmpty){
      for (var page in pagesList) {
        if(page.slug == slug) {
          pageModel = page;
        }
      }
    }
    return pageModel;
  }
}


class _Field extends StatelessWidget {
  const _Field({required this.title, required this.child, this.isRequired = false, this.isLast = false});

  final String title;
  final Widget child;
  final bool isRequired;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(TextSpan(text: title, children: [
          if(isRequired) TextSpan(text: ' *', style: TextStyle(color: palette.error)),
        ]), style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
        const SizedBox(height: 8),
        child,
      ]),
    );
  }
}

/// The place of a picture: what belongs there and in which measure, and the picture once it is chosen.
class _Picture extends StatelessWidget {
  const _Picture({required this.name, required this.ratio, required this.size, required this.path, required this.onTap, this.isWide = false, this.isPerson = false});

  final String name;
  final String ratio;
  final String size;
  final String? path;
  final VoidCallback onTap;
  final bool isWide;
  final bool isPerson;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText);

    final Widget slot = _Slot(
      width: isWide ? double.infinity : 108,
      height: isWide ? 128 : 108,
      isFilled: path != null,
      onTap: onTap,
      label: '$name: ${getTranslated('upload_file', context)}',
      child: path != null
          ? Image.file(File(path!), fit: BoxFit.cover, width: double.infinity, height: double.infinity)
          : Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.add_photo_alternate_outlined, color: palette.primary),
              const SizedBox(height: 6),
              Text(getTranslated('upload_file', context)!, style: robotoMedium.copyWith(fontSize: 13, color: palette.text)),
            ])),
    );
    final Widget about = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
      MediaGuidanceWidget(of: isPerson ? 'person' : isWide ? 'vendor_cover' : 'vendor_avatar', otherwise: '$ratio\n$size', style: quiet),
    ]);

    return isWide
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [slot, const SizedBox(height: 8), about])
        : Row(children: [slot, const SizedBox(width: 14), Expanded(child: about)]);
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.child, required this.onTap, required this.isFilled, required this.height, this.width = double.infinity, this.label});

  final Widget child;
  final VoidCallback? onTap;
  final bool isFilled;
  final double height;
  final double width;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: label != null,
      onTap: label == null ? null : onTap,
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          padding: EdgeInsets.zero,
          color: isFilled ? palette.primary : palette.mutedText,
          dashPattern: const [5, 5],
          radius: const Radius.circular(LavkooShape.inner),
        ),
        child: SizedBox(width: width, height: height, child: Material(
          color: palette.surfaceAlt.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: child),
        )),
      ),
    );
  }
}
