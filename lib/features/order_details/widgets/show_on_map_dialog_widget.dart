import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The place an order goes to, on a map that can be moved. An address nobody pointed out on a map says so.
class ShowOnMapDialogWidget extends StatelessWidget {
  const ShowOnMapDialogWidget({super.key, required this.billingAddressData});

  final BillingAddressData? billingAddressData;

  LatLng? get _place {
    final double? lat =
        double.tryParse('${billingAddressData?.latitude}'.trim());
    final double? lng =
        double.tryParse('${billingAddressData?.longitude}'.trim());
    return lat == null || lng == null || (lat == 0 && lng == 0)
        ? null
        : LatLng(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LatLng? place = _place;

    return LavkooSheetWidget(
      title: getTranslated('location', context)!,
      child: place == null
          ? Center(
              child: LavkooEmptyWidget(
                scene: LavkooScene.pin,
                title: getTranslated('no_location_available', context)!,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (billingAddressData?.address != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(billingAddressData!.address!,
                        style: LavkooType.note
                            .copyWith(height: 1.5, color: palette.secondText)),
                  ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(LavkooShape.card),
                  child: SizedBox(height: 360, child: _Map(place: place)),
                ),
                const SizedBox(height: 10),
                Text(
                    'OpenStreetMap   ${place.latitude.toStringAsFixed(5)}, ${place.longitude.toStringAsFixed(5)}',
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: LavkooType.small.copyWith(
                        fontWeight: FontWeight.w500, color: palette.mutedText)),
              ],
            ),
    );
  }
}

class _Map extends StatelessWidget {
  const _Map({required this.place});

  final LatLng place;

  @override
  Widget build(BuildContext context) => FlutterMap(
        options: MapOptions(
            initialCenter: place, initialZoom: 15, minZoom: 3, maxZoom: 18),
        children: <Widget>[
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.sixvalley.seller',
          ),
          MarkerLayer(markers: <Marker>[
            Marker(
              point: place,
              width: 46,
              height: 46,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
                  boxShadow: LavkooLight.of(context).lampShadow,
                ),
                child: const Icon(Icons.location_on_outlined,
                    size: 24, color: LavkooLight.onSandLamp),
              ),
            ),
          ]),
        ],
      );
}
