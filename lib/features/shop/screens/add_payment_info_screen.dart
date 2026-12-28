import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/payment_information_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/withdrawal_method_model.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/words_of_a_field.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/payment_card_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/country_code_helper.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// An account the shop is paid into, new or changed: its card fills in while the form under it is
/// written, and what is missing is said beside its field.
class AddPaymentInfoScreen extends StatefulWidget {
  const AddPaymentInfoScreen(
      {super.key, this.formUpdate = false, this.paymentInfoData});

  final bool formUpdate;
  final PaymentInfoData? paymentInfoData;

  @override
  State<AddPaymentInfoScreen> createState() => _AddPaymentInfoScreenState();
}

class _AddPaymentInfoScreenState extends State<AddPaymentInfoScreen> {
  final TextEditingController _methodNameController = TextEditingController();
  final FocusNode _methodNameFocus = FocusNode();
  late final ShopController _shops = context.read<ShopController>();

  String? _market;

  /// Whether the form was handed in with something missing, and says so since then.
  bool _isToldOff = false;

  MarketsOnOffer? get _markets => _shops.paymentInformationModel?.markets;

  bool get _isWithoutMarket =>
      !widget.formUpdate && _market == null && (_markets?.asksForOne ?? false);

  @override
  void initState() {
    super.initState();
    _fillAsKept();
  }

  @override
  void dispose() {
    _methodNameController.dispose();
    _methodNameFocus.dispose();
    super.dispose();
  }

  /// The form as the account is kept, or empty for a new one.
  void _fillAsKept() {
    final PaymentInfoData? kept = widget.paymentInfoData;

    _isToldOff = false;
    _shops.resetPaymentInfoData();
    _market = widget.formUpdate
        ? _markets?.choiceOf(kept?.country)
        : _markets?.firstChoice;
    _methodNameController.text = kept?.methodName ?? '';
    _shops.setPaymentStatus(kept?.isActive ?? false, isUpdate: false);
    if (!widget.formUpdate || kept == null) return;

    _shops.setSelectedPaymentMethod(kept.withdrawMethod?.methodName ?? '',
        isUpdate: false);
    for (final MethodFields field in _shops.paymentMethodFields) {
      final String value = '${kept.methodInfo?[field.inputName] ?? ''}';
      if (value.isNotEmpty) _fill(field, value);
    }
  }

  void _fill(MethodFields field, String value) {
    switch (field.inputType) {
      case 'date':
        field.dateTime = DateTime.tryParse(value);
      case 'phone':
        final String code = CountryCodeHelper.getCountryCode(value) ?? '';
        field.countryCode = code;
        field.textEditingController?.text =
            CountryCodeHelper.extractPhoneNumber(code, value);
      default:
        field.textEditingController?.text = value;
    }
  }

