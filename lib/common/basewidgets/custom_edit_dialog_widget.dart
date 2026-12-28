import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/payment_information_model.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_screen.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/wallet/controllers/wallet_controller.dart';
import 'package:syriacosmeticsmanger/features/wallet/widgets/withdraw_balance_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// How much of the balance is taken out, written as large as the balance itself, and where it goes: the
/// ways the shop has kept first, then every other one with what it asks for. A request that waits is
/// corrected on the same sheet.
class CustomEditDialogWidget extends StatefulWidget {
  final double totalEarning;
  final TransactionModel? existingTransaction;
  const CustomEditDialogWidget({super.key, required this.totalEarning, this.existingTransaction});

  @override
  CustomEditDialogWidgetState createState() => CustomEditDialogWidgetState();
}

class CustomEditDialogWidgetState extends State<CustomEditDialogWidget> {

  final TextEditingController _balanceController = TextEditingController();
  final WalletController walletController = Provider.of<WalletController>(Get.context!, listen: false);

  /// Whether the button was pressed while something was still missing: from then on each field says so itself.
  bool _wasAsked = false;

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
  void dispose() {
    _balanceController.dispose();
    super.dispose();
  }

  bool get _isAmountMissing => (double.tryParse(_balanceController.text.trim()) ?? 0) <= 0;

  @override
  Widget build(BuildContext context) {
    final bool isNew = widget.existingTransaction == null;

    return Consumer<WalletController>(
      builder: (BuildContext context, WalletController withdraw, _) => LavkooSheetWidget(
        title: getTranslated(isNew ? 'withdraw_balance' : 'withdraw_request', context)!,
        actions: <Widget>[
          if (!isNew)
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(getTranslated('cancel', context)!),
            ),
          LavkooBusyButtonWidget(
            text: getTranslated(isNew ? 'withdraw' : 'update', context)!,
            isBusy: withdraw.isLoading,
            onPressed: () => _onSubmitTap(withdraw),
          ),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
          _amount(context),
          const SizedBox(height: 22),
          Text(getTranslated('withdrawn_method', context)!,
              style: LavkooType.title.copyWith(color: LavkooPalette.of(context).text)),
          const SizedBox(height: 12),
          if (_wasAsked && withdraw.methodSelected == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _missing(context, 'select_withdraw_method'),
            ),
          ..._ways(context, withdraw),
        ]),
      ),
    );
  }

  Widget _missing(BuildContext context, String word) => Text(getTranslated(word, context)!,
      style: LavkooType.note.copyWith(fontWeight: FontWeight.w700, color: LavkooPalette.of(context).error));

  /// The figure itself is the field.
  Widget _amount(BuildContext context) {
    return LavkooNightPanelWidget(
      margin: EdgeInsets.zero,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(getTranslated('withdraw_amount', context)!, style: LavkooType.label.copyWith(color: palette.text)),
          TextFormField(
            controller: _balanceController,
            keyboardType: MarketMoney.keyboardType(outsideMarket: TextInputType.number),
            textInputAction: TextInputAction.done,
            textDirection: TextDirection.ltr,
            textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
            cursorColor: palette.accent,
            style: LavkooType.figure(_sizeOfTheAmount, color: palette.text),
            decoration: InputDecoration(
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: UnderlineInputBorder(borderSide: BorderSide(color: palette.strongBorder)),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.strongBorder)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.accent, width: 1.6)),
              hintText: getTranslated('enter_withdraw_amount', context),
              hintStyle: LavkooType.note.copyWith(color: palette.mutedText),
              suffixText: _currencies(context).length == 1 ? _currencies(context).single : null,
              suffixStyle: LavkooType.words(16, FontWeight.w700, palette.accent),
            ),
            inputFormatters: MarketMoney.inputFormatters(outsideMarket: [
              TextInputFormatter.withFunction(_asAnAmount),
            ]),
          ),
          const SizedBox(height: 10),
          if (_wasAsked && _isAmountMissing)
            _missing(context, _balanceController.text.trim().isEmpty ? 'enter_balance' : 'minimum_amount')
          else
            _whatThereIs(context),
        ]);
      }),
    );
  }

  /// The longer the amount, the smaller it stands, so that all of it is seen while it is typed.
  double get _sizeOfTheAmount => switch (_balanceController.text.length) {
        <= 9 => 44,
        <= 12 => 34,
        _ => 27,
      };

  /// What the balance is in; a request that was sent names its own.
  List<String> _currencies(BuildContext context) => widget.existingTransaction == null
      ? Provider.of<ProfileController?>(context)?.userInfoModel?.wallet?.currencies ?? const <String>[]
      : <String>[if (widget.existingTransaction?.currencyCode case final String code) code];

  /// How much can be asked for.
  Widget _whatThereIs(BuildContext context) {
    if (widget.existingTransaction != null) return const SizedBox.shrink();
    final (String amount, String? currencies) =
        balanceApart(PriceConverter.amountOfBalance(context, widget.totalEarning, _currencies(context), truncate: true));
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text.rich(
        TextSpan(
          text: '${getTranslated('balance_withdraw', context)}  ',
          children: <InlineSpan>[lavkooFigureSpan(amount, size: 16, color: palette.text)],
        ),
        style: LavkooType.note.copyWith(color: palette.secondText),
      ),
      if (currencies != null) CurrenciesTogetherWidget(currencies),
    ]);
  }

  TextEditingValue _asAnAmount(TextEditingValue oldValue, TextEditingValue newValue) {
    final String filtered = newValue.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final List<String> parts = filtered.split('.');
    if (parts.length > 2) return oldValue;
    if (parts.length == 2 && parts[1].length > 5) return oldValue;

    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }

  /// The seller's own ways to be paid first, then every way there is.
  List<Widget> _ways(BuildContext context, WalletController withdraw) {
    final List<MethodModel> own = withdraw.myMethodsIds.nonNulls.toList();
    final List<MethodModel> others = withdraw.methodsIds.nonNulls.toList();
    if (own.isEmpty && others.isEmpty) return <Widget>[_noMethodYet(context)];

    return <Widget>[
      if (own.isNotEmpty) ...<Widget>[
        for (final MethodModel way in own) _way(context, withdraw, way),
        const SizedBox(height: 8),
        Text(getTranslated('other', context)!,
            style: LavkooType.note.copyWith(color: LavkooPalette.of(context).mutedText)),
        const SizedBox(height: 8),
      ],
      for (final MethodModel way in others) _way(context, withdraw, way),
    ];
  }

  Widget _way(BuildContext context, WalletController withdraw, MethodModel way) => WithdrawWayWidget(
        way: way,
        isChosen: identical(way, withdraw.methodSelected),
        onChosen: () => withdraw.setMethodTypeIndex(way),
        child: _aboutTheWay(context, withdraw, way),
      );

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
      child: Text(getTranslated('you_have_setup_any_payment_information', context) ?? ''),
    );
  }

  /// What is known about a way of the seller's own, or the fields another one asks for.
  Widget? _aboutTheWay(BuildContext context, WalletController withdraw, MethodModel way) {
    if (way.type == 'my_methods' && (way.methodInfo?.isNotEmpty ?? false)) {
      return Column(children: <Widget>[
        for (final MapEntry<String, dynamic> info in way.methodInfo!.entries)
          LavkooFactWidget(
            name: formatField(getTranslated(info.key, context) ?? ''),
            value: '${info.value ?? ''}',
          ),
      ]);
    }

    final List<InfoMethodFields> fields = way.methodFields ?? const <InfoMethodFields>[];
    if (way.type != 'other' || fields.isEmpty || withdraw.inputFieldControllerList.length != fields.length) return null;

    return Column(children: <Widget>[
      for (final (int index, InfoMethodFields field) in fields.indexed)
        LavkooFieldWidget(
          name: formatField(getTranslated(field.inputName ?? '', context) ?? ''),
          isRequired: true,
          margin: EdgeInsets.only(bottom: index == fields.length - 1 ? 0 : 14),
          child: TextFormField(
            controller: withdraw.inputFieldControllerList[index],
            keyboardType: const <String>['number', 'phone'].contains(field.inputType) ? TextInputType.number : TextInputType.text,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: field.placeholder,
              errorText: _wasAsked && withdraw.inputFieldControllerList[index].text.trim().isEmpty
                  ? getTranslated('please_fill_all_the_field', context)
                  : null,
            ),
          ),
        ),
    ]);
  }

  void _onSubmitTap(WalletController withdraw) {
    final bool isAFieldEmpty = withdraw.methodSelected?.type != 'my_methods' &&
        withdraw.inputFieldControllerList.any((TextEditingController field) => field.text.trim().isEmpty);

    if (_isAmountMissing || withdraw.methodSelected == null || isAFieldEmpty) {
      LavkooHaptics.warning();
      setState(() => _wasAsked = true);
      return;
    }
    withdrawBalance();
  }

  Future<void> withdrawBalance() async {
    final String balance = double.parse(_balanceController.text.trim()).toString();
    final TransactionModel? existing = widget.existingTransaction;

    existing == null
        ? await walletController.updateBalance(balance, context)
        : await walletController.updateWithdrawRequest(balance, existing.id!, context);
  }
}

