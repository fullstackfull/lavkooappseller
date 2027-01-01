import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/address/models/address_place_models.dart';
import 'package:syriacosmeticsmanger/features/address/repositories/address_places_repository.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

enum PlacesAre { onTheirWay, here, outOfReach }

/// The places of one form of an address, for as long as the form is open: the country, the levels it has, and what was chosen on each.
class AddressPlacesController with ChangeNotifier {
  AddressPlacesController({required this.source});

  final AddressPlacesSource source;

  /// Null where the shop does not serve its places.
  static AddressPlacesController? where(BuildContext context) {
    final source = context.read<AddressPlacesSource?>();
    final isServed =
        context.read<SplashController>().configModel?.offersPlaces ?? false;

    return isServed && source != null
        ? AddressPlacesController(source: source)
        : null;
  }

  /// What the shop keeps of the place beside the city and the postcode. A part the country does not have is left out.
  Map<String, Object> toBeKept(
      {required String district, required String nationalAddress}) {
    final parts = <String, String>{
      'country': countryName,
      if (_form.district.isShown) 'district': district.trim(),
      if (_form.nationalAddress.isShown)
        'national_address': nationalAddress.trim().toUpperCase(),
    };

    return {
      for (final MapEntry(:key, :value) in parts.entries)
        if (value.isNotEmpty) key: value,
      if (regionId case final int id) 'region_id': id,
      if (cityId case final int id) 'city_id': id,
      if (placeId case final int id) 'place_id': id,
    };
  }

  PlacesAre _are = PlacesAre.onTheirWay;
  AddressFormOfACountry _form = const AddressFormOfACountry();
  List<DeliveryCountry> _countries = const [];
  List<AddressPlace?> _chosen = const [];
  String _country = '';
  bool _isMissing = false;
  bool _isPutAway = false;
  bool _isGone = false;
  int _asked = 0;

  /// The last place of the address that is opened, and what it is to be found by when the shop is asked again.
  int? _opensAt;

  PlacesAre get are => _are;

  AddressFormOfACountry get form => _form;

  List<DeliveryCountry> get countries => _countries;

  /// Two letters.
  String get country => _country;

  /// The name an address is kept with, or nothing while no country is chosen.
  String get countryName =>
      _countries
          .where((country) => country.code == _country)
          .firstOrNull
          ?.nameOfTheShop ??
      '';

  /// What is chosen on each level of the country.
  List<AddressPlace?> get chosen => _chosen;

  /// Whether the customer said that their area is in no list.
  bool get isMissing => _isMissing;

  /// Whether the place of a saved address is offered no more, so that another has to be chosen.
  bool get isPutAway => _isPutAway;

  AddressPlace? get deepest => _chosen.nonNulls.lastOrNull;

  /// The city is written by hand where the shop holds no places, and where the area is in none of its lists.
  bool get isCityWritten =>
      _are == PlacesAre.here &&
      (!_form.hasPlaces || (_isMissing && !_form.levels.last.isRequired));

  int? get regionId => deepest?.regionId;

  int? get cityId => deepest?.cityId;

  /// The number of the place itself: what the shop is told. The two above are of its older lists, and a place of its directory has neither.
  int? get placeId => deepest?.id;

  /// The town that is chosen, or null while it is a wider place or none.
  AddressPlace? get town => deepest?.isATown ?? false ? deepest : null;

  /// What the address keeps as the name of its city beside the number.
  String? get cityName => town?.name;

  /// What a list of this level lies under, or null where the level above it is not chosen yet.
  int? parentOf(int level) => level == 0 ? null : _chosen[level - 1]?.id;

  bool mayBeChosen(int level) => level == 0 || _chosen[level - 1] != null;

  /// Opens the form on the country of an address, by its name or its letters, and on the place it names. An old address whose city was only
  /// ever written is kept as it is, and its place may be chosen now.
  Future<void> open(
      {required String country, int? placeId, String? writtenCity}) {
    _country = country;
    _opensAt = placeId;
    _isMissing = placeId == null && (writtenCity ?? '').isNotEmpty;

    return askAgain();
  }

  Future<void> nameAgain() {
    _countries = const [];

    return askAgain();
  }

