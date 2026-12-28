import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/controllers/inventory_controller.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Corrects how much there is of a product, with the reason. What there is now and what there will be stand beside each
/// other as two bottles, and the second one moves with the number: the result is what people check, not the change.
class StockAdjustSheet extends StatefulWidget {
  const StockAdjustSheet({
    super.key,
    required this.productId,
    required this.currentStock,
    this.productName,
  });

  final int productId;
  final String? productName;
  final int currentStock;

  @override
  State<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends State<StockAdjustSheet> {
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _isAdding = true;
  String? _reason;
  bool _wasTried = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;

  int get _change => _isAdding ? _quantity : -_quantity;

  int get _resulting => widget.currentStock + _change;

  bool _isWhole() {
    setState(() => _wasTried = true);

    return _quantity > 0 && _reason != null;
  }

  Future<String?> _correct() => context.read<InventoryController>().adjust(
        productId: widget.productId,
        delta: _change,
        reason: _reason!,
        note: _noteController.text.trim(),
      );

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('correct_stock', context)!,
        about: (BuildContext context, bool isDone) => _bottles(context, isDone),
        action: getTranslated('apply', context)!,
        mayGo: _isWhole,
        filled: (_change, _reason),
        onDeed: _correct,
        done: getTranslated('stock_was_corrected', context)!,
        refused: getTranslated('stock_was_not_corrected', context)!,
        strip: LavkooStrip.bottleLevel,
        child: _form(context),
      );

  Widget _bottles(BuildContext context, bool isDone) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(children: <Widget>[
        if (widget.productName != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: LavkooNameText(widget.productName!,
                style: LavkooType.label.copyWith(color: palette.secondText)),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
                child: _Bottle(
                    product: widget.productId,
                    pieces: widget.currentStock,
                    word: 'current_stock',
                    isQuiet: true)),
            Padding(
              padding: const EdgeInsets.only(bottom: 66),
              child: Column(children: <Widget>[
                LavkooFigureText(
                    _quantity == 0
                        ? '0'
                        : _isAdding
                            ? '+$_quantity'
                            : '-$_quantity',
                    size: 24,
                    color: _quantity == 0
                        ? palette.mutedText
                        : _isAdding
                            ? palette.success
                            : palette.warning),
                Icon(Icons.arrow_forward_rounded,
                    size: 22, color: palette.mutedText),
              ]),
            ),
            Expanded(
                child: _Bottle(
                    product: widget.productId,
                    pieces: _resulting,
                    word: 'will_become',
                    isQuiet: false)),
          ],
        ),
      ]),
    );
  }

  Widget _form(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<String> reasons = context.watch<InventoryController>().reasons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooSegmentsWidget<bool>(
          segments: <bool, String>{
            true: getTranslated('add', context)!,
            false: getTranslated('remove', context)!,
          },
          chosen: _isAdding,
          onChosen: (bool isAdding) => setState(() => _isAdding = isAdding),
        ),
        const SizedBox(height: 16),
        LavkooFieldWidget(
          name: getTranslated('quantity', context)!,
          isRequired: true,
          child: TextFormField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly
            ],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: '0',
              errorText: _wasTried && _quantity == 0
                  ? getTranslated('quantity_is_missing', context)
                  : null,
            ),
          ),
        ),
        Text(getTranslated('why_the_change', context)!,
            style: LavkooType.label.copyWith(color: palette.text)),
        const SizedBox(height: 8),
        LavkooChoicesWidget<String?>(
          padding: EdgeInsets.zero,
          clipBehavior: Clip.none,
          choices: <String?, String>{
            for (final String reason in reasons)
              reason: getTranslated('reason_$reason', context)!,
          },
          chosen: _reason,
          onChosen: (String? reason) => setState(() => _reason = reason),
        ),
        if (_wasTried && _reason == null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(getTranslated('reason_is_missing', context)!,
                style: LavkooType.note.copyWith(color: palette.error)),
          ),
        const SizedBox(height: 18),
        LavkooFieldWidget(
          name: getTranslated('note_optional', context)!,
          margin: EdgeInsets.zero,
          child: TextFormField(
            controller: _noteController,
            maxLength: 255,
            minLines: 1,
            maxLines: 3,
          ),
        ),
      ],
    );
  }
}

class _Bottle extends StatelessWidget {
  const _Bottle({
    required this.product,
    required this.pieces,
    required this.word,
    required this.isQuiet,
  });

  final int product;
  final int pieces;
  final String word;

  /// How it was, beside how it will be.
  final bool isQuiet;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(children: <Widget>[
        Opacity(
          opacity: isQuiet ? .55 : 1,
          child: LavkooVesselWidget(
              product: product, left: pieces, height: isQuiet ? 74 : 98),
        ),
        const SizedBox(height: 6),
        LavkooFigureText(pieces.grouped,
            size: isQuiet ? 26 : 38,
            color: pieces < 0
                ? palette.error
                : isQuiet
                    ? palette.secondText
                    : palette.text),
        Text(getTranslated(word, context)!,
            textAlign: TextAlign.center,
            style: LavkooType.small.copyWith(color: palette.mutedText)),
      ]),
    );
  }
}
