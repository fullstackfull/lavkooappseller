import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stepper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_choice.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Everything a product comes in, each on a line of its own with how it looks, what it costs and how many there are. One
/// touch takes one of it; what was taken stands in the place of the touch, with one less and one more beside it.
class ProductRackWidget extends StatefulWidget {
  const ProductRackWidget({
    super.key,
    required this.product,
    required this.quantityOf,
    required this.onChanged,
    this.first = 1,
  });

  final Product product;

  /// How many of a choice are taken already.
  final int Function(ProductChoice choice) quantityOf;

  /// Zero puts it back.
  final void Function(ProductChoice choice, int quantity) onChanged;

  /// How many the first touch takes.
  final int first;

  @override
  State<ProductRackWidget> createState() => _ProductRackWidgetState();
}

class _ProductRackWidgetState extends State<ProductRackWidget> {
  late final List<ProductChoice> _choices = ProductChoice.of(widget.product);
  late ProductColors? _shade = _hasShadesAndSizes ? _shades.first : null;

  List<ProductColors> get _shades => <ProductColors>{
        for (final ProductChoice choice in _choices)
          if (choice.colour != null) choice.colour!,
      }.toList();

  bool get _hasShadesAndSizes => _choices.any((ProductChoice choice) =>
      choice.colour != null && choice.options.isNotEmpty);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_hasShadesAndSizes) _shadesInARow(context),
          for (final ProductChoice choice in _choices)
            if (_shade == null || choice.colour == _shade)
              _RackLine(
                product: widget.product,
                choice: choice,
                isUnderItsShade: _shade != null,
                taken: widget.quantityOf(choice),
                first: widget.first,
                onChanged: (int quantity) => widget.onChanged(choice, quantity),
              ),
        ],
      );

  Widget _shadesInARow(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Wrap(children: <Widget>[
          for (final ProductColors shade in _shades)
            ShadeButtonWidget(
              shade: shade,
              isChosen: shade == _shade,
              onTap: () => setState(() => _shade = shade),
            ),
        ]),
      );
}

/// A shade to be touched, in its own colour, with a ring around the one that is chosen.
class ShadeButtonWidget extends StatelessWidget {
  const ShadeButtonWidget({
    super.key,
    required this.shade,
    required this.isChosen,
    required this.onTap,
  });

  final ProductColors shade;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = ServedWords.ofShade(shade.name ?? '', context);

    return Semantics(
      button: true,
      selected: isChosen,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: InkResponse(
          onTap: () {
            LavkooHaptics.selection();
            onTap();
          },
          radius: 26,
          child: SizedBox.square(
            dimension: 52,
            child: Center(
              child: AnimatedContainer(
                duration: LavkooMotion.lightIn,
                width: isChosen ? 46 : 38,
                height: isChosen ? 46 : 38,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        width: isChosen ? 2 : 1,
                        color: isChosen ? palette.accent : palette.border)),
                child: ShadeDotWidget(shade: shade),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The colour of a shade.
class ShadeDotWidget extends StatelessWidget {
  const ShadeDotWidget({super.key, required this.shade, this.size});

  final ProductColors shade;
  final double? size;

  static Color? colourOf(ProductColors shade) {
    final int? value =
        int.tryParse((shade.code ?? '').replaceFirst('#', ''), radix: 16);

    return value == null ? null : Color(0xFF000000 | value);
  }

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: colourOf(shade) ?? LavkooPalette.of(context).surfaceAlt,
            border: Border.all(color: LavkooPalette.of(context).border),
            shape: BoxShape.circle),
      );
}

class _RackLine extends StatelessWidget {
  const _RackLine({
    required this.product,
    required this.choice,
    required this.isUnderItsShade,
    required this.taken,
    required this.first,
    required this.onChanged,
  });

  final Product product;
  final ProductChoice choice;

  /// Its shade is chosen above it, so its line only needs to name the rest.
  final bool isUnderItsShade;
  final int taken;
  final int first;
  final ValueChanged<int> onChanged;

  bool get _isGone => choice.file == null && choice.stock < first;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<String> words = <String>[
      for (final String word in choice.words.skip(isUnderItsShade ? 1 : 0))
        ServedWords.ofShade(word, context),
    ];

    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.border))),
      child: Row(children: <Widget>[
        Opacity(opacity: _isGone ? .5 : 1, child: _look(context)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooNameText(
                  words.isEmpty ? product.name ?? '' : listed(context, words),
                  maxLines: 2,
                  style: LavkooType.words(15, FontWeight.w700,
                      _isGone ? palette.mutedText : palette.text)),
              const SizedBox(height: 2),
              LavkooFigureText(
                  ProductPrice.of(context, product, unitPrice: choice.price)
                      .now,
                  size: 18,
                  color: _isGone ? palette.mutedText : palette.text),
              if (choice.file == null) _left(context),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (!_isGone) _take(context),
      ]),
    );
  }

  Widget _left(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Text(
        _isGone
            ? getTranslated('out_of_stock', context)!
            : '${getTranslated('current_stock', context)}: ${choice.stock}',
        style: LavkooType.small.copyWith(
            color: _isGone || taken >= choice.stock
                ? palette.warning
                : palette.mutedText));
  }

  Widget _look(BuildContext context) => SizedBox.square(
        dimension: 52,
        child: choice.picture != null
            ? LavkooPhotoWidget.arched(url: choice.picture!, size: 52)
            : choice.colour != null && !isUnderItsShade
                ? Center(child: ShadeDotWidget(shade: choice.colour!, size: 40))
                : choice.file != null
                    ? Icon(Icons.insert_drive_file_outlined,
                        size: 26, color: LavkooPalette.of(context).secondText)
                    : Center(
                        child: LavkooVesselWidget(
                            product: product.id,
                            left: choice.stock,
                            height: 50)),
      );

  Widget _take(BuildContext context) => LavkooGrowWidget(
        child: taken > 0
            ? LavkooStepperWidget(
                quantity: taken,
                least: 0,
                most: choice.file == null ? choice.stock : null,
                size: 44,
                onChanged: (int quantity) =>
                    onChanged(quantity < first ? 0 : quantity),
              )
            : LavkooRoundButtonWidget(
                icon: Icons.add_rounded,
                label: getTranslated('add_one', context)!,
                onTap: () => onChanged(first),
              ),
      );
}
