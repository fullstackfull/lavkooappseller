import 'dart:async';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// The dial code before a number, with the flag of its country; touched, it opens a sheet of countries to choose another from.
class CodePickerWidget extends StatefulWidget {
  const CodePickerWidget({
    super.key,
    this.onChanged,
    this.initialSelection,
    this.favorite = const <String>[],
    this.textStyle,
    this.padding = const EdgeInsets.all(8),
    this.showFlag = true,
    this.showFlagMain,
    this.showDropDownButton = false,
  });

  final ValueChanged<CountryCode>? onChanged;

  /// A country by its two letters, its dial code or its name.
  final String? initialSelection;

  /// The countries that stand first in the sheet, written the same three ways.
  final List<String> favorite;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry padding;
  final bool showFlag;

  /// Whether the flag stands before the code as well, where that differs from [showFlag].
  final bool? showFlagMain;
  final bool showDropDownButton;

  @override
  State<CodePickerWidget> createState() => _CodePickerWidgetState();
}

class _CodePickerWidgetState extends State<CodePickerWidget> {
  static final List<CountryCode> _known = <CountryCode>[
    for (final Map<String, String> country in codes)
      CountryCode.fromJson(country)
  ];

  late CountryCode _chosen = _countryOf(widget.initialSelection);

  @override
  void didUpdateWidget(CodePickerWidget before) {
    super.didUpdateWidget(before);
    if (before.initialSelection != widget.initialSelection) {
      _chosen = _countryOf(widget.initialSelection);
    }
  }

  static bool _isMeant(CountryCode country, String by) =>
      country.dialCode == by ||
      country.code?.toUpperCase() == by.toUpperCase() ||
      country.name?.toUpperCase() == by.toUpperCase();

  static CountryCode _countryOf(String? by) => _known.firstWhere(
      (CountryCode country) => by != null && _isMeant(country, by),
      orElse: () => _known.first);

  Future<void> _choose() async {
    final CountryCode? country = await showLavkooSheet<CountryCode>(
        context,
        (_) => _CountriesSheet(
              chosen: _chosen,
              countries: <CountryCode>[
                for (final CountryCode country in _known)
                  if (_isFavourite(country)) country,
                for (final CountryCode country in _known)
                  if (!_isFavourite(country)) country,
              ],
            ));
    if (country == null || !mounted) return;
    setState(() => _chosen = country);
    widget.onChanged?.call(country);
  }

  bool _isFavourite(CountryCode country) =>
      widget.favorite.any((String by) => _isMeant(country, by));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TextButton(
      style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: const Size(LavkooShape.touch, LavkooShape.touch)),
      onPressed: _choose,
      child: Padding(
        padding: widget.padding,
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          if (widget.showFlagMain ?? widget.showFlag) ...<Widget>[
            _FlagOfACountry(_chosen, width: 28),
            const SizedBox(width: 9),
          ],
          Text(_chosen.dialCode ?? '',
              textDirection: TextDirection.ltr,
              style: widget.textStyle ??
                  LavkooType.label.copyWith(color: palette.text)),
          if (widget.showDropDownButton)
            Icon(Icons.expand_more_rounded,
                size: 22, color: palette.secondText),
        ]),
      ),
    );
  }
}

/// Every country with its flag, its name in the language of the reader and its dial code; those of the shop first.
class _CountriesSheet extends StatefulWidget {
  const _CountriesSheet({required this.chosen, required this.countries});

  final CountryCode chosen;
  final List<CountryCode> countries;

  @override
  State<_CountriesSheet> createState() => _CountriesSheetState();
}

class _CountriesSheetState extends State<_CountriesSheet> {
  final TextEditingController _search = TextEditingController();
  CountryLocalizations? _names;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_readTheNames(Localizations.localeOf(context)));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _readTheNames(Locale language) async {
    final CountryLocalizations names = CountryLocalizations(language);
    await names.load();
    if (mounted) setState(() => _names = names);
  }

  /// In the language of the reader; until that is read, as the country writes itself.
  String _nameOf(CountryCode country) =>
      _names?.translate(country.code) ?? country.name ?? '';

  List<CountryCode> _found() {
    final String typed = _search.text.trim().toLowerCase();

    return <CountryCode>[
      for (final CountryCode country in widget.countries)
        if (typed.isEmpty ||
            <String?>[
              _nameOf(country),
              country.name,
              country.dialCode,
              country.code
            ].any((String? by) => (by ?? '').toLowerCase().contains(typed)))
          country,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final List<CountryCode> found = _found();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .74,
      child: Column(children: <Widget>[
        LavkooSheetHeadWidget(title: getTranslated('choose_country', context)!),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: CustomSearchFieldWidget(
            controller: _search,
            hint: getTranslated('search', context),
            prefix: Images.iconsSearch,
            onChanged: (_) => setState(() {}),
            iconPressed: () {},
          ),
        ),
        Expanded(
          child: found.isEmpty
              ? Center(
                  child: Text(getTranslated('nothing_of_this_name', context)!,
                      style: LavkooType.note.copyWith(
                          color: LavkooPalette.of(context).mutedText)))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 20),
                  itemExtent: 56,
                  itemCount: found.length,
                  itemBuilder: (BuildContext context, int at) =>
                      _row(context, found[at]),
                ),
        ),
      ]),
    );
  }

  Widget _row(BuildContext context, CountryCode country) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isChosen = country.code == widget.chosen.code;

    return Semantics(
      button: true,
      selected: isChosen,
      child: InkWell(
        onTap: () => Navigator.pop(context, country),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(spacing: 14, children: <Widget>[
            _FlagOfACountry(country, width: 34),
            Expanded(
              child: Text(_nameOf(country),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.words(
                      15,
                      isChosen ? FontWeight.w800 : FontWeight.w600,
                      palette.text)),
            ),
            Text('\u2066${country.dialCode}\u2069',
                style: LavkooType.words(
                    14,
                    FontWeight.w600,
                    isChosen ? palette.text : palette.secondText)),
            SizedBox(
              width: 22,
              child: isChosen
                  ? Icon(Icons.check_circle, size: 22, color: palette.accent)
                  : null,
            ),
          ]),
        ),
      ),
    );
  }
}

class _FlagOfACountry extends StatelessWidget {
  const _FlagOfACountry(this.country, {required this.width});

  final CountryCode country;
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.asset(country.flagUri!,
              package: 'country_code_picker', width: width),
        ),
      );
}
