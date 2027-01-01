import 'dart:async';

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/address/models/address_place_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The places of one level, a page at a time: what is looked for is written over them and asked of the shop, and the next page is fetched as the
/// list nears its end. A page that did not come says so, with a way to ask again, and is never shown as an empty list.
class PlaceSheetWidget extends StatefulWidget {
  const PlaceSheetWidget({
    super.key,
    required this.title,
    required this.ask,
    this.chosen,
    this.tellsWhereItLies = false,
    this.fewestLetters = 0,
  });

  final String title;
  final Future<AddressPlacePage> Function(String words, String? after) ask;
  final AddressPlace? chosen;

  /// Whether a row says what its place lies in: where the list goes over more than one of them.
  final bool tellsWhereItLies;

  /// How many letters have to be written before the shop is asked.
  final int fewestLetters;

  static Future<AddressPlace?> open(
      BuildContext context, PlaceSheetWidget sheet) {
    FocusManager.instance.primaryFocus?.unfocus();

    return showLavkooSheet<AddressPlace>(context, (_) => sheet);
  }

  @override
  State<PlaceSheetWidget> createState() => _PlaceSheetWidgetState();
}

class _PlaceSheetWidgetState extends State<PlaceSheetWidget> {
  static const Duration _whileWriting = Duration(milliseconds: 300);

  final List<AddressPlace> _places = <AddressPlace>[];
  Timer? _writing;
  String _words = '';
  String? _next;
  NoPlaces _whyNone = NoPlaces.notFound;
  bool _isAsking = false;
  bool _isCut = false;
  int _asked = 0;

  bool get _isTooShort => _words.length < widget.fewestLetters;

  @override
  void initState() {
    super.initState();
    if (!_isTooShort) _ask(null);
  }

  @override
  void dispose() {
    _writing?.cancel();
    super.dispose();
  }

  void _write(String written) {
    _writing?.cancel();
    _writing = Timer(_whileWriting, () {
      if (!mounted || written.trim() == _words) return;
      _words = written.trim();
      if (!_isTooShort) {
        _ask(null);
        return;
      }
      _asked++;
      setState(() {
        _places.clear();
        _isAsking = _isCut = false;
      });
    });
  }

  Future<void> _ask(String? after) async {
    final int mine = ++_asked;
    setState(() {
      _isAsking = true;
      _isCut = false;
      if (after == null) {
        _places.clear();
        _next = null;
      }
    });
    try {
      final AddressPlacePage page = await widget.ask(_words, after);
      if (!mounted || mine != _asked) return;
      final Set<int> known = <int>{
        for (final AddressPlace place in _places) place.id
      };
      setState(() {
        _places.addAll(
            page.places.where((AddressPlace place) => known.add(place.id)));
        _next = page.next;
        _whyNone = page.whyNone;
        _isAsking = false;
      });
    } catch (_) {
      if (!mounted || mine != _asked) return;
      setState(() {
        _isAsking = false;
        _isCut = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: widget.title,
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
      child: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: TextField(
            autofocus: widget.fewestLetters > 0,
            onChanged: _write,
            decoration: InputDecoration(
              isDense: true,
              hintText: getTranslated('find_your_area_hint', context),
              hintMaxLines: 1,
              prefixIcon: const Icon(Icons.search_rounded, size: 22),
            ),
          ),
        ),
        if (!_isTooShort) ...<Widget>[
          if (_places.isEmpty && !_isAsking && !_isCut) _none(palette),
          for (final AddressPlace place in _places) _row(palette, place),
          _end(palette),
        ],
      ]),
    );
  }

  Widget _none(LavkooPalette palette) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
            getTranslated(
                switch (_whyNone) {
                  NoPlaces.notFound => 'no_place_is_called',
                  NoPlaces.notLoaded => 'places_are_not_loaded',
                  NoPlaces.noSuchLevel => 'country_has_no_such_level',
                },
                context)!,
            textAlign: TextAlign.center,
            style: LavkooType.note.copyWith(color: palette.mutedText)),
      );

  Widget _row(LavkooPalette palette, AddressPlace place) {
    final bool isChosen = place.id == widget.chosen?.id;
    final String about = <String>[
      if (place.otherName != place.name) place.otherName,
      if (widget.tellsWhereItLies)
        place.path.map((AddressPlace above) => above.name).join(' › '),
    ].where((String words) => words.isNotEmpty).join(' · ');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      minTileHeight: LavkooShape.touch,
      selected: isChosen,
      title: Text(place.name,
          style: LavkooType.words(
              14.5,
              isChosen ? FontWeight.w700 : FontWeight.w500,
              isChosen ? palette.primary : palette.text)),
      subtitle: about.isEmpty
          ? null
          : Text(about,
              style: LavkooType.note.copyWith(color: palette.mutedText)),
      trailing: isChosen
          ? Icon(Icons.check_rounded, size: 20, color: palette.primary)
          : null,
      onTap: () => Navigator.pop(context, place),
    );
  }

  /// The end of what came: more of it on a touch, its shape while it is on its way, or that it was cut.
  Widget _end(LavkooPalette palette) {
    if (_isAsking) {
      return const LavkooBonesWidget(height: 44, count: 3);
    }
    if (!_isCut && _next == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(children: <Widget>[
        if (_isCut)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(getTranslated('places_did_not_come', context)!,
                textAlign: TextAlign.center,
                style: LavkooType.note.copyWith(color: palette.text)),
          ),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => _ask(_places.isEmpty ? null : _next),
            child: Text(getTranslated(_isCut ? 'retry' : 'see_more', context)!),
          ),
        ),
      ]),
    );
  }
}
