import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/order_rules_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/tax_paper_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The rules of the shop: from which amount a basket may be ordered and travels free, when a bottle
/// counts as running low, and the paper of its tax number.
class OtherSetupScreen extends StatefulWidget {
  const OtherSetupScreen({super.key});

  @override
  State<OtherSetupScreen> createState() => _OtherSetupScreenState();
}

class _OtherSetupScreenState extends State<OtherSetupScreen> {
  final TextEditingController _minimumOrderAmountController =
      TextEditingController();
  final TextEditingController _freeDeliveryOverAmountController =
      TextEditingController();
  final TextEditingController _reOrderLevelController = TextEditingController();
  final TextEditingController _tinNumberController = TextEditingController();

  final FocusNode _freeDeliveryOverAmountFocus = FocusNode();
  final FocusNode _reOrderLevelFocus = FocusNode();

  late final ConfigModel? _config =
      context.read<SplashController>().configModel;

  bool _isFreeOver = false;
  bool _isToldOff = false;

  bool get _hasAMinimum =>
      _config?.minimumOrderAmountStatus == 1 &&
      _config?.minimumOrderAmountStatusBySeller == 1;

  bool get _hasFreeDelivery =>
      _config?.freeDeliveryStatus == 1 &&
      _config?.freeDeliveryResponsibility == 'seller';

  @override
  void initState() {
    super.initState();
    _fillAsKept();
  }

  @override
  void dispose() {
    for (final ChangeNotifier kept in <ChangeNotifier>[
      _minimumOrderAmountController,
      _freeDeliveryOverAmountController,
      _reOrderLevelController,
      _tinNumberController,
      _freeDeliveryOverAmountFocus,
      _reOrderLevelFocus,
    ]) {
      kept.dispose();
    }
    super.dispose();
  }

  String _written(double? amount) => amount == null ? '' : plainNumber(amount);

