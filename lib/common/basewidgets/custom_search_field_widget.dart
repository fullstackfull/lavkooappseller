import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';

class CustomSearchFieldWidget extends StatefulWidget {
  final TextEditingController? controller;
  final String? hint;
  final String prefix;
  final Function iconPressed;
  final Function(String text)? onSubmit;
  final Function? onChanged;
  final Function? filterAction;
  final bool isFilter;

  /// While a search is on, the way to leave it.
  final VoidCallback? onClear;
  const CustomSearchFieldWidget({super.key,
    required this.controller,
    required this.hint,
    required this.prefix,
    required this.iconPressed,
    this.onSubmit,
    this.onChanged,
    this.filterAction,
    this.isFilter = false,
    this.onClear,
  });

  @override
  State<CustomSearchFieldWidget> createState() => _CustomSearchFieldWidgetState();
}

class _CustomSearchFieldWidgetState extends State<CustomSearchFieldWidget> {
  static OutlineInputBorder _line(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(LavkooShape.touch / 2),
      borderSide: BorderSide(color: color, width: width));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: [
      Expanded(
        child: TextField(
          controller: widget.controller,
          textInputAction: TextInputAction.search,
          style: LavkooType.note.copyWith(color: palette.text),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintMaxLines: 1,
            isDense: true,
            fillColor: palette.fill,
            border: _line(palette.border),
            enabledBorder: _line(palette.border),
            focusedBorder: _line(palette.accent, 1.5),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            prefixIcon: IconButton(
              tooltip: getTranslated('search', context),
              onPressed: () => widget.iconPressed(),
              icon: Icon(Icons.search_rounded, color: palette.mutedText, size: 21),
            ),
            suffixIcon: widget.onClear == null ? null : IconButton(
              tooltip: getTranslated('clear', context),
              onPressed: widget.onClear,
              icon: Icon(Icons.close_rounded, color: palette.mutedText, size: 20),
            ),
          ),
          onSubmitted: widget.onSubmit,
          onChanged: widget.onChanged as void Function(String)?,
        ),
      ),
      if (widget.isFilter) Padding(
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: LavkooRoundButtonWidget(
          icon: Icons.tune_rounded,
          label: getTranslated('filter_data', context) ?? '',
          size: LavkooShape.touch,
          onTap: widget.filterAction as void Function()?,
        ),
      ),
    ]);
  }
}
