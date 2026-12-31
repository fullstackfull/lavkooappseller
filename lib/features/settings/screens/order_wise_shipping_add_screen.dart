import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/settings/widgets/way_of_delivery_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/shipping_model.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Adds a way an order can be sent by, or changes one. The road above follows what is typed below it.
class OrderWiseShippingAddScreen extends StatefulWidget {
  const OrderWiseShippingAddScreen({super.key, this.shipping});

  final ShippingModel? shipping;

  static Future<void> show(BuildContext context, {ShippingModel? shipping}) =>
      showLavkooSheet<void>(
          context, (_) => OrderWiseShippingAddScreen(shipping: shipping));

  @override
  State<OrderWiseShippingAddScreen> createState() =>
      _OrderWiseShippingAddScreenState();
}

class _OrderWiseShippingAddScreenState
    extends State<OrderWiseShippingAddScreen> {
  late final TextEditingController _titleController =
      TextEditingController(text: widget.shipping?.title);
  late final TextEditingController _durationController =
      TextEditingController(text: widget.shipping?.duration);
  late final TextEditingController _costController = TextEditingController(
      text: widget.shipping == null
          ? null
          : PriceConverter.convertPriceWithoutSymbol(
              context, widget.shipping!.cost));

  final FocusNode _durationNode = FocusNode();
  final FocusNode _costNode = FocusNode();

  /// Whether it was tried to save: what a field lacks is said beside it from then on.
  bool _wasTried = false;
  String? _refusal;

  bool get _isChange => widget.shipping != null;
  String get _title => _titleController.text.trim();
  String get _duration => _durationController.text.trim();
  double? get _cost => double.tryParse(_costController.text.trim());

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _costController.dispose();
    _durationNode.dispose();
    _costNode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _wasTried = true;
      _refusal = null;
    });
    if (_title.isEmpty || _duration.isEmpty || _cost == null) return;

    final ShippingController shipping = context.read<ShippingController>();
    final ShippingModel way = ShippingModel(
      id: widget.shipping?.id,
      title: _title,
      duration: _duration,
      cost: PriceConverter.systemCurrencyToDefaultCurrency(_cost!, context),
      status: widget.shipping?.status,
    );
    final String? refusal = _isChange
        ? await shipping.updateShippingMethod(way)
        : await shipping.addShippingMethod(way);
    if (!mounted) return;
    if (refusal != null) return setState(() => _refusal = refusal);

    Navigator.pop(context);
    showCustomSnackBarWidget(
        getTranslated(
            _isChange
                ? 'shipping_method_update_successfully'
                : 'shipping_method_added_successfully',
            context),
        context,
        isError: false);
  }

  String? _lacks(bool isMissing, String word) =>
      _wasTried && isMissing ? getTranslated(word, context) : null;

  @override
  Widget build(BuildContext context) {
    final String mark = PriceConverter.currencyMark(context);

    return LavkooSheetWidget(
      title: getTranslated(
          _isChange ? 'edit_shipping_way' : 'add_shipping_way', context)!,
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated(_isChange ? 'update' : 'save', context)!,
          isBusy: context.select((ShippingController it) => it.isLoading),
          onPressed: _save,
        ),
      ],
      child: Column(children: <Widget>[
        _preview(mark),
        LavkooFieldWidget(
          name: getTranslated('shipping_method_title', context)!,
          isRequired: true,
          fault: _lacks(_title.isEmpty, 'enter_title'),
          child: CustomTextFieldWidget(
            border: true,
            hintText: getTranslated('enter_shipping_method_title', context),
            nextNode: _durationNode,
            controller: _titleController,
            textInputType: TextInputType.text,
            textInputAction: TextInputAction.next,
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('duration', context)!,
          isRequired: true,
          fault: _lacks(_duration.isEmpty, 'enter_duration'),
          child: CustomTextFieldWidget(
            border: true,
            hintText: getTranslated('duration_example', context),
            focusNode: _durationNode,
            nextNode: _costNode,
            controller: _durationController,
            textInputType: TextInputType.text,
            textInputAction: TextInputAction.next,
          ),
        ),
        LavkooFieldWidget(
          name: '${getTranslated('cost', context)} ($mark)',
          isRequired: true,
          note: getTranslated('write_nought_for_free_delivery', context),
          fault: _lacks(_cost == null, 'enter_cost'),
          margin: EdgeInsets.zero,
          child: CustomTextFieldWidget(
            border: true,
            hintText: '25',
            controller: _costController,
            focusNode: _costNode,
            textInputAction: TextInputAction.done,
            textInputType: TextInputType.number,
            isAmount: true,
          ),
        ),
        if (_refusal != null)
          LavkooNoticeWidget(
            icon: Icons.error_outline_rounded,
            color: LavkooPalette.of(context).error,
            title: getTranslated('shipping_way_was_not_saved', context),
            margin: const EdgeInsets.only(top: 16),
            child: Text(_refusal!),
          ),
      ]),
    );
  }

  Widget _preview(String mark) => LavkooStageWidget(
        margin: const EdgeInsets.only(bottom: 22),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            _titleController,
            _durationController,
            _costController
          ]),
          builder: (BuildContext context, _) => WayOfDeliveryWidget(
            name: _title.isEmpty
                ? getTranslated('shipping_method_title', context)!
                : _title,
            takes: _duration.isEmpty
                ? getTranslated('duration', context)!
                : _duration,
            price: AmountInWords.typed(
                _cost == null ? '0' : _costController.text,
                mark: mark,
                language: AmountInWords.languageOf(context)),
            isOffered: widget.shipping?.status != 0,
          ),
        ),
      );
}
