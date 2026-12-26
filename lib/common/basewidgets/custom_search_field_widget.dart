import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: [
      Expanded(
        child: TextField(
          controller: widget.controller,
          textInputAction: TextInputAction.search,
          style: robotoRegular.copyWith(fontSize: 14.5, color: palette.text),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintMaxLines: 1,
            isDense: true,
            fillColor: palette.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            prefixIcon: IconButton(
              tooltip: getTranslated('search', context),
              onPressed: () => widget.iconPressed(),
              icon: Icon(Icons.search_rounded, color: palette.primary, size: 22),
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
        child: LavkooIconButtonWidget(
          icon: Icons.tune_rounded,
          label: getTranslated('filter_data', context) ?? '',
          onTap: widget.filterAction as void Function()?,
        ),
      ),
    ]);
  }
}
