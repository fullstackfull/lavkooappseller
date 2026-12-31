import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/wholesale/controllers/wholesale_controller.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/models/wholesale_models.dart';
import 'package:syriacosmeticsmanger/features/wholesale/widgets/amount_of_a_product.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Writes one price for the open group: of which product, which kind of it, from how many pieces on, and how much.
class WholesalePriceSheet extends StatefulWidget {
  const WholesalePriceSheet({super.key});

  @override
  State<WholesalePriceSheet> createState() => _WholesalePriceSheetState();
}

class _WholesalePriceSheetState extends State<WholesalePriceSheet> {
  static const String _everyKind = '';

  final TextEditingController _words = TextEditingController();
  final TextEditingController _from = TextEditingController(text: '1');
  final TextEditingController _price = TextEditingController();

  List<WholesaleProduct>? _found;
  WholesaleProduct? _product;
  String _variant = _everyKind;
  bool _isFinding = false;
  String? _whyNot;

  @override
  void dispose() {
    for (final TextEditingController field in <TextEditingController>[
      _words,
      _from,
      _price
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _find() async {
    final String words = _words.text.trim();
    if (words.isEmpty || _isFinding) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isFinding = true;
      _whyNot = null;
    });
    final (List<WholesaleProduct> goods, String? whyNot) =
        await context.read<WholesaleController>().find(words);
    if (!mounted) return;
    setState(() {
      _isFinding = false;
      _found = whyNot == null ? goods : null;
      _whyNot = whyNot;
    });
  }

  Future<void> _write() async {
    final WholesaleProduct? product = _product;
    final int from = int.tryParse(_from.text) ?? 0;
    final double price = double.tryParse(_price.text) ?? 0;
    if (product == null || from < 1 || price <= 0) {
      setState(() => _whyNot = getTranslated(
          product == null
              ? 'choose_the_product_first'
              : from < 1
                  ? 'write_from_how_many_pieces'
                  : 'write_the_price_of_one',
          context));
      return;
    }
    FocusScope.of(context).unfocus();
    final (bool isTaken, String said) = await context
        .read<WholesaleController>()
        .write(
            product: product.id, variant: _variant, from: from, price: price);
    if (!mounted) return;
    if (!isTaken) {
      setState(() => _whyNot = said);
      return;
    }
    Navigator.of(context).pop();
    showCustomSnackBarWidget(said, context, isError: false);
  }

  void _choose(WholesaleProduct? product) => setState(() {
        _product = product;
        _variant = _everyKind;
        _whyNot = null;
      });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: getTranslated('write_the_price', context)!,
      above: _whyNot == null
          ? null
          : Text(_whyNot!,
              style: LavkooType.small.copyWith(color: palette.error)),
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated('write_the_price', context)!,
          isBusy: context.watch<WholesaleController>().isSending,
          onPressed: _write,
        ),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (_product case final WholesaleProduct product?)
              ..._ofTheProduct(context, product)
            else
              ..._whichProduct(context),
          ]),
    );
  }

  List<Widget> _whichProduct(BuildContext context) => <Widget>[
        LavkooFieldWidget(
          name: getTranslated('product', context)!,
          isRequired: true,
          child: TextField(
            controller: _words,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _find(),
            decoration: InputDecoration(
              hintText: getTranslated('write_its_name_or_its_number', context),
              suffixIcon: _isFinding
                  ? const Center(
                      widthFactor: 1, child: LavkooBusyMarkWidget(size: 18))
                  : LavkooIconButtonWidget(
                      icon: Icons.search_rounded,
                      label: getTranslated('search', context)!,
                      onTap: _find),
            ),
          ),
        ),
        if (_found?.isEmpty ?? false)
          Text(getTranslated('no_product_found', context)!,
              style: LavkooType.note
                  .copyWith(color: LavkooPalette.of(context).mutedText)),
        for (final WholesaleProduct one in _found ?? const <WholesaleProduct>[])
          LavkooProductRowWidget(
              key: ValueKey<int>(one.id),
              url: one.photo,
              name: one.name,
              note: amountOfAProduct(context, one, one.publicPrice),
              onTap: () => _choose(one)),
      ];

  List<Widget> _ofTheProduct(BuildContext context, WholesaleProduct product) =>
      <Widget>[
        LavkooProductRowWidget(
          url: product.photo,
          name: product.name,
          note:
              '${getTranslated('everybody_pays', context)} ${amountOfAProduct(context, product, product.publicPrice)}',
          trailing: LavkooIconButtonWidget(
              icon: Icons.close_rounded,
              label: getTranslated('another_product', context)!,
              onTap: () => _choose(null)),
        ),
        const SizedBox(height: 14),
        if (product.kinds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: LavkooSelectWidget<String>(
              label: getTranslated('kind_if_only_one', context)!,
              isNamedAbove: true,
              options: <String, String>{
                _everyKind: getTranslated('every_kind', context)!,
                for (final String kind in product.kinds) kind: lavkooApart(kind)
              },
              chosen: _variant,
              onChosen: (String kind) => setState(() => _variant = kind),
            ),
          ),
        LavkooFieldWidget(
          name: getTranslated('from_how_many_pieces', context)!,
          isRequired: true,
          child: TextField(
            controller: _from,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6)
            ],
          ),
        ),
        LavkooFieldWidget(
          name:
              '${getTranslated('price_of_one', context)} (${product.currency})',
          isRequired: true,
          child: TextField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}'))
            ],
          ),
        ),
      ];
}
