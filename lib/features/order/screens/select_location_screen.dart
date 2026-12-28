import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/location_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/geo_point.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/location_search_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/place_map_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Points a place out: the map is moved under a pin that stays in the middle. It lifts while the map moves, comes down
/// where it stops, and then says what the place is called.
class SelectLocationScreen extends StatefulWidget {
  const SelectLocationScreen({super.key, this.initialPosition});

  final LatLng? initialPosition;

  /// The middle of the lands the shops deliver to, for an address without a place.
  static const LatLng _anywhere = LatLng(24.7136, 46.6753);

  @override
  SelectLocationScreenState createState() => SelectLocationScreenState();
}

class SelectLocationScreenState extends State<SelectLocationScreen> {
  static const Duration _untilItStands = Duration(milliseconds: 420);

  final MapController _map = MapController();
  late LatLng _point =
      widget.initialPosition ?? SelectLocationScreen._anywhere;
  Timer? _standing;
  bool _isMoving = false;
  bool _wasAsked = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPosition != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _nameIt());
    }
  }

  @override
  void dispose() {
    _standing?.cancel();
    _map.dispose();
    super.dispose();
  }

  void _follow(MapCamera camera) {
    _point = camera.center;
    _standing?.cancel();
    _standing = Timer(_untilItStands, _land);
    if (!_isMoving) setState(() => _isMoving = true);
  }

  void _land() {
    LavkooHaptics.selection();
    setState(() => _isMoving = false);
    _nameIt();
  }

  void _nameIt() {
    setState(() => _wasAsked = true);
    context
        .read<LocationController>()
        .updatePosition(GeoPoint.fromLatLng(_point));
  }

  Future<void> _search() async {
    final GeoPoint? found = await LocationSearchDialogWidget.show(context);
    if (found != null && mounted) _map.move(found.toLatLng(), 16);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('select_location', context)),
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          Expanded(
            child: Stack(alignment: Alignment.center, children: <Widget>[
              Positioned.fill(
                child: PlaceMapWidget(
                    place: _point, controller: _map, onMoved: _follow),
              ),
              IgnorePointer(child: _Pin(isLifted: _isMoving)),
              Positioned(
                top: 10,
                left: 16,
                right: 16,
                child: _SearchButton(onTap: _search),
              ),
              const PositionedDirectional(
                  start: 10, bottom: 10, child: _WhoseMap()),
            ]),
          ),
          LavkooBottomBarWidget(
            above: _NameOfThePlace(isMoving: _isMoving || !_wasAsked),
            children: <Widget>[
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_point),
                child: Text(getTranslated('select_location', context)!),
              ),
            ],
          ),
        ]),
      );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.isLifted});

  final bool isLifted;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 56,
        height: 120,
        child: Stack(alignment: Alignment.center, children: <Widget>[
          AnimatedScale(
            duration: LavkooMotion.lightIn,
            scale: isLifted ? .6 : 1,
            child: Container(
              width: 18,
              height: 7,
              decoration: const BoxDecoration(
                  color: Color(0x66000000),
                  borderRadius: BorderRadius.all(Radius.elliptical(9, 4))),
            ),
          ),
          AnimatedSlide(
            duration: LavkooMotion.lightIn,
            curve: LavkooMotion.curve,
            offset: Offset(0, isLifted ? -.86 : -.52),
            child: const PlacePinWidget(size: 50),
          ),
        ]),
      );
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: LavkooShape.paper(context, corner: 26),
        child: Row(children: <Widget>[
          Icon(Icons.search_rounded, size: 22, color: palette.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(getTranslated('search_location', context)!,
                style: LavkooType.note.copyWith(color: palette.mutedText)),
          ),
        ]),
      ),
    );
  }
}

/// Whoever draws these streets asks to be named on them.
class _WhoseMap extends StatelessWidget {
  const _WhoseMap();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: palette.surface, borderRadius: BorderRadius.circular(8)),
      child: Text('© OpenStreetMap',
          textDirection: TextDirection.ltr,
          style: LavkooType.axis.copyWith(color: palette.secondText)),
    );
  }
}

class _NameOfThePlace extends StatelessWidget {
  const _NameOfThePlace({required this.isMoving});

  final bool isMoving;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LocationController places = context.watch<LocationController>();

    if (places.loading && !isMoving) {
      return const LavkooBonesWidget(height: 44, padding: EdgeInsets.zero);
    }

    return SizedBox(
      height: 44,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
            isMoving || places.address == null
                ? getTranslated('move_the_map_under_the_pin', context)!
                : places.address!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: LavkooType.note.copyWith(
                height: 1.4,
                color: isMoving || places.address == null
                    ? palette.mutedText
                    : palette.text)),
      ),
    );
  }
}
