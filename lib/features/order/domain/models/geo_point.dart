import 'package:latlong2/latlong.dart';

/// A point on the earth, free of the map it is shown on.
class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  GeoPoint.fromLatLng(LatLng point)
      : latitude = point.latitude,
        longitude = point.longitude;

  final double latitude;
  final double longitude;

  LatLng toLatLng() => LatLng(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
