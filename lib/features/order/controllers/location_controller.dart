import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/geo_point.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/place_details_model.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/prediction_model.dart'
    hide Text;
import 'package:syriacosmeticsmanger/features/order/domain/services/location_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// Where on the map an address lies, and what the place at a point is called.
class LocationController with ChangeNotifier, TellsWhatWasNotRead {
  LocationController({required this.locationServiceInterface});

  final LocationServiceInterface locationServiceInterface;

  /// What is written in the field of the address.
  final TextEditingController _locationTextEditingController =
      TextEditingController();
  TextEditingController get locationTextEditingController =>
      _locationTextEditingController;

  bool _loading = false;
  bool get loading => _loading;

  String? _address;

  /// What the place is called that was looked at last. Nothing where nobody knows its name.
  String? get address => _address;
  int _asked = 0;

  /// Asks what the place at a point is called. With [isChosen] that name is written into the field of the address; a place
  /// without a name leaves there what was written by hand.
  Future<void> updatePosition(GeoPoint point, {bool isChosen = false}) async {
    final int question = ++_asked;
    _loading = true;
    notifyListeners();
    final String name = await getAddressFromGeocode(point.toLatLng());
    if (question != _asked) return;

    _address = name.isEmpty ? null : name;
    if (isChosen && name.isNotEmpty) _locationTextEditingController.text = name;
    _loading = false;
    notifyListeners();
  }

  Future<String> getAddressFromGeocode(LatLng point) async {
    final ApiResponse answer =
        await locationServiceInterface.getAddressFromGeocode(point);
    final Object? told = answer.response?.data;
    final Object? places =
        told is Map && told['status'] == 'OK' ? told['results'] : null;

    return places is List && places.isNotEmpty
        ? '${places.first['formatted_address'] ?? ''}'
        : '';
  }

  /// The places that are called like this, or nothing where they could not be asked for.
  Future<List<Suggestions>?> searchLocation(String text) async {
    readsAgain();
    final ApiResponse answer =
        await locationServiceInterface.searchLocation(text);
    final Object? told = answer.response?.data;
    if (answer.response?.statusCode != 200) {
      wasNotRead(answer);
      return null;
    }

    return told is Map<String, dynamic>
        ? PredictionListModel.fromJson(told).suggestions ?? <Suggestions>[]
        : <Suggestions>[];
  }

  /// The point of a place that was found by its name. Null when the server does not know it.
  Future<GeoPoint?> setLocation(String? placeId) async {
    if (placeId == null) return null;
    final ApiResponse details =
        await locationServiceInterface.getPlaceDetails(placeId);
    final Object? place = details.response?.data;
    final location = place is Map<String, dynamic>
        ? PlaceDetailsModel.fromJson(place).location
        : null;
    final double? latitude = location?.latitude;
    final double? longitude = location?.longitude;

    return latitude == null || longitude == null
        ? null
        : GeoPoint(latitude: latitude, longitude: longitude);
  }

  /// The point of an address somebody typed, asked of the platform's own server and of no map service directly: the address is a customer's, and which service it
  /// is looked up in is for the platform to decide. Null when the server finds none.
  Future<GeoPoint?> findAddress(String address) async {
    final ApiResponse found =
        await locationServiceInterface.searchLocation(address);
    final Object? answer = found.response?.data;

    return setLocation(answer is Map<String, dynamic>
        ? PredictionListModel.fromJson(answer)
            .suggestions
            ?.firstOrNull
            ?.placePrediction
            ?.placeId
        : null);
  }
}
