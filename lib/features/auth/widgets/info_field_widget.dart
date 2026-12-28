import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_check_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/file_of_a_new_shop.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/code_picker_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/pass_view.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/shop_image_rules.dart';

/// One sheet of the file of a new shop: who opens it and with what they sign in, or the shop itself as its customers will see it.
class InfoFieldVIewWidget extends StatefulWidget {
  const InfoFieldVIewWidget({
    super.key,
    this.isShopInfo = false,
    this.faults = const <AskedOfAShop, String>{},
    this.places = const <AskedOfAShop, GlobalKey>{},
  });

  final bool isShopInfo;
  final Map<AskedOfAShop, String> faults;

  /// Where each thing asked for stands, for the page to go there.
  final Map<AskedOfAShop, GlobalKey> places;

  @override
  State<InfoFieldVIewWidget> createState() => _InfoFieldVIewWidgetState();
}

class _InfoFieldVIewWidgetState extends State<InfoFieldVIewWidget> {
  static const double _logo = 96;
  static const double _between = 34;

  @override
  void initState() {
    super.initState();
    final AuthController typed =
        Provider.of<AuthController>(context, listen: false);
    typed.validPassCheck(typed.passwordController.text, isUpdate: false);
    if (typed.passwordController.text.isEmpty && typed.showPassView) {
      typed.showHidePass(isUpdate: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthController typed = Provider.of<AuthController>(context);

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      child: widget.isShopInfo ? _shop(typed) : _account(typed),
    );
  }

  Widget _account(AuthController typed) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: <Widget>[
            _asked(
              AskedOfAShop.email,
              'email',
              CustomTextFieldWidget(
                border: true,
                prefixIcon: Icons.mail_outline_rounded,
                focusNode: typed.emailNode,
                nextNode: typed.phoneNode,
                textInputType: TextInputType.emailAddress,
                controller: typed.emailController,
              ),
            ),
            _asked(AskedOfAShop.phone, 'phone', _phone(typed)),
            Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _asked(
                    AskedOfAShop.password,
                    'password',
                    CustomPasswordTextFieldWidget(
                      border: true,
                      textInputAction: TextInputAction.next,
                      focusNode: typed.passwordNode,
                      nextNode: typed.confirmPasswordNode,
                      controller: typed.passwordController,
                      onChanged: (String? password) =>
                          _checkTheRules(typed, password ?? ''),
                    ),
                  ),
                  if (typed.showPassView) const PassView(),
                ]),
            _asked(
              AskedOfAShop.confirmPassword,
              'confirm_password',
              CustomPasswordTextFieldWidget(
                border: true,
                textInputAction: TextInputAction.done,
                focusNode: typed.confirmPasswordNode,
                controller: typed.confirmPasswordController,
              ),
            ),
          ]);

  void _checkTheRules(AuthController typed, String password) {
    if (password.isNotEmpty != typed.showPassView) typed.showHidePass();
    typed.validPassCheck(password);
  }

  Widget _phone(AuthController typed) => Row(children: <Widget>[
        CodePickerWidget(
          onChanged: (CountryCode country) =>
              setState(() => typed.setCountryDialCode(country.dialCode)),
          initialSelection: typed.countryDialCode,
          favorite: <String>[typed.countryDialCode!],
          showDropDownButton: true,
          padding: EdgeInsets.zero,
        ),
        Expanded(
          child: CustomTextFieldWidget(
            border: true,
            controller: typed.phoneController,
            focusNode: typed.phoneNode,
            nextNode: typed.passwordNode,
            isPhoneNumber: true,
            textInputType: TextInputType.phone,
          ),
        ),
      ]);

  Widget _asked(AskedOfAShop asked, String name, Widget child) => KeyedSubtree(
        key: widget.places[asked],
        child: LavkooFieldWidget(
          name: getTranslated(name, context)!,
          fault: widget.faults[asked],
          isRequired: !asked.canFollow,
          margin: EdgeInsets.zero,
          child: child,
        ),
      );

  Widget _aboutThePicture(AskedOfAShop asked, String? name, String of,
          String? ratio, String? size) =>
      _AboutAPicture(
          key: widget.places[asked],
          name: name!,
          of: of,
          otherwise:
              '${getTranslated(ratio, context)}\n${getTranslated(size, context)}',
          fault: widget.faults[asked]);

  Widget _aboutTheFace() => _aboutThePicture(
        AskedOfAShop.picture,
        getTranslated('store_logo', context),
        'person',
        ShopImageRules.inRegistration(ShopImageSlot.profileImage).ratioLabelKey,
        ShopImageRules.inRegistration(ShopImageSlot.profileImage).sizeLabelKey,
      );

  Widget _aboutTheLogo() => _aboutThePicture(
        AskedOfAShop.logo,
        getTranslated('store_image', context),
        'vendor_avatar',
        ShopImageRules.inRegistration(ShopImageSlot.logo).ratioLabelKey,
        ShopImageRules.inRegistration(ShopImageSlot.logo).sizeLabelKey,
      );

  Widget _aboutTheBanner() => _aboutThePicture(
        AskedOfAShop.banner,
        getTranslated('store_banner', context),
        'vendor_cover',
        ShopImageRules.inRegistration(ShopImageSlot.banner).ratioLabelKey,
        ShopImageRules.inRegistration(ShopImageSlot.banner).sizeLabelKey,
      );

  Widget _whoOpensIt(AuthController typed) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: <Widget>[
            Row(spacing: 16, children: <Widget>[
              LavkooPhotoFieldWidget(
                height: _logo,
                width: _logo,
                path: typed.sellerProfileImage?.path,
                onPick: () => typed.pickImage(true, false, false),
              ),
              Expanded(child: _aboutTheFace()),
            ]),
            LavkooTwoInARowWidget(children: <Widget>[
              _asked(
                AskedOfAShop.firstName,
                'first_name',
                CustomTextFieldWidget(
                  border: true,
                  focusNode: typed.firstNameNode,
                  nextNode: typed.lastNameNode,
                  textInputType: TextInputType.name,
                  controller: typed.firstNameController,
                ),
              ),
              _asked(
                AskedOfAShop.lastName,
                'last_name',
                CustomTextFieldWidget(
                  border: true,
                  focusNode: typed.lastNameNode,
                  textInputType: TextInputType.name,
                  controller: typed.lastNameController,
                ),
              ),
            ]),
          ]);

  /// The shop as it will stand before its customers, filled while it is typed: the cover, the logo over its foot and the name.
  Widget _front(AuthController typed) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = typed.shopNameController.text.trim();

    return Stack(children: <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: _logo / 2),
        child: _named(
          getTranslated('store_banner', context)!,
          LavkooPhotoFieldWidget(
            height: 148,
            path: typed.shopBanner?.path,
            onPick: () => typed.pickImage(false, false, false),
          ),
        ),
      ),
      PositionedDirectional(
        start: 14,
        bottom: 0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LavkooShape.input + 4),
            border: Border.all(color: palette.surface, width: 4),
          ),
          child: _named(
            getTranslated('store_image', context)!,
            LavkooPhotoFieldWidget(
              height: _logo,
              width: _logo,
              path: typed.shopLogo?.path,
              onPick: () => typed.pickImage(false, true, false),
            ),
          ),
        ),
      ),
      PositionedDirectional(
        start: _logo + 34,
        end: 0,
        bottom: 6,
        child: LavkooNameText(
          name.isEmpty ? getTranslated('shop_name', context)! : name,
          maxLines: 1,
          style: LavkooType.words(18, FontWeight.w800,
              name.isEmpty ? palette.mutedText : palette.text),
        ),
      ),
    ]);
  }

  Widget _named(String name, Widget picture) => MergeSemantics(
      child: Semantics(label: name, container: true, child: picture));

  Widget _shop(AuthController typed) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _front(typed),
            const SizedBox(height: 16),
            LavkooTwoInARowWidget(
                children: <Widget>[_aboutTheLogo(), _aboutTheBanner()]),
            const SizedBox(height: 20),
            _asked(
              AskedOfAShop.shopName,
              'shop_name',
              CustomTextFieldWidget(
                border: true,
                focusNode: typed.shopNameNode,
                nextNode: typed.shopAddressNode,
                textInputType: TextInputType.name,
                controller: typed.shopNameController,
              ),
            ),
            const SizedBox(height: 18),
            _asked(
              AskedOfAShop.shopAddress,
              'shop_address',
              CustomTextFieldWidget(
                border: true,
                focusNode: typed.shopAddressNode,
                textInputType: TextInputType.streetAddress,
                controller: typed.shopAddressController,
                textInputAction: TextInputAction.done,
              ),
            ),
            ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).isAsked
                ? _secondBanner(typed)
                : const SizedBox.shrink(),
            const SizedBox(height: _between),
            _heading('who_opens_the_shop'),
            _whoOpensIt(typed),
            const SizedBox(height: _between),
            _heading('tax_papers'),
            _taxPapers(typed),
            const SizedBox(height: 22),
            _terms(typed),
          ]);

  Widget _secondBanner(AuthController typed) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: <Widget>[
              _named(
                getTranslated('secondary_banner', context)!,
                LavkooPhotoFieldWidget(
                  height: 128,
                  path: typed.secondaryBanner?.path,
                  onPick: () =>
                      typed.pickImage(false, false, false, secondary: true),
                ),
              ),
              _aboutThePicture(
                AskedOfAShop.secondaryBanner,
                getTranslated('secondary_banner', context),
                'vendor_cover',
                _ratioOfTheSecondBanner,
                _sizeOfTheSecondBanner,
              ),
            ]),
      );

  Widget _heading(String name) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Semantics(
          header: true,
          child: Text(getTranslated(name, context)!,
              style: LavkooType.title
                  .copyWith(color: LavkooPalette.of(context).text)),
        ),
      );

  Widget _taxPapers(AuthController typed) {
    final ShopController papers = Provider.of<ShopController>(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: <Widget>[
          Text(getTranslated('tax_papers_can_follow', context)!,
              style: LavkooType.note.copyWith(
                  height: 1.5, color: LavkooPalette.of(context).secondText)),
          _asked(
            AskedOfAShop.taxNumber,
            'enter_tin_number',
            CustomTextFieldWidget(
              border: true,
              textInputType: TextInputType.text,
              controller: typed.tinNumberController,
            ),
          ),
          _asked(
            AskedOfAShop.taxExpiry,
            'expire_date',
            LavkooPickWidget(
              hint: getTranslated('select_date', context)!,
              value: papers.tinExpireDate == null
                  ? null
                  : DayNames.day(context, papers.tinExpireDate),
              onTap: () => papers.pickTinExpireDate(context),
            ),
          ),
          _certificate(papers),
        ]);
  }

  Widget _certificate(ShopController papers) {
    final bool hasOne = papers.tinCertificateFile != null;

    return _asked(
      AskedOfAShop.certificate,
      'tin_certificate',
      Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: <Widget>[
            LavkooPickWidget(
              icon: hasOne
                  ? Icons.description_outlined
                  : Icons.upload_file_rounded,
              hint: getTranslated('upload_file', context)!,
              value: papers.tinCertificateFile?.name ??
                  papers.shopModel?.tinCertificateFullUrl?.key,
              onTap: hasOne ? null : papers.pickTinCertificateFile,
              trailing: !hasOne
                  ? null
                  : papers.isLoading
                      ? const LavkooBusyMarkWidget()
                      : IconButton(
                          tooltip: getTranslated('delete', context),
                          onPressed: papers.removeTinCertificateFile,
                          icon: const Icon(Icons.delete_outline_rounded)),
            ),
            MediaGuidanceWidget(
                of: 'vendor_document',
                otherwise: getTranslated('tin_file_size', context)),
          ]),
    );
  }

  Widget _terms(AuthController typed) => Row(children: <Widget>[
        LavkooCheckWidget(
            isTicked: typed.isTermsAndCondition ?? false,
            onTick: typed.updateTermsAndCondition),
        Expanded(
          child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 5,
              children: <Widget>[
                Text(getTranslated('i_agree_to_your', context)!,
                    style: LavkooType.note.copyWith(
                        fontSize: 15, color: LavkooPalette.of(context).text)),
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => HtmlViewScreen(page: _termsPage()))),
                  child: Text(getTranslated('terms_and_condition', context)!),
                ),
              ]),
        ),
      ]);

  BusinessPageModel? _termsPage() =>
      Provider.of<SplashController>(context, listen: false)
          .defaultBusinessPages
          ?.where(
              (BusinessPageModel page) => page.slug == 'terms-and-conditions')
          .lastOrNull;
}

final String? _ratioOfTheSecondBanner =
    ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).ratioLabelKey;
final String _sizeOfTheSecondBanner =
    ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).sizeLabelKey;

/// What a picture is, in which measure, and what is wrong with it.
class _AboutAPicture extends StatelessWidget {
  const _AboutAPicture(
      {super.key,
      required this.name,
      required this.of,
      required this.otherwise,
      required this.fault});

  final String name;
  final String of;
  final String otherwise;
  final String? fault;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 3,
        children: <Widget>[
          Text.rich(
            TextSpan(text: name, children: <InlineSpan>[
              TextSpan(text: ' *', style: TextStyle(color: palette.warning)),
            ]),
            style: LavkooType.label.copyWith(color: palette.text),
          ),
          MediaGuidanceWidget(of: of, otherwise: otherwise),
          if (fault != null)
            Text(fault!,
                style: LavkooType.label
                    .copyWith(fontSize: 13, color: palette.error)),
        ]);
  }
}
