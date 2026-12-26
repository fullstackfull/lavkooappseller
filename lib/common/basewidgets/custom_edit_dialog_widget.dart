import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_screen.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/wallet/controllers/wallet_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';

class CustomEditDialogWidget extends StatefulWidget {
  final double totalEarning;
  final TransactionModel? existingTransaction;
  const CustomEditDialogWidget({super.key, required this.totalEarning, this.existingTransaction});

  @override
  CustomEditDialogWidgetState createState() => CustomEditDialogWidgetState();
}

class CustomEditDialogWidgetState extends State<CustomEditDialogWidget> {

  final TextEditingController _balanceController = TextEditingController();
  final List<String> groupItems = ['my_methods', 'other'];
  final WalletController walletController = Provider.of<WalletController>(Get.context!, listen: false);

  @override
  void initState() {
    super.initState();
    final walletController = Provider.of<WalletController>(context, listen: false);
    final existing = widget.existingTransaction;

    if (existing?.withdrawalMethodId != null && existing?.withdrawalMethodFields != null) {
      MethodModel? match;

      match = walletController.methodsIds.firstWhere((m) => m?.id == existing!.withdrawalMethodId);

      if (match != null) {
        walletController.setMethodTypeIndex(match, notify: false);

        final fields = Map<String, dynamic>.from(existing!.withdrawalMethodFields!)..remove('method_name');

        for (int i = 0; i < walletController.inputFieldControllerList.length; i++) {
          final key = walletController.keyList[i];
          if (key != null && fields.containsKey(key)) {
            walletController.inputFieldControllerList[i].text = fields[key].toString();
          }
        }
      }
    } else {
      walletController.setDefaultPaymentMethod();
    }

    _balanceController.text = PriceConverter.convertPriceWithoutSymbolForWithdraw(Get.context!, widget.totalEarning);
    _listenTextController();

    if(walletController.methodSelected != null && existing == null) {
      walletController.setMethodTypeIndex(walletController.methodSelected, notify: false);
    }

  }


  void _listenTextController() {
    _balanceController.addListener((){
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<WalletController>(
      builder: (BuildContext context, WalletController withdraw, _) {
        final bool isEmpty = (double.tryParse(_balanceController.text) ?? 0) <= 0;

        return LavkooSheetWidget(
          title: getTranslated(
              widget.existingTransaction == null ? 'withdraw_balance' : 'withdraw_request', context) ?? '',
          actions: <Widget>[
            if (widget.existingTransaction != null)
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(getTranslated('cancel', context)!),
              ),
            CustomButtonWidget(
              btnTxt: getTranslated(widget.existingTransaction == null ? 'withdraw' : 'update', context),
              isLoading: withdraw.isLoading,
              backgroundColor: isEmpty ? palette.mutedText : palette.primary,
              onTap: () => _onSubmitTap(context, withdraw),
            ),
          ],
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: <Widget>[
            LavkooFieldWidget(
              name: getTranslated('withdraw_amount', context) ?? '',
              child: _amount(context),
            ),
            if (groupItems.isEmpty) _noMethodYet(context),
            LavkooFieldWidget(
              name: getTranslated('withdrawn_method', context) ?? '',
              child: _method(context, withdraw),
            ),
            ..._aboutTheMethod(context, withdraw),
          ]),
        );
      },
    );
  }

  Widget _amount(BuildContext context) {
    return CustomTextFieldWidget(
      controller: _balanceController,
      textInputType: MarketMoney.keyboardType(outsideMarket: TextInputType.number),
      textInputAction: TextInputAction.done,
      border: true,
      hintText: getTranslated('enter_withdraw_amount', context) ?? '',
      inputFormatters: MarketMoney.inputFormatters(outsideMarket: [
        TextInputFormatter.withFunction((oldValue, newValue) {
          final text = newValue.text;

          // Remove any character not matching digits or decimal point
          final filtered = text.replaceAll(RegExp(r'[^0-9.]'), '');

          // Ensure only one decimal point and max 5 digits after decimal
          final parts = filtered.split('.');
          if (parts.length > 2) {
            return oldValue; // Invalid, more than one dot
          }

          if (parts.length == 2 && parts[1].length > 5) {
            return oldValue; // More than 5 decimals
          }

          return TextEditingValue(
            text: filtered,
            selection: TextSelection.collapsed(offset: filtered.length),
          );
        }),
      ]),
    );
  }

  Widget _noMethodYet(BuildContext context) {
    return LavkooNoticeWidget(
      icon: Icons.info_outline_rounded,
      action: TextButton(
        onPressed: () {
          Navigator.pop(context);
          Future.microtask(() => Navigator.push(
              Get.context!, MaterialPageRoute<void>(builder: (_) => const ShopScreen(tabIndex: 1))));
        },
        child: Text(getTranslated('payment_options', context) ?? ''),
      ),
      child: Text('${getTranslated('you_have_setup_any_payment_information', context) ?? ''}'
          '${getTranslated('payment_options', context) ?? ''} ${getTranslated('page', context) ?? ''}'),
    );
  }

