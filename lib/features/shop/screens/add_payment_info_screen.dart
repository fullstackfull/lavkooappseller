import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/payment_info_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/payment_information_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/withdrawal_method_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class AddPaymentInfoScreen extends StatefulWidget {
  final bool formUpdate;
  final PaymentInfoData? paymentInfoData;
  const AddPaymentInfoScreen({super.key, this.formUpdate = false, this.paymentInfoData});

  @override
  State<AddPaymentInfoScreen> createState() => _AddPaymentInfoScreenState();
}

class _AddPaymentInfoScreenState extends State<AddPaymentInfoScreen> {
  String countryDialCode = '+880';

  final TextEditingController _methodNameController = TextEditingController();

  final FocusNode _methodNameFocus = FocusNode();
  final FocusNode _cNumberFocus = FocusNode();
  String? _market;
  ShopController shopController = Provider.of<ShopController>(Get.context!, listen: false);


  @override
  void initState() {
    _fillAsKept();
    super.initState();
  }

  /// The form as the account is kept, or empty for a new one.
  void _fillAsKept() {
    shopController.resetPaymentInfoData();
    _market = widget.formUpdate ? _markets?.choiceOf(widget.paymentInfoData?.country) : _markets?.firstChoice;
    _methodNameController.text = widget.paymentInfoData?.methodName ?? '';
    shopController.setPaymentStatus(widget.paymentInfoData?.isActive ?? false, isUpdate: false);
    if(widget.formUpdate && widget.paymentInfoData != null) {
      shopController.setSelectedPaymentMethod(widget.paymentInfoData?.withdrawMethod?.methodName ?? '', isUpdate: false);
      setDynamicFieldValues();
    }
  }

  MarketsOnOffer? get _markets => shopController.paymentInformationModel?.markets;

  void setDynamicFieldValues() {
    for(MethodFields methodField in  shopController.paymentMethodFields) {
      if(methodField.inputType == 'date') {
        (widget.paymentInfoData?.methodInfo ?? {}).forEach((key, value) {
          if(key == methodField.inputName) {
            methodField.dateTime = DateTime.tryParse(value);
          }
        });
      } else if (methodField.inputType == 'phone') {
        (widget.paymentInfoData?.methodInfo ?? {}).forEach((key, value) {
          if(key == methodField.inputName) {
            String countryCode = CountryCodeHelper.getCountryCode(value)!;
            methodField.countryCode = countryCode;
            methodField.textEditingController?.text = CountryCodeHelper.extractPhoneNumber(countryCode, value);
          }
        });
      } else {
        (widget.paymentInfoData?.methodInfo ?? {}).forEach((key, value) {
          if(key == methodField.inputName) {
            methodField.textEditingController?.text = value;
          }
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    List<String> paymentMethodList = [];

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated(widget.formUpdate ? 'edit_payment_info' : 'add_new_payment_info', context)),
      body: Consumer<ShopController>(
        builder: (context, shopInfo, child) {
          paymentMethodList = [];
          paymentMethodList.addAll((shopInfo.withdrawalMethodModel?.data ?? []).map((method) => method.methodName!));

          return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
            LavkooFieldWidget(
              name: getTranslated('method_name', context)!,
              note: getTranslated('method_name_note', context),
              isRequired: true,
              child: CustomTextFieldWidget(
                border: true,
                textInputType: TextInputType.name,
                focusNode: _methodNameFocus,
                nextNode: _cNumberFocus,
                controller: _methodNameController,
              ),
            ),
            LavkooFieldWidget(
              name: getTranslated('select_payment_method', context)!,
              isRequired: true,
              child: _methods(context, shopInfo, paymentMethodList),
            ),
            MarketOfARowWidget(
              offered: _markets,
              chosen: _market,
              onChanged: (value) => setState(() => _market = value),
              help: 'the_payouts_of_this_market_are_sent_to_this_account',
            ),
            if (shopInfo.paymentMethodFields.isNotEmpty)
              LavkooGroupWidget(
                title: shopInfo.selectedPaymentMethod ?? '',
                child: Column(children: [
                  for (int index = 0; index < shopInfo.paymentMethodFields.length; index++)
                    _field(context, shopInfo, index),
                ]),
              ),
            LavkooRowsWidget(margin: EdgeInsets.zero, children: [
              LavkooSwitchRowWidget(
                title: getTranslated('payment_status', context)!,
                note: getTranslated('turning_on_this_status_will_make', context),
                value: shopInfo.selectedPaymentStatus ?? false,
                onChanged: (value) => shopInfo.setPaymentStatus(value),
              ),
            ]),
          ]);
        },
      ),
      bottomNavigationBar: Consumer<ShopController>(
        builder: (context, shopProvider, _) => LavkooBottomBarWidget(children: [
          CustomButtonWidget(
            backgroundColor: LavkooPalette.of(context).mutedText,
            btnTxt: getTranslated('reset', context),
            onTap: () => setState(_fillAsKept),
          ),
          CustomButtonWidget(
            isLoading: shopProvider.isLoading,
            btnTxt: widget.formUpdate ? getTranslated('update', context) : getTranslated('save', context),
            onTap: () => _save(context, shopProvider),
          ),
        ]),
      ),
    );
  }

