import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/features/address/controllers/address_places_controller.dart';
import 'package:syriacosmeticsmanger/features/address/models/address_place_models.dart';
import 'package:syriacosmeticsmanger/features/address/widgets/place_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where an address lies, asked as its country has it: the country, then the levels of that country, then the parts it is completed by. It
/// stands in the address of an order and in the form of a new customer, and only where the shop serves its places.
class PlacesOfAnAddressWidget extends StatefulWidget {
  const PlacesOfAnAddressWidget({
    super.key,
    required this.places,
    required this.country,
    required this.city,
    required this.postcode,
    required this.district,
    required this.nationalAddress,
  });

  final AddressPlacesController places;

  /// What the page writes into its label and keeps: the names of the country and the city among them.
  final TextEditingController country;
  final TextEditingController city;
  final TextEditingController postcode;
  final TextEditingController district;
  final TextEditingController nationalAddress;

  @override
  State<PlacesOfAnAddressWidget> createState() =>
      _PlacesOfAnAddressWidgetState();
}

class _PlacesOfAnAddressWidgetState extends State<PlacesOfAnAddressWidget> {
  String? _thanks;

  AddressPlacesController get _places => widget.places;

  @override
  void initState() {
    super.initState();
    _places.addListener(_nameTheCountry);
  }

  @override
  void dispose() {
    _places.removeListener(_nameTheCountry);
    super.dispose();
  }

  void _nameTheCountry() {
    final String name = _places.countryName;
    if (name.isNotEmpty) widget.country.text = name;
  }

  String _said(String key) => getTranslated(key, context)!;

  void _chooseCountry(String code) {
    if (code == _places.country) return;
    for (final TextEditingController written in <TextEditingController>[
      widget.city,
      widget.postcode,
      widget.district,
      widget.nationalAddress,
    ]) {
      written.clear();
    }
    _thanks = null;
    _places.chooseCountry(code);
  }

  /// A district belongs to the city it was written for.
  void _choose(AddressPlace place) {
    final int? before = _places.town?.id;
    _places.choose(place);
    _thanks = null;
    if (before != null && before != _places.town?.id) widget.district.clear();
    widget.city.text = _places.cityName ?? '';
  }

  void _setMissing() {
    _places.setMissing(!_places.isMissing);
    widget.city.text = _places.cityName ?? '';
  }