  /// The seller's own ways to be paid first, then every way there is.
  Widget _method(BuildContext context, WalletController withdraw) {
    final LavkooPalette palette = LavkooPalette.of(context);
    DropdownMenuItem<MethodModel> heading(String word) => DropdownMenuItem<MethodModel>(
          enabled: false,
          child: Text(getTranslated(word, context) ?? '',
              style: robotoBold.copyWith(fontSize: 12.5, color: palette.mutedText)),
        );
    DropdownMenuItem<MethodModel> choice(MethodModel? item) => DropdownMenuItem<MethodModel>(
          value: item,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: Text(item?.inputName ?? '',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
          ),
        );

    return DecoratedBox(
      decoration: LavkooShape.paper(context, corner: LavkooShape.input),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButton<MethodModel>(
          hint: Text(getTranslated('select_withdraw_method', context) ?? '',
              style: robotoRegular.copyWith(color: palette.mutedText)),
          value: withdraw.methodSelected,
          items: <DropdownMenuItem<MethodModel>>[
            if (walletController.myMethodsIds.isNotEmpty) ...<DropdownMenuItem<MethodModel>>[
              heading(groupItems.first),
              ...walletController.myMethodsIds.map(choice),
            ],
            heading(groupItems.last),
            ...walletController.methodsIds.map(choice),
          ],
          onChanged: (MethodModel? value) => withdraw.setMethodTypeIndex(value),
          isExpanded: true,
          dropdownColor: palette.surface,
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          icon: Icon(Icons.expand_more_rounded, color: palette.mutedText),
          underline: const SizedBox(),
        ),
      ),
    );
  }

  /// What is known about a way of the seller's own, or the fields another one asks for.
  List<Widget> _aboutTheMethod(BuildContext context, WalletController withdraw) {
    final MethodModel? method = withdraw.methodSelected;
    if (withdraw.methodList.isEmpty || method == null) return const <Widget>[];

    if (method.type == 'my_methods' && (method.methodInfo?.isNotEmpty ?? false)) {
      return <Widget>[
        LavkooGroupWidget(
          title: method.inputName ?? '',
          margin: EdgeInsets.zero,
          child: Column(children: <Widget>[
            for (final MapEntry<String, dynamic> info in method.methodInfo!.entries)
              LavkooFactWidget(
                name: formatField(getTranslated(info.key, context) ?? ''),
                value: '${info.value ?? ''}',
              ),
          ]),
        ),
      ];
    }

    if (method.type == 'other' &&
        (method.methodFields?.isNotEmpty ?? false) &&
        withdraw.inputFieldControllerList.isNotEmpty) {
      return <Widget>[
        for (int index = 0; index < method.methodFields!.length; index++)
          LavkooFieldWidget(
            name: formatField(getTranslated(method.methodFields![index].inputName ?? '', context) ?? ''),
            child: CustomTextFieldWidget(
              textInputType: const <String>['number', 'phone'].contains(method.methodFields![index].inputType)
                  ? TextInputType.number
                  : TextInputType.text,
              border: true,
              controller: withdraw.inputFieldControllerList[index],
              hintText: method.methodFields![index].placeholder,
            ),
          ),
      ];
    }

    return const <Widget>[];
  }

  void _onSubmitTap(BuildContext context, WalletController withdraw) {
    bool haveBlankTitle = false;
    for (TextEditingController title in withdraw.inputFieldControllerList) {
      if (title.text.isEmpty) {
        haveBlankTitle = true;
        break;
      }
    }
    if (withdraw.methodSelected == null) {
      Navigator.of(context).pop();
      showCustomSnackBarWidget(getTranslated('select_withdraw_method', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    } else if (withdraw.methodSelected?.type == 'my_methods' && withdraw.methodSelected?.methodFields != null && withdraw.inputFieldControllerList.isEmpty) {
      Navigator.of(context).pop();
      showCustomSnackBarWidget(getTranslated('please_fill_all_the_field', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    } else if (haveBlankTitle && withdraw.methodSelected?.type != 'my_methods') {
      Navigator.of(context).pop();
      showCustomSnackBarWidget(getTranslated('please_fill_all_the_field', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    } else if (_balanceController.text.trim() == '') {
      Navigator.of(context).pop();
      showCustomSnackBarWidget(getTranslated('please_enter_amount', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    } else if ((double.tryParse(_balanceController.text) ?? 0) <= 0) {
      Navigator.of(context).pop();
      showCustomSnackBarWidget(getTranslated('withdraw_amount_should_be_grater_then', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    } else {
      withdrawBalance();
    }
  }

  void withdrawBalance() async {
    String balance = '0';
    double bal = 0;
    balance = _balanceController.text.trim();
    if (balance.isNotEmpty) {
      bal = double.parse(balance);
    }
    if (balance.isEmpty) {
      Navigator.of(context).pop();
      showCustomSnackBarWidget(getTranslated('enter_balance', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    }

    // else if (bal > double.parse(PriceConverter.convertPriceWithoutSymbol(context, Provider.of<ProfileController>(context, listen: false).userInfoModel!.wallet!.totalEarning))) {
    //   Navigator.of(context).pop();
    //   showCustomSnackBarWidget(getTranslated('insufficient_balance', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    // }

    else if (bal <= 0) {
      Navigator.of(context).pop();
      showCustomSnackBarWidget(getTranslated('minimum_amount', context), context, isToaster: true, sanckBarType: SnackBarType.warning);
    } else {
      final walletController = Provider.of<WalletController>(context, listen: false);
      if (widget.existingTransaction != null) {
        await walletController.updateWithdrawRequest(bal.toString(), widget.existingTransaction!.id!, context);
      } else {
        await walletController.updateBalance(bal.toString(), context);
      }
    }
  }
}


String formatField(String input) {
  return input.split('_').where((word) => word.isNotEmpty) // Remove empty strings
      .map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
}
