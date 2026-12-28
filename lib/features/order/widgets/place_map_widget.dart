import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A map around a place. By night its streets are dark as everything around it is.
class PlaceMapWidget extends StatelessWidget {
  const PlaceMapWidget({
    super.key,
    required this.place,
    this.controller,
    this.onMoved,
    this.isStill = false,
    this.zoom = 16,
    this.marks = const <Widget>[],
  });

  final LatLng place;
  final MapController? controller;

  /// Tells the point in its middle while a hand moves it.
  final ValueChanged<MapCamera>? onMoved;

  /// A picture that is not moved.
  final bool isStill;
  final double zoom;

  /// Layers over the streets.
  final List<Widget> marks;

  @override
  Widget build(BuildContext context) {
    final bool isNight = Theme.of(context).brightness == Brightness.dark;

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: place,
        initialZoom: zoom,
        minZoom: 3,
        maxZoom: 18,
        backgroundColor: LavkooPalette.of(context).surfaceAlt,
        interactionOptions: InteractionOptions(
            flags: isStill ? InteractiveFlag.none : InteractiveFlag.all),
        onPositionChanged: (MapCamera camera, _) => onMoved?.call(camera),
      ),
      children: <Widget>[
        if (isNight)
          darkModeTilesContainerBuilder(context, _streets)
        else
          _streets,
        ...marks,
      ],
    );
  }

  static final Widget _streets = TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'com.sixvalley.seller',
  );
}

/// The lit pin that stands on a place.
class PlacePinWidget extends StatelessWidget {
  const PlacePinWidget({super.key, this.size = 46});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
          boxShadow: LavkooLight.of(context).lampShadow,
        ),
        child: Icon(Icons.location_on_outlined,
            size: size * .52, color: LavkooLight.onSandLamp),
      );
}