  Widget _methods(BuildContext context, ShopController shopInfo, List<String> methods) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isChosen = shopInfo.selectedPaymentMethod!.isNotEmpty;

    return DecoratedBox(
      decoration: ShapeDecoration(color: palette.surface, shape: LavkooShape.field(palette.border)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
        child: DropdownButton<String>(
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: palette.mutedText),
          borderRadius: BorderRadius.circular(LavkooShape.input),
          isExpanded: true,
          underline: const SizedBox(),
          hint: Text(
            isChosen ? shopInfo.selectedPaymentMethod! : getTranslated('select_payment_method', context)!,
            style: (isChosen ? robotoMedium : robotoRegular)
                .copyWith(fontSize: 14.5, color: isChosen ? palette.text : palette.mutedText),
          ),
          items: [
            for (final String method in methods)
              DropdownMenuItem<String>(
                value: method,
                child: Text(method, style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
              ),
          ],
          onChanged: (val) => shopInfo.setSelectedPaymentMethod(val ?? ''),
        ),
      ),
    );
  }

  Widget _field(BuildContext context, ShopController shopInfo, int index) {
    final MethodFields field = shopInfo.paymentMethodFields[index];
    final String? countryCode = Provider.of<SplashController>(context, listen: false).configModel!.countryCode;

    if(!widget.formUpdate && field.inputType == 'phone' && field.countryCode == null) {
      shopInfo.setMethodCountryCode(index, CountryCode.fromCountryCode(countryCode!).dialCode ?? '+880');
    }

    return LavkooFieldWidget(
      name: nameOfField(field.inputName ?? '', context),
      isRequired: true,
      child: field.inputType == 'date'
          ? LavkooPickWidget(
              hint: getTranslated('select_date', context)!,
              value: DayNames.day(context, field.dateTime),
              onTap: () => shopInfo.pickDate(context, index),
            )
          : CustomTextFieldWidget(
              border: true,
              controller: field.textEditingController,
              isPhoneNumber: field.inputType == 'phone',
              countryDialCode: field.countryCode ?? CountryCode.fromCountryCode(countryCode!).dialCode ?? '+880',
              showCodePicker: field.inputType == 'phone',
              onCountryChanged: (CountryCode countryCode) {
                shopInfo.setMethodCountryCode(index, countryCode.dialCode ?? '');
              },
              textInputType: field.inputType == 'email' ? TextInputType.emailAddress : null,
              isPassword: field.inputType == 'password',
              isAmount: field.inputType == 'phone' || field.inputType == 'number',
            ),
    );
  }

  void _save(BuildContext context, ShopController shopProvider) {
    Map<String, dynamic> methodInfo = <String, dynamic>{};

    bool isMethodFieldEmpty = false;

    for(MethodFields methodField in shopProvider.paymentMethodFields) {
      if(methodField.inputType == 'date') {
        if(methodField.dateTime  == null) {
          isMethodFieldEmpty = true;
          break;
        }
        methodInfo.addAll({methodField.inputName ?? '' : methodField.dateTime.toString().split(' ').first});
      } else if(methodField.inputType == 'phone') {
        if((methodField.textEditingController?.text ?? '').isEmpty || (methodField.countryCode ?? '').isEmpty) {
          isMethodFieldEmpty = true;
          break;
        }
        methodInfo.addAll({methodField.inputName ?? '' : (methodField.countryCode ?? '') + (methodField.textEditingController?.text ?? '')});
      } else {
        if((methodField.textEditingController?.text ?? '').isEmpty) {
          isMethodFieldEmpty = true;
          break;
        }
        methodInfo.addAll({methodField.inputName ?? '' : methodField.textEditingController?.text ?? ''});
      }
    }

    if(_methodNameController.text.trim().isEmpty) {
      showCustomSnackBarWidget(getTranslated('method_mame_is_empty', context), context, isError: false, sanckBarType: SnackBarType.warning);
    } else if (shopProvider.selectedPaymentMethod == '') {
      showCustomSnackBarWidget(getTranslated('please_select_payment_method', context), context, isError: false, sanckBarType: SnackBarType.warning);
    } else if (isMethodFieldEmpty) {
      showCustomSnackBarWidget(getTranslated('check_all_method_field_is_empty', context), context, isError: false, sanckBarType: SnackBarType.warning);
    } else if (!widget.formUpdate && _market == null && (_markets?.asksForOne ?? false)) {
      showCustomSnackBarWidget(getTranslated('choose_the_market', context), context, isError: false, sanckBarType: SnackBarType.warning);
    } else {
      WithdrawAddModel  withdrawAddModel = WithdrawAddModel(
        withdrawMethodId: shopProvider.getPaymentMethodId(shopProvider.selectedPaymentMethod ?? ''),
        methodName: _methodNameController.text,
        isActive: (shopProvider.selectedPaymentStatus ?? false) ? 1 : 0,
        methodInfo: methodInfo,
        market: _market
      );

      if(!widget.formUpdate) {
        shopProvider.addPaymentInfo(context, withdrawAddModel).then((value) {
          if(value.response?.statusCode == 200){
            if(Provider.of<ShopController>(Get.context!, listen: false).shopModel?.setupGuideApp != null && Provider.of<ShopController>(Get.context!, listen: false).shopModel?.setupGuideApp?['withdraw_setup'] != 1) {
              Provider.of<ShopController>(Get.context!, listen: false).updateTutorialFlow('payment_information');
              Provider.of<ShopController>(Get.context!, listen: false).updateSetupGuideApp('payment_information', 1);
            }
            Navigator.of(Get.context!).pop();
          }
        });
      } else {
        withdrawAddModel.id = widget.paymentInfoData!.id;
        shopProvider.addPaymentInfo(context, withdrawAddModel, isUpdate : true).then((value) {
          if(value.response?.statusCode == 200){
            if(Provider.of<ShopController>(Get.context!, listen: false).shopModel?.setupGuideApp != null && Provider.of<ShopController>(Get.context!, listen: false).shopModel?.setupGuideApp?['payment_information'] != 1) {
              Provider.of<ShopController>(Get.context!, listen: false).updateTutorialFlow('payment_information');
              Provider.of<ShopController>(Get.context!, listen: false).updateSetupGuideApp('payment_information', 1);
            }
            Navigator.of(Get.context!).pop();
          }
        });
      }

    }
  }
}