  void _fillAsKept() {
    final ShopController shops = context.read<ShopController>();
    final ShopModel? shop = shops.shopModel;
    final ProfileInfoModel? seller =
        context.read<ProfileController>().userInfoModel;

    _isToldOff = false;
    if (_hasAMinimum) {
      _minimumOrderAmountController.text =
          _written(seller?.minimumOrderAmount);
    }
    if (_hasFreeDelivery) {
      _isFreeOver = seller?.freeOverDeliveryAmountStatus == 1;
      _freeDeliveryOverAmountController.text =
          _written(seller?.freeOverDeliveryAmount);
    }
    _tinNumberController.text = shop?.taxIdentificationNumber ?? '';
    shops.setExpireDate(DateTime.tryParse(shop?.tinExpireDate ?? ''));
    _reOrderLevelController.text = shop?.reorderLevel?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          if (_hasAMinimum || _hasFreeDelivery)
            _orders(context).animateSectionEntrance(index: 0),
          _lowStock(context).animateSectionEntrance(index: 1),
          LavkooSectionTitleWidget(
              title: getTranslated('business_tin', context)!,
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12)),
          TaxPaperWidget(shops: shops, number: _tinNumberController)
              .animateSectionEntrance(index: 2),
        ],
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        OutlinedButton(
            onPressed: () => setState(_fillAsKept),
            child: Text(getTranslated('reset', context)!)),
        CustomButtonWidget(
          isLoading: shops.isLoading,
          btnTxt: getTranslated('save', context),
          onTap: () => _save(context, shops),
        ),
      ]),
    );
  }

  Widget _orders(BuildContext context) {
    final String mark =
        context.read<SplashController>().myCurrency?.symbol ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('order_setup', context)!,
            note: getTranslated('here_you_can_configure_the_settings', context),
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12)),
        ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            _minimumOrderAmountController,
            _freeDeliveryOverAmountController,
          ]),
          builder: (BuildContext context, _) =>
              OrderRulesWidget(marks: <OrderRule>[
            if (_hasAMinimum)
              OrderRule(
                icon: Icons.shopping_basket_outlined,
                name: 'a_basket_may_be_ordered_from',
                figure: _figure(
                    context, _minimumOrderAmountController, mark),
                otherwise: 'any_amount',
              ),
            if (_hasFreeDelivery)
              OrderRule(
                icon: Icons.local_shipping_outlined,
                name: 'a_basket_is_delivered_free_from',
                figure: _isFreeOver
                    ? _figure(
                        context, _freeDeliveryOverAmountController, mark)
                    : null,
                otherwise: 'never_free',
                isLit: true,
              ),
          ]),
        ),
        if (_hasAMinimum)
          LavkooFieldWidget(
            name: '${getTranslated('minimum_order_amount', context)} ($mark)',
            isRequired: true,
            child: CustomTextFieldWidget(
              border: true,
              textInputType: TextInputType.number,
              nextNode: _hasFreeDelivery
                  ? _freeDeliveryOverAmountFocus
                  : _reOrderLevelFocus,
              controller: _minimumOrderAmountController,
            ),
          ),
        if (_hasFreeDelivery) ...<Widget>[
          LavkooSwitchFieldWidget(
            title: getTranslated('free_delivery_over_amount', context)!,
            value: _isFreeOver,
            onChanged: (bool isOn) => setState(() => _isFreeOver = isOn),
          ),
          LavkooGrowWidget(
            child: !_isFreeOver
                ? const SizedBox(width: double.infinity)
                : LavkooFieldWidget(
                    name: '${getTranslated('amount', context)} ($mark)',
                    fault: _isToldOff &&
                            _freeDeliveryOverAmountController.text.isEmpty
                        ? getTranslated(
                            'free_delivery_over_amount_is_empty', context)
                        : null,
                    isRequired: true,
                    child: CustomTextFieldWidget(
                      border: true,
                      textInputType: TextInputType.number,
                      focusNode: _freeDeliveryOverAmountFocus,
                      nextNode: _reOrderLevelFocus,
                      controller: _freeDeliveryOverAmountController,
                    ),
                  ),
          ),
        ],
        const SizedBox(height: 14),
      ],
    );
  }

  /// What stands in the field, written as an amount; null while it is nothing.
  static String? _figure(
      BuildContext context, TextEditingController field, String mark) {
    final String typed = field.text.trim();
    final double amount = double.tryParse(typed) ?? 0;

    return amount <= 0
        ? null
        : '\u2066${AmountInWords.typed(typed.replaceFirst(RegExp(r'\.0+$'), ''), mark: mark, language: AmountInWords.languageOf(context), isMarkFirst: false)}\u2069';
  }

  Widget _lowStock(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 30),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 18,
          children: <Widget>[
            const _LowBottle(),
            Expanded(
              child: LavkooFieldWidget(
                name: getTranslated('re_order_level', context)!,
                note: getTranslated('re_order_level_note', context),
                fault: _isToldOff && _reOrderLevelController.text.trim().isEmpty
                    ? getTranslated('reorder_level_is_empty', context)
                    : null,
                isRequired: true,
                margin: EdgeInsets.zero,
                child: CustomTextFieldWidget(
                  border: true,
                  textInputType: TextInputType.number,
                  focusNode: _reOrderLevelFocus,
                  controller: _reOrderLevelController,
                ),
              ),
            ),
          ],
        ),
      );

  void _save(BuildContext context, ShopController shops) {
    FocusScope.of(context).unfocus();
    final bool isUnfinished =
        (_isFreeOver && _freeDeliveryOverAmountController.text.isEmpty) ||
            _reOrderLevelController.text.trim().isEmpty;
    setState(() => _isToldOff = isUnfinished);
    if (isUnfinished) return;

    final Map<String, dynamic>? guide = shops.shopModel?.setupGuideApp;
    if (guide != null && guide['order_setup'] != 1) {
      shops
        ..updateTutorialFlow('order_setup')
        ..updateSetupGuideApp('order_setup', 1);
    }
    shops.updateShopInfo(
      freeDeliveryOverAmount: _freeDeliveryOverAmountController.text.trim(),
      freeDeliveryStatus: _isFreeOver ? '1' : '0',
      minimumOrderAmount: _minimumOrderAmountController.text.trim(),
      taxIdentificationNumber: _tinNumberController.text,
      tinExpireDate: shops.tinExpireDate?.toString(),
      tinCertificate: shops.tinCertificateFile,
      stockLimit: _reOrderLevelController.text,
    );
  }
}

/// A bottle whose light has sunk to the line at which it is spoken of.
class _LowBottle extends StatelessWidget {
  const _LowBottle();

  static const double _height = 118;
  static const double _level = .3;

  @override
  Widget build(BuildContext context) {
    final double line = _height *
        (LavkooBottle.foot - _level * LavkooBottle.square.hollow) /
        LavkooBottle.box.height;

    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 6, bottom: 4),
        child: Stack(clipBehavior: Clip.none, children: <Widget>[
          const LavkooBottleWidget(
              bottle: LavkooBottle.square,
              level: _level,
              state: LavkooLevel.low,
              height: _height),
          PositionedDirectional(
            top: line,
            start: -8,
            end: -8,
            child: Container(
                height: 1.5, color: LavkooPalette.of(context).warning),
          ),
        ]),
      ),
    );
  }
}