  Future<void> askAgain() async {
    final mine = ++_asked;
    _are = PlacesAre.onTheirWay;
    notifyListeners();
    try {
      final (countries, form) = await (
        _countries.isEmpty ? source.countries() : Future.value(_countries),
        _formOfTheCountry(),
      ).wait;
      if (_isGone || mine != _asked) return;
      final place = _opensAt == null ? null : await _opened(_opensAt!);
      if (_isGone || mine != _asked) return;
      _countries = countries;
      _form = form;
      _country = form.country;
      _chosen = List.filled(form.hasPlaces ? form.levels.length : 0, null);
      _isPutAway = false;
      if (place != null && form.hasPlaces) _open(place);
      _are = PlacesAre.here;
    } catch (_) {
      if (_isGone || mine != _asked) return;
      _are = PlacesAre.outOfReach;
    }
    notifyListeners();
  }

  /// An old order may write its country in a way the shop does not read, or not at all. It is asked for then, and never guessed.
  Future<AddressFormOfACountry> _formOfTheCountry() async {
    if (_country.isEmpty) return const AddressFormOfACountry();
    try {
      return await source.form(_country);
    } catch (error) {
      if (isRefusal(error)) return const AddressFormOfACountry();
      rethrow;
    }
  }

  /// A place the shop does not know in this country any more is no reason to keep the form shut: it opens empty, and another is chosen.
  Future<AddressPlace?> _opened(int id) async {
    try {
      return await source.place(country: _country, id: id);
    } on FormatException {
      return null;
    } catch (error) {
      if (isRefusal(error)) return null;
      rethrow;
    }
  }

  /// Whether the shop answered that there is no such thing, as against not being reached.
  @visibleForTesting
  static bool isRefusal(Object error) {
    try {
      // The client of the shop wraps its errors in more than one way; all of them carry the answer under the same name.
      return const [404, 422].contains((error as dynamic).response?.statusCode);
    } catch (_) {
      return false;
    }
  }

  void _open(AddressPlace place) {
    _putAbove(place);
    final level = _levelOf(place);
    if (level == -1) return;
    _chosen[level] = place;
    _isPutAway = !place.isOffered && level == _chosen.length - 1;
    _isMissing = _isMissing || !place.isATown;
  }

  int _levelOf(AddressPlace place) =>
      _form.levels.indexWhere((level) => level.level == place.level);

  void _putAbove(AddressPlace place) {
    for (final (at, above) in place.path.indexed) {
      final level = _levelOf(above);
      if (level == -1 || _chosen[level]?.id == above.id) continue;
      _chosen[level] = AddressPlace(
        id: above.id,
        level: above.level,
        name: above.name,
        path: place.path.sublist(0, at),
        regionId: place.regionId,
      );
    }
  }

  /// Another country has other places: nothing of the one before stays.
  Future<void> chooseCountry(String code) async {
    if (code == _country) return;
    _country = code;
    _opensAt = null;
    _isMissing = false;
    _chosen = const [];
    _keep();
    await askAgain();
  }

  /// What was chosen under the place stays only where it lies in it.
  void choose(AddressPlace place) {
    final level = _levelOf(place);
    if (level == -1) return;
    for (var below = level + 1; below < _chosen.length; below++) {
      final held = _chosen[below];
      if (held != null && !held.path.any((above) => above.id == place.id)) {
        _chosen[below] = null;
      }
    }
    _putAbove(place);
    _chosen[level] = place;
    _isPutAway = false;
    _isMissing = level < _chosen.length - 1 && !place.hasChildren;
    _keep();
    notifyListeners();
  }

  /// The customer says that their area is in no list, or looks again. The place above it stays.
  void setMissing(bool isMissing) {
    _isMissing = isMissing;
    if (isMissing && _chosen.length > 1) _chosen[_chosen.length - 1] = null;
    _isPutAway = false;
    _keep();
    notifyListeners();
  }

  Future<String?> propose(String name) => source.propose(
        country: _country,
        name: name,
        parentId: _chosen.length > 1
            ? _chosen.sublist(0, _chosen.length - 1).nonNulls.lastOrNull?.id
            : null,
      );

  void _keep() => _opensAt = deepest?.id;

  @override
  void dispose() {
    _isGone = true;
    super.dispose();
  }
}
