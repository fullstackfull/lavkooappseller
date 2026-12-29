import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A figure the cashier writes, large enough to be read from an arm's length. A touch takes hold of the whole of it, so
/// that the next figure takes its place.
class FigureFieldWidget extends StatelessWidget {
  const FigureFieldWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.hintText,
    this.textInputType = TextInputType.number,
    this.textInputAction = TextInputAction.done,
    this.isAmount = false,
    this.inputFormatters,
    this.maxSize,
    this.isEnabled = true,
    this.edge,
    this.size = 32,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;

  /// What stands in the empty field: a figure in the letters of figures, or words in their own.
  final String? hintText;
  final TextInputType textInputType;
  final TextInputAction textInputAction;

  /// Money of no market in particular: digits and points, on a keyboard that has a point.
  final bool isAmount;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxSize;

  /// Without it, the figure is only shown.
  final bool isEnabled;

  /// Around it, while something is wrong with the figure.
  final Color? edge;
  final double size;

  static final RegExp _figure = RegExp(r'^[0-9.]+$');
  static const double _side = 12;

  void _takeHold() => controller.selection =
      TextSelection(baseOffset: 0, extentOffset: controller.text.length);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) => ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, _) =>
            _field(context, _sizeIn(room.maxWidth)),
      ),
    );
  }

  /// A long figure is written smaller, so that it is never cut.
  double _sizeIn(double width) {
    const double wideness = .64;
    final int letters = max(controller.text.length, 1);

    return min(size, (width - 2 * _side) / (letters * wideness));
  }

  Widget _field(BuildContext context, double fitting) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: isEnabled,
      maxLines: 1,
      maxLength: maxSize,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textInputAction: textInputAction,
      keyboardType: isAmount
          ? const TextInputType.numberWithOptions(decimal: true)
          : textInputType,
      inputFormatters: inputFormatters ??
          (isAmount
              ? <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp('[0-9.]'))
                ]
              : null),
      style: LavkooType.figure(fitting, color: palette.text),
      strutStyle: StrutStyle.fromTextStyle(LavkooType.figure(size),
          forceStrutHeight: true),
      cursorColor: palette.accent,
      onTap: _takeHold,
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        filled: isEnabled,
        counterText: '',
        hintText: hintText,
        hintStyle: _figure.hasMatch(hintText ?? '')
            ? LavkooType.figure(size, color: palette.mutedText)
            : LavkooType.label.copyWith(color: palette.mutedText),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: _side, vertical: 10),
        disabledBorder: InputBorder.none,
        enabledBorder: LavkooShape.field(
            edge ?? palette.strongBorder, edge == null ? 1 : 1.6),
        focusedBorder: LavkooShape.field(edge ?? palette.accent, 1.6),
      ),
    );
  }
}
