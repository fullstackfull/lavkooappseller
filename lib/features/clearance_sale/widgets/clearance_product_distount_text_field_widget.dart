import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_off_field_widget.dart';

/// How much comes off a product, and whether that is a share of its price or an amount of its money.
class ClearanceProductDiscountTextFieldWidget extends StatefulWidget {
  const ClearanceProductDiscountTextFieldWidget({
    super.key,
    required this.currencyMark,
    required this.onDiscountTypeChanged,
    this.controller,
    this.errorText,
    this.textInputAction,
    this.onChanged,
    this.isClearanceDiscountAmount = false,
  });

  /// The currency the product is sold in.
  final String currencyMark;
  final TextEditingController? controller;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  /// An amount of money rather than a percentage, to begin with.
  final bool isClearanceDiscountAmount;

  /// Hears `percent` or `amount`.
  final ValueChanged<String> onDiscountTypeChanged;

  @override
  State<ClearanceProductDiscountTextFieldWidget> createState() =>
      _ClearanceProductDiscountTextFieldWidgetState();
}

class _ClearanceProductDiscountTextFieldWidgetState
    extends State<ClearanceProductDiscountTextFieldWidget> {
  late bool _isAmount = widget.isClearanceDiscountAmount;

  void _choose(bool isPercent) {
    if (isPercent != _isAmount) return;
    setState(() => _isAmount = !isPercent);
    widget.onDiscountTypeChanged(isPercent ? 'percent' : 'amount');
  }

  @override
  Widget build(BuildContext context) => LavkooOffFieldWidget(
        controller: widget.controller,
        currencyMark: widget.currencyMark,
        isPercent: !_isAmount,
        onPercent: _choose,
        fault: widget.errorText,
        onChanged: widget.onChanged,
        textInputAction: widget.textInputAction ?? TextInputAction.done,
      );
}