/// One way to be paid, as a row that is chosen; the chosen one opens and shows what it needs or knows.
class WithdrawWayWidget extends StatelessWidget {
  const WithdrawWayWidget({
    super.key,
    required this.way,
    required this.isChosen,
    required this.onChosen,
    this.child,
  });

  final MethodModel way;
  final bool isChosen;
  final VoidCallback onChosen;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      margin: const EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.zero,
      corner: 20,
      edge: isChosen ? palette.accent : null,
      child: Column(children: <Widget>[
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: isChosen,
          child: InkWell(
            onTap: () {
              LavkooHaptics.selection();
              onChosen();
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(spacing: 13, children: <Widget>[
                _Dot(isOn: isChosen),
                Expanded(
                  child: Text(way.inputName ?? '',
                      style: LavkooType.label.copyWith(fontSize: 15, color: palette.text)),
                ),
                if (way.isDefault ?? false)
                  Text(getTranslated('default', context)!,
                      style: LavkooType.note.copyWith(color: palette.mutedText)),
              ]),
            ),
          ),
        ),
        AnimatedSize(
          duration: LavkooMotion.of(context).duration,
          curve: LavkooMotion.curve,
          alignment: Alignment.topCenter,
          child: isChosen && child != null
              ? Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: child)
              : const SizedBox(width: double.infinity),
        ),
      ]),
    );
  }
}

/// The mark of the one that is chosen among several.
class _Dot extends StatelessWidget {
  const _Dot({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AnimatedContainer(
      duration: LavkooMotion.of(context).duration,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isOn ? palette.accent : palette.strongBorder, width: isOn ? 7 : 1.5),
      ),
    );
  }
}


String formatField(String input) {
  return input.split('_').where((word) => word.isNotEmpty) // Remove empty strings
      .map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
}