  Future<void> _propose() async {
    final String name = widget.city.text.trim();
    if (name.isEmpty) return;
    String said;
    try {
      said = await _places.propose(name) ?? _said('missing_area_noted');
    } catch (_) {
      said = _said('places_did_not_come');
    }
    if (mounted) setState(() => _thanks = said);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _places,
        builder: (BuildContext context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_places.countries.isNotEmpty) _country(),
              ...switch (_places.are) {
                PlacesAre.onTheirWay => const <Widget>[
                    LavkooBonesWidget(
                        height: 52,
                        count: 2,
                        padding: EdgeInsets.only(bottom: 16)),
                  ],
                PlacesAre.outOfReach => <Widget>[_outOfReach()],
                PlacesAre.here => _fields(),
              },
            ]),
      );

  Widget _asked({
    required String label,
    required String? value,
    required VoidCallback? onTap,
    required bool isRequired,
    String? missing,
    String placeholder = 'choose_one',
    IconData icon = Icons.keyboard_arrow_down_rounded,
  }) =>
      FormField<String>(
        // Another country has another level in its place, with nothing wrong in it yet.
        key: ValueKey<String>('${_places.country}-$label'),
        validator: (_) => isRequired && value == null ? missing : null,
        builder: (FormFieldState<String> field) => LavkooTapFieldWidget(
            label: label,
            value: value,
            placeholder: _said(placeholder),
            icon: icon,
            isRequired: isRequired,
            isNamedAbove: true,
            fault: value == null ? field.errorText : null,
            onTap: onTap),
      );

  Widget _country() {
    final Map<String, String> names = <String, String>{
      for (final DeliveryCountry country in _places.countries)
        country.code: country.name,
    };

    return FormField<String>(
      validator: (_) => names.containsKey(_places.country)
          ? null
          : _said('country_is_required'),
      builder: (FormFieldState<String> field) => LavkooSelectWidget<String>(
          label: _said('country'),
          options: names,
          chosen: _places.country,
          placeholder: _said('choose_one'),
          isRequired: true,
          isNamedAbove: true,
          fault: names.containsKey(_places.country) ? null : field.errorText,
          onChosen: _chooseCountry),
    );
  }

  /// The address cannot be kept meanwhile: what it lies in would be lost in silence.
  Widget _outOfReach() => FormField<bool>(
        validator: (_) => _said('places_did_not_come'),
        builder: (FormFieldState<bool> field) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _words(_said('places_did_not_come'), isWarning: field.hasError),
              OutlinedButton(
                  onPressed: _places.askAgain, child: Text(_said('retry'))),
              const SizedBox(height: 16),
            ]),
      );

  Widget _words(String words, {bool isWarning = false}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
        child: Text(words,
            style: LavkooType.note.copyWith(
                height: 1.5,
                color: isWarning ? palette.error : palette.secondText)),
      ),
    );
  }

  List<Widget> _fields() {
    final AddressFormOfACountry form = _places.form;

    return <Widget>[
      if (!form.mayDeliver)
        _words(_said('no_delivery_to_this_country'), isWarning: true),
      if (form.hasPlaces) ...<Widget>[
        if (form.levels.length > 1)
          _asked(
              label: _said('find_your_area'),
              value: null,
              isRequired: false,
              placeholder: 'find_your_area_hint',
              icon: Icons.search_rounded,
              onTap: _search),
        for (final (int at, AddressLevel level) in form.levels.indexed)
          _level(at, level),
        if (_places.isPutAway)
          _words(_said('place_is_offered_no_more'), isWarning: true),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
              onPressed: _setMissing,
              child: Text(_said('my_area_is_not_listed'))),
        ),
        if (_places.isMissing)
          _words(_said(_places.isCityWritten
              ? 'write_your_area_yourself'
              : 'choose_what_your_area_lies_in')),
      ],
      if (_places.isCityWritten) ...<Widget>[
        _written(widget.city,
            name: _said(_places.isMissing && form.hasPlaces
                ? 'name_of_the_missing_area'
                : 'city'),
            isRequired: true,
            fault: (String written) =>
                written.isEmpty ? _said('city_is_required') : null),
        if (form.hasPlaces && form.mayPropose)
          if (_thanks case final String thanks?)
            _words(thanks)
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: OutlinedButton(
                  onPressed: _propose,
                  child: Text(_said('tell_the_shop_it_is_missing'))),
            ),
      ],
      if (form.district.isShown)
        _written(widget.district,
            name: form.district.label ?? _said('address_district')),
      if (form.postcode.isShown)
        _formed(form.postcode, widget.postcode,
            name: 'zip_code', wrong: 'postcode_looks_wrong'),
      if (form.nationalAddress.isShown)
        _formed(form.nationalAddress, widget.nationalAddress,
            name: 'national_address', wrong: 'national_address_looks_wrong'),
    ];
  }

  Future<void> _search() async => _take(await PlaceSheetWidget.open(
      context,
      PlaceSheetWidget(
        title: _said('find_your_area'),
        fewestLetters: 2,
        tellsWhereItLies: true,
        ask: (String words, String? after) => _places.source
            .places(country: _places.country, words: words, after: after),
      )));

  void _take(AddressPlace? place) {
    if (place != null && mounted) _choose(place);
  }

  Widget _level(int at, AddressLevel level) {
    final bool isLast = at == _places.form.levels.length - 1;

    return _asked(
      label: level.label,
      value: isLast && _places.isPutAway ? null : _places.chosen[at]?.name,
      isRequired: level.isRequired || !_places.isMissing,
      missing: _said('choose_one'),
      onTap: !_places.mayBeChosen(at)
          ? null
          : () async => _take(await PlaceSheetWidget.open(
              context,
              PlaceSheetWidget(
                title: level.label,
                chosen: _places.chosen[at],
                ask: (String words, String? after) => _places.source.places(
                    country: _places.country,
                    parentId: _places.parentOf(at),
                    level: level.level,
                    words: words,
                    after: after),
              ))),
    );
  }

  Widget _written(TextEditingController text,
          {required String name,
          bool isRequired = false,
          bool isFromTheLeft = false,
          String? Function(String written)? fault}) =>
      LavkooFieldWidget(
        name: name,
        isRequired: isRequired,
        child: TextFormField(
          key: ValueKey<String>('${_places.country}-$name'),
          controller: text,
          textInputAction: TextInputAction.next,
          textDirection: isFromTheLeft ? TextDirection.ltr : null,
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(isFromTheLeft ? 14 : 120)
          ],
          validator: (String? written) => fault?.call(written?.trim() ?? ''),
        ),
      );

  /// A part that is looked at for its form alone.
  Widget _formed(AddressPart part, TextEditingController text,
          {required String name, required String wrong}) =>
      _written(text,
          name: _said(name),
          isRequired: part.isRequired,
          isFromTheLeft: true,
          fault: (String written) => written.isEmpty
              ? (part.isRequired ? _said(wrong) : null)
              : (part.pattern?.hasMatch(written) ?? true)
                  ? null
                  : _said(wrong));
}
