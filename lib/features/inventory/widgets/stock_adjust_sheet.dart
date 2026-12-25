import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/inventory/controllers/inventory_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';

/// Correcting a stock level, with the reason it changed.
///
/// The reason is not optional here because it is not optional in the ledger: a
/// history of unexplained corrections is barely more useful than no history. The
/// direction is chosen explicitly rather than typed as a minus sign, which is
/// the kind of thing people get wrong at speed and only notice a week later.
class StockAdjustSheet extends StatefulWidget {
  final int productId;
  final String? productName;
  final int currentStock;

  const StockAdjustSheet({
    super.key,
    required this.productId,
    required this.currentStock,
    this.productName,
  });

  @override
  State<StockAdjustSheet> createState() => _StockAdjustSheetState();
}

class _StockAdjustSheetState extends State<StockAdjustSheet> {
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _isAdding = true;
  String? _reason;
  String? _refusal;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;

  /// What the level will read once this lands, shown before it does. The number
  /// people check is the result, not the change.
  int get _resulting => widget.currentStock + (_isAdding ? _quantity : -_quantity);

  Future<void> _submit(InventoryController inventory) async {
    if (_quantity <= 0 || _reason == null) return;

    final String? refusal = await inventory.adjust(
      productId: widget.productId,
      delta: _isAdding ? _quantity : -_quantity,
      reason: _reason!,
      note: _noteController.text.trim(),
    );

    if (!mounted) return;

    if (refusal == null) {
      Navigator.of(context).pop(true);
      return;
    }

    // Shown in place rather than as a snackbar over a closed sheet: the seller
    // still has the numbers in front of them and can correct the entry.
    setState(() => _refusal = refusal);
  }

  @override
  Widget build(BuildContext context) {
    final InventoryController inventory = Provider.of<InventoryController>(context);
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<String> reasons = inventory.reasons;
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, color: palette.mutedText);

    return LavkooSheetWidget(
      title: getTranslated('correct_stock', context) ?? '',
      actions: [
        LavkooBusyButtonWidget(
          text: getTranslated('apply', context) ?? '',
          isBusy: inventory.isAdjusting,
          onPressed: (_quantity <= 0 || _reason == null) ? null : () => _submit(inventory),
        ),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.productName != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(widget.productName!, maxLines: 2, overflow: TextOverflow.ellipsis, style: quiet),
          ),

        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(child: Text('${getTranslated('current_stock', context) ?? ''}: ${widget.currentStock}', style: quiet)),
          if (_quantity > 0)
            Flexible(child: Text('${getTranslated('will_become', context) ?? ''} $_resulting',
                style: robotoBold.copyWith(fontSize: 15, color: _resulting < 0 ? palette.error : palette.primary))),
        ]),
        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment<bool>(value: true, icon: const Icon(Icons.add_rounded, size: 18), label: Text(getTranslated('add', context) ?? '')),
              ButtonSegment<bool>(value: false, icon: const Icon(Icons.remove_rounded, size: 18), label: Text(getTranslated('remove', context) ?? '')),
            ],
            selected: {_isAdding},
            onSelectionChanged: (selection) => setState(() => _isAdding = selection.first),
          ),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: _quantityController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() => _refusal = null),
          decoration: InputDecoration(labelText: getTranslated('quantity', context)),
        ),
        const SizedBox(height: 18),

        LavkooFilterPartWidget(title: getTranslated('why_the_change', context)!, children: [
          for (final String reason in reasons)
            ChoiceChip(
              label: Text(getTranslated('reason_$reason', context) ?? reason),
              selected: _reason == reason,
              onSelected: (_) => setState(() => _reason = reason),
            ),
        ]),
        const SizedBox(height: 18),

        TextField(
          controller: _noteController,
          maxLength: 255,
          decoration: InputDecoration(labelText: getTranslated('note_optional', context)),
        ),
        if (_refusal != null)
          LavkooNoticeWidget(
            icon: Icons.error_outline_rounded,
            color: palette.error,
            child: Text(_refusal!),
          ),
      ]),
    );
  }
}
