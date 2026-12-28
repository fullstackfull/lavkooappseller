import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_quantity_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How many of a product there are: one bottle to be filled for the whole of it, or a rack of small ones for its choices,
/// whose sum is then the whole.
class StockQuantitiesWidget extends StatefulWidget {
  const StockQuantitiesWidget({
    super.key,
    required this.product,
    required this.onSave,
    this.asked = const <String>[],
  });

  final Product product;

  /// Sends the whole; what the choices have is kept by the controller of the restocking.
  final Future<void> Function(int total) onSave;

  /// The choices buyers are waiting for.
  final List<String> asked;

  @override
  State<StockQuantitiesWidget> createState() => _StockQuantitiesWidgetState();
}

class _StockQuantitiesWidgetState extends State<StockQuantitiesWidget> {
  late final RestockController _restock = context.read<RestockController>();

  List<Variation> get _choices =>
      widget.product.variation ?? const <Variation>[];

  @override
  void initState() {
    super.initState();
    _restock
      ..setCurrentStock('${widget.product.currentStock ?? 0}')
      ..initVariationController(_choices);
  }

  void _save() {
    final int? total = int.tryParse(_restock.totalQuantityController.text);
    final bool isWhole = _restock.variationQuantityController.every(
        (TextEditingController choice) => int.tryParse(choice.text) != null);
    if (total == null || !isWhole) return LavkooHaptics.error();
    widget.onSave(total);
  }

  @override
  Widget build(BuildContext context) {
    final bool isBusy = context.select<RestockController, bool>(
        (RestockController restock) => restock.isLoading);
    final int few = context.select<ShopController?, int>(
        (ShopController? shops) => shops?.shopModel?.reorderLevel ?? 0);

    return LavkooSheetWidget(
      title: getTranslated('update_quantity', context)!,
      actions: <Widget>[
        OutlinedButton(
          onPressed: isBusy ? null : () => Navigator.pop(context),
          child: Text(getTranslated('cancel', context)!),
        ),
        LavkooBusyButtonWidget(
            text: getTranslated('update', context)!,
            isBusy: isBusy,
            onPressed: _save),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooProductRowWidget(
              url: widget.product.thumbnailFullUrl?.path ?? '',
              name: widget.product.name,
              brand: widget.product.brand?.name,
              padding: const EdgeInsets.only(bottom: 22)),
          if (_choices.isEmpty) _oneBottle(few) else ..._rack(few),
        ],
      ),
    );
  }

  Widget _oneBottle(int few) => ListenableBuilder(
        listenable: _restock.totalQuantityController,
        builder: (BuildContext context, _) {
          final int before = widget.product.currentStock ?? 0;
          final int now =
              int.tryParse(_restock.totalQuantityController.text) ?? 0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooQuantityWidget(
                quantity: now,
                words: getTranslated('total_quantity', context)!,
                bottle: LavkooBottle.ofProduct(widget.product.id),
                full: LavkooVesselWidget.fullAt(few),
                low: few > 0 ? few : 5,
                onChanged: (int quantity) =>
                    _restock.totalQuantityController.text = '$quantity',
              ),
              LavkooGrowWidget(
                child: now == before
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                            getTranslated('there_were_so_many', context)!
                                .replaceFirst('{count}', '$before'),
                            style: LavkooType.small.copyWith(
                                color: LavkooPalette.of(context).mutedText)),
                      ),
              ),
            ],
          );
        },
      );

  List<Widget> _rack(int few) => <Widget>[
        for (final (int index, Variation choice) in _choices.indexed)
          _Choice(
            name: ServedWords.ofKind(choice.type ?? '', context),
            isAsked: widget.asked.contains(choice.type),
            product: widget.product.id,
            few: few,
            quantity: _restock.variationQuantityController[index],
            focus: _restock.variationQuantityFocusnode[index],
            next: index + 1 < _choices.length
                ? _restock.variationQuantityFocusnode[index + 1]
                : null,
            onChanged: _restock.calculateVariationQuantity,
          ),
        ListenableBuilder(
          listenable: _restock.totalQuantityController,
          builder: (BuildContext context, _) {
            final LavkooPalette palette = LavkooPalette.of(context);

            return DecoratedBox(
              decoration: BoxDecoration(
                  border: Border(
                      top:
                          BorderSide(color: palette.strongBorder, width: 1.5))),
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: LavkooFairLineWidget(
                  words: Text(getTranslated('total_quantity', context)!,
                      style: LavkooType.label.copyWith(color: palette.text)),
                  figure: LavkooCountWidget(
                      _restock.totalQuantityController.text,
                      size: 30,
                      align: AlignmentDirectional.centerEnd),
                ),
              ),
            );
          },
        ),
      ];
}

/// One choice of the product in the rack: its own small bottle, its name and its number.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.name,
    required this.isAsked,
    required this.product,
    required this.few,
    required this.quantity,
    required this.focus,
    required this.next,
    required this.onChanged,
  });

  final String name;
  final bool isAsked;
  final int? product;
  final int few;
  final TextEditingController quantity;
  final FocusNode focus;

  /// The number that is filled in after this one.
  final FocusNode? next;
  final VoidCallback onChanged;

  void _change(int by) {
    final int now = (int.tryParse(quantity.text) ?? 0) + by;
    if (now < 0) return;
    LavkooHaptics.selection();
    quantity.text = '$now';
    onChanged();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: quantity,
        builder: (BuildContext context, _) {
          final LavkooPalette palette = LavkooPalette.of(context);
          final int left = int.tryParse(quantity.text) ?? 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                LavkooVesselWidget(
                    product: product, left: left, limit: few, height: 82),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(name,
                              style: LavkooType.label
                                  .copyWith(color: palette.text)),
                          if (isAsked)
                            LavkooPillWidget(
                                text: getTranslated(
                                    'buyers_wait_for_it', context)!,
                                color: palette.warning),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _number(context, left),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _number(BuildContext context, int left) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: <Widget>[
          LavkooRoundButtonWidget(
              icon: Icons.remove_rounded,
              size: LavkooShape.touch,
              label: getTranslated('decrease', context)!,
              onTap: left > 0 ? () => _change(-1) : null),
          Expanded(
            child: Semantics(
              label: name,
              child: TextField(
                controller: quantity,
                focusNode: focus,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.number,
                textInputAction:
                    next == null ? TextInputAction.done : TextInputAction.next,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly
                ],
                decoration: InputDecoration(
                    isDense: true,
                    errorText: quantity.text.isEmpty
                        ? getTranslated('quantity_is_missing', context)
                        : null),
                onChanged: (_) => onChanged(),
                onSubmitted: (_) => next?.requestFocus(),
              ),
            ),
          ),
          LavkooRoundButtonWidget(
              icon: Icons.add_rounded,
              size: LavkooShape.touch,
              label: getTranslated('increase', context)!,
              onTap: () => _change(1)),
        ],
      );
}
