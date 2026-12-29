import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Names that belong to the product, such as its authors or the sizes it comes in. Each is written, and stands in the field
/// from then on until it is taken out again. What was typed and then left counts as written.
class ProductNamesFieldWidget extends StatefulWidget {
  const ProductNamesFieldWidget({
    super.key,
    required this.label,
    required this.names,
    required this.onAdded,
    required this.onRemoved,
    this.known = const <String>[],
    this.controller,
    this.placeholder,
    this.note,
    this.fault,
    this.isRequired = false,
    this.isEndedByAComma = false,
    this.margin = const EdgeInsets.only(bottom: 16),
  });

  /// Already in the words of the reader, as are [placeholder], [note] and [fault].
  final String label;
  final List<String> names;
  final ValueChanged<String> onAdded;
  final ValueChanged<int> onRemoved;

  /// Names the shop has used before, offered while one is typed.
  final List<String> known;

  /// Where what is half typed has to outlive the field.
  final TextEditingController? controller;
  final String? placeholder;
  final String? note;
  final String? fault;
  final bool isRequired;

  /// A comma ends a name, for names in which none can stand.
  final bool isEndedByAComma;
  final EdgeInsetsGeometry margin;

  @override
  State<ProductNamesFieldWidget> createState() =>
      _ProductNamesFieldWidgetState();
}

class _ProductNamesFieldWidgetState extends State<ProductNamesFieldWidget> {
  static const int _offered = 6;

  late final TextEditingController _typed =
      widget.controller ?? TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _isThereAlready = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_whenLeft);
  }

  @override
  void dispose() {
    _focus.dispose();
    if (widget.controller == null) _typed.dispose();
    super.dispose();
  }

  void _whenLeft() {
    if (!_focus.hasFocus) _add(_typed.text);
    setState(() {});
  }

  static final RegExp _commas = RegExp('[,،]');

  void _typing(String written) {
    if (widget.isEndedByAComma && _commas.hasMatch(written)) {
      written.split(_commas).forEach(_add);
    } else {
      setState(() => _isThereAlready = false);
    }
  }

  void _add(String written) {
    final String name = written.trim();
    if (name.isEmpty) return;

    final bool isThere = widget.names.contains(name);
    setState(() => _isThereAlready = isThere);
    if (isThere) return;

    _typed.clear();
    LavkooHaptics.selection();
    widget.onAdded(name);
  }

  Iterable<String> get _suggestions {
    final String typed = _typed.text.trim().toLowerCase();

    return widget.known
        .where((String name) =>
            !widget.names.contains(name) && name.toLowerCase().contains(typed))
        .take(_offered);
  }

  @override
  Widget build(BuildContext context) => LavkooFieldWidget(
        name: widget.label,
        isRequired: widget.isRequired,
        note: widget.note,
        margin: widget.margin,
        fault: _isThereAlready
            ? getTranslated('it_is_there_already', context)
            : widget.fault,
        child: LavkooGrowWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.names.isNotEmpty) ...<Widget>[
                _written(context),
                const SizedBox(height: 8),
              ],
              _field(context),
              if (_focus.hasFocus && _suggestions.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                  for (final String name in _suggestions)
                    LavkooChipWidget(
                      label: name,
                      icon: Icons.add_rounded,
                      isChosen: null,
                      does: getTranslated('add', context),
                      onTap: () => _add(name),
                    ),
                ]),
              ],
            ],
          ),
        ),
      );

  Widget _written(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
        for (final (int place, String name) in widget.names.indexed)
          LavkooChipWidget(
            label: name,
            icon: Icons.close_rounded,
            isChosen: null,
            does: getTranslated('delete', context),
            onTap: () => widget.onRemoved(place),
          ),
      ]);

  Widget _field(BuildContext context) => TextField(
        controller: _typed,
        focusNode: _focus,
        textInputAction: TextInputAction.done,
        onChanged: _typing,
        onSubmitted: (String name) {
          _add(name);
          _focus.requestFocus();
        },
        decoration: InputDecoration(
          isDense: true,
          hintText: widget.placeholder,
          suffixIcon: IconButton(
            tooltip: getTranslated('add', context),
            onPressed: () => _add(_typed.text),
            icon: Icon(Icons.add_circle_rounded,
                color: _typed.text.trim().isEmpty
                    ? LavkooPalette.of(context).mutedText
                    : LavkooPalette.of(context).primary),
          ),
        ),
      );
}