  void _chooseWay(String? way) {
    _shops.setSelectedPaymentMethod(way ?? '');
    setState(() {
      for (final MethodFields field in _shops.paymentMethodFields) {
        if (field.inputType == 'phone') {
          field.countryCode ??= CountryCodeHelper.ofTheShop(context);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated(
              widget.formUpdate ? 'edit_payment_info' : 'add_new_payment_info',
              context)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          _card(context, shops),
          LavkooFieldWidget(
            name: getTranslated('method_name', context)!,
            note: getTranslated('method_name_note', context),
            fault: _missing(
                _methodNameController.text.trim().isEmpty, 'method_mame_is_empty'),
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              textInputType: TextInputType.name,
              focusNode: _methodNameFocus,
              controller: _methodNameController,
              onChanged: (_) => setState(() {}),
            ),
          ),
          LavkooFieldWidget(
            name: getTranslated('select_payment_method', context)!,
            fault: _missing(shops.selectedPaymentMethod?.isEmpty ?? true,
                'please_select_payment_method'),
            isRequired: true,
            child: _ways(context, shops),
          ),
          LavkooGrowWidget(
            child: Column(children: <Widget>[
              for (final (int at, MethodFields field)
                  in shops.paymentMethodFields.indexed)
                _field(context, shops, field, at),
            ]),
          ),
          MarketOfARowWidget(
            offered: _markets,
            chosen: _market,
            onChanged: (String? market) => setState(() => _market = market),
            help: 'the_payouts_of_this_market_are_sent_to_this_account',
            fault: _missing(_isWithoutMarket, 'choose_the_market'),
          ),
          LavkooSwitchFieldWidget(
            title: getTranslated('offered_when_you_withdraw', context)!,
            value: shops.selectedPaymentStatus ?? false,
            onChanged: shops.setPaymentStatus,
          ),
        ],
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        OutlinedButton(
            onPressed: () => setState(_fillAsKept),
            child: Text(getTranslated('reset', context)!)),
        CustomButtonWidget(
          isLoading: shops.isLoading,
          btnTxt: getTranslated(widget.formUpdate ? 'update' : 'save', context),
          onTap: () => _save(shops),
        ),
      ]),
    );
  }

  String? _missing(bool isMissing, String word) =>
      _isToldOff && isMissing ? getTranslated(word, context) : null;

  /// The card as it will stand among the others.
  Widget _card(BuildContext context, ShopController shops) =>
      ListenableBuilder(
        listenable: Listenable.merge(<Listenable?>[
          _methodNameController,
          for (final MethodFields field in shops.paymentMethodFields)
            field.textEditingController,
        ]),
        builder: (BuildContext context, _) {
          final String name = _methodNameController.text.trim();

          return PaymentCardWidget(
            margin: const EdgeInsets.only(bottom: 24),
            isFirst: true,
            isTagged: widget.paymentInfoData?.isDefault ?? false,
            isResting: !(shops.selectedPaymentStatus ?? false),
            name:
                name.isEmpty ? getTranslated('method_name', context)! : name,
            way: shops.selectedPaymentMethod?.isEmpty ?? true
                ? getTranslated('select_payment_method', context)
                : nameOfWay(shops.selectedPaymentMethod!, context),
            isWaitingForANumber: true,
            facts: <(String, String)>[
              for (final MethodFields field in shops.paymentMethodFields)
                if (_isShown(field))
                  (
                    nameOfField(field.inputName ?? '', context),
                    _written(field) ?? '—'
                  ),
            ],
          );
        },
      );

  /// A secret is typed below and never repeated on the card.
  static bool _isShown(MethodFields field) => field.inputType != 'password';

  /// What stands in a field as the server takes it, or null while it is empty.
  static String? _written(MethodFields field) {
    final String text = field.textEditingController?.text ?? '';

    return switch (field.inputType) {
      'date' => field.dateTime?.toString().split(' ').first,
      'phone' => text.isEmpty || (field.countryCode?.isEmpty ?? true)
          ? null
          : '${field.countryCode}$text',
      _ => text.isEmpty ? null : text,
    };
  }

  Widget _ways(BuildContext context, ShopController shops) {
    final Map<String, String> ways = <String, String>{
      for (final Data way in shops.withdrawalMethodModel?.data ?? <Data>[])
        way.methodName!: nameOfWay(way.methodName!, context),
    };
    final String chosen = shops.selectedPaymentMethod ?? '';

    return LavkooListFieldWidget<String>(
      choices: ways,
      chosen: ways.containsKey(chosen) ? chosen : null,
      hint: chosen.isEmpty
          ? getTranslated('select_payment_method', context)
          : chosen,
      onChosen: _chooseWay,
    );
  }

  Widget _field(BuildContext context, ShopController shops, MethodFields field,
      int at) {
    final bool isPhone = field.inputType == 'phone';

    return LavkooFieldWidget(
      name: nameOfField(field.inputName ?? '', context),
      fault: _missing(_written(field) == null, 'fill_this_in'),
      isRequired: true,
      child: field.inputType == 'date'
          ? LavkooPickWidget(
              hint: getTranslated('select_date', context)!,
              value: DayNames.day(context, field.dateTime),
              onTap: () => shops.pickDate(context, at),
            )
          : CustomTextFieldWidget(
              border: true,
              controller: field.textEditingController,
              isPhoneNumber: isPhone,
              countryDialCode:
                  field.countryCode ?? CountryCodeHelper.ofTheShop(context),
              showCodePicker: isPhone,
              onCountryChanged: (CountryCode code) =>
                  shops.setMethodCountryCode(at, code.dialCode ?? ''),
              textInputType: field.inputType == 'email'
                  ? TextInputType.emailAddress
                  : null,
              isPassword: field.inputType == 'password',
              isAmount: isPhone || field.inputType == 'number',
              onChanged: (_) {
                if (_isToldOff) setState(() {});
              },
            ),
    );
  }

  Future<void> _save(ShopController shops) async {
    final Map<String, dynamic> methodInfo = <String, dynamic>{
      for (final MethodFields field in shops.paymentMethodFields)
        field.inputName ?? '': _written(field),
    };
    final bool isUnfinished = _methodNameController.text.trim().isEmpty ||
        (shops.selectedPaymentMethod?.isEmpty ?? true) ||
        methodInfo.containsValue(null) ||
        _isWithoutMarket;
    if (isUnfinished) {
      setState(() => _isToldOff = true);
      return;
    }

    final WithdrawAddModel account = WithdrawAddModel(
      withdrawMethodId:
          shops.getPaymentMethodId(shops.selectedPaymentMethod ?? ''),
      methodName: _methodNameController.text,
      isActive: (shops.selectedPaymentStatus ?? false) ? 1 : 0,
      methodInfo: methodInfo,
      market: _market,
    );
    if (widget.formUpdate) account.id = widget.paymentInfoData!.id;

    final ApiResponse answer = await shops.addPaymentInfo(context, account,
        isUpdate: widget.formUpdate);
    if (answer.response?.statusCode != 200) return;

    _tickOffTheGuide(shops);
    if (mounted) Navigator.of(context).pop();
  }

  /// The guide of the first days asks for an account, and here is one.
  void _tickOffTheGuide(ShopController shops) {
    final Map<String, dynamic>? guide = shops.shopModel?.setupGuideApp;
    if (guide == null || guide['payment_information'] == 1) return;

    shops
      ..updateTutorialFlow('payment_information')
      ..updateSetupGuideApp('payment_information', 1);
  }
}
