import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A field whose answer is picked from a list. The list rises as a sheet, and a long one can be
/// searched.
class LavkooSelectWidget<T> extends StatelessWidget {
  const LavkooSelectWidget({
    super.key,
    required this.label,
    required this.options,
    required this.chosen,
    required this.onChosen,
    this.placeholder,
    this.isRequired = false,
    this.leadingOf,
    this.isTaken,
  });

  /// Already in the words of the reader, as are [options] and [placeholder].
  final String label;
  final Map<T, String> options;
  final T? chosen;
  final ValueChanged<T>? onChosen;
  final String? placeholder;
  final bool isRequired;

  /// What stands before the words of an option, such as a dot of its colour.
  final Widget Function(T option)? leadingOf;

  /// Whether an option was picked before and cannot be picked again.
  final bool Function(T option)? isTaken;

  static const int _fewEnoughToSee = 8;

  Future<void> _open(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await showLavkooSheet<void>(context, (_) => _Options<T>(field: this));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? words = options[chosen];
    final bool isEmpty = words == null;

    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(LavkooShape.input),
        onTap: onChosen == null ? null : () => _open(context),
        child: InputDecorator(
          isEmpty: isEmpty && placeholder == null,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 13, 0, 13),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 44, minHeight: 24),
            suffixIcon: Icon(Icons.keyboard_arrow_down_rounded,
                size: 22, color: palette.mutedText),
            label: Text.rich(TextSpan(children: <InlineSpan>[
              TextSpan(text: label),
              if (isRequired)
                TextSpan(text: ' *', style: TextStyle(color: palette.error)),
            ])),
          ),
          child: Text(words ?? placeholder ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(
                  fontSize: 14.5,
                  height: 1.4,
                  color: isEmpty ? palette.mutedText : palette.text)),
        ),
      ),
    );
  }
}

class _Options<T> extends StatefulWidget {
  const _Options({required this.field});

  final LavkooSelectWidget<T> field;

  @override
  State<_Options<T>> createState() => _OptionsState<T>();
}

class _OptionsState<T> extends State<_Options<T>> {
  String _wanted = '';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooSelectWidget<T> field = widget.field;
    final Iterable<MapEntry<T, String>> shown = field.options.entries.where(
        (MapEntry<T, String> option) =>
            option.value.toLowerCase().contains(_wanted.trim().toLowerCase()));

    return LavkooSheetWidget(
      title: field.label,
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
      child: Column(children: <Widget>[
        if (field.options.length > LavkooSelectWidget._fewEnoughToSee)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              onChanged: (String wanted) => setState(() => _wanted = wanted),
              decoration: InputDecoration(
                isDense: true,
                hintText: getTranslated('search', context),
                prefixIcon: const Icon(Icons.search_rounded, size: 22),
              ),
            ),
          ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(getTranslated('nothing_found', context) ?? '',
                style: robotoRegular.copyWith(color: palette.mutedText)),
          ),
        for (final MapEntry<T, String> option in shown) _row(palette, option),
      ]),
    );
  }

  Widget _row(LavkooPalette palette, MapEntry<T, String> option) {
    final LavkooSelectWidget<T> field = widget.field;
    final bool isTaken = field.isTaken?.call(option.key) ?? false;
    final bool isMarked = isTaken || option.key == field.chosen;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      minTileHeight: LavkooShape.touch,
      enabled: !isTaken,
      selected: isMarked,
      leading: field.leadingOf?.call(option.key),
      title: Text(option.value,
          style: (isMarked ? robotoBold : robotoRegular).copyWith(
              fontSize: 14.5,
              color: isMarked ? palette.primary : palette.text)),
      trailing: isMarked
          ? Icon(Icons.check_rounded, size: 20, color: palette.primary)
          : null,
      onTap: () {
        Navigator.pop(context);
        field.onChosen!(option.key);
      },
    );
  }
}
