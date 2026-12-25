import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// How much comes off a product, and whether that is a share of its price or an amount of its money.
class ClearanceProductDiscountTextFieldWidget extends StatefulWidget {
  const ClearanceProductDiscountTextFieldWidget({
    super.key,
    required this.currencyMark,
    required this.onDiscountTypeChanged,
    this.controller,
    this.hintText,
    this.errorText,
    this.textInputAction,
    this.onChanged,
    this.isClearanceDiscountAmount = false,
  });

  /// The currency the product is sold in.
  final String currencyMark;
  final TextEditingController? controller;
  final String? hintText;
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

  void _choose(bool isAmount) {
    if (isAmount == _isAmount) return;
    setState(() => _isAmount = isAmount);
    widget.onDiscountTypeChanged(isAmount ? 'amount' : 'percent');
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle mark =
        robotoBold.copyWith(fontSize: 14.5, color: palette.text);

    return TextFormField(
      controller: widget.controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
      ],
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: widget.hintText,
        errorText: widget.errorText,
        errorMaxLines: 2,
        suffixIcon: PopupMenuButton<bool>(
          tooltip: getTranslated('discount_type', context),
          onSelected: _choose,
          itemBuilder: (_) => <PopupMenuEntry<bool>>[
            PopupMenuItem<bool>(value: false, child: Text('%', style: mark)),
            PopupMenuItem<bool>(
                value: true, child: Text(widget.currencyMark, style: mark)),
          ],
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 14),
            child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
              Text(_isAmount ? widget.currencyMark : '%', style: mark),
              const SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down_sharp,
                  size: 20, color: palette.mutedText),
            ]),
          ),
        ),
      ),
    );
  }
}
