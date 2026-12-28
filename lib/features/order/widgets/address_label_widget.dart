import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/place_map_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/postal_edge_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The label of a parcel as it is being written: who, where, and in its corner the stamp. What is still to be written is
/// a ruled line.
class AddressLabelWidget extends StatelessWidget {
  const AddressLabelWidget({
    super.key,
    required this.title,
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.zip,
    this.stamp,
  });

  final String title;
  final String name;
  final String phone;
  final String address;
  final String city;
  final String zip;
  final Widget? stamp;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        LavkooType.note.copyWith(height: 1.5, color: palette.secondText);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: LavkooShape.paper(context, corner: LavkooShape.photo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const PostalEdgeWidget(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title,
                          style: LavkooType.small
                              .copyWith(color: palette.mutedText)),
                      const SizedBox(height: 4),
                      _written(name,
                          style: LavkooType.words(
                              21, FontWeight.w800, palette.text),
                          lines: 2,
                          width: 150),
                      const SizedBox(height: 6),
                      _written(address, style: quiet, lines: 3, width: 190),
                      const SizedBox(height: 6),
                      _written(
                          <String>[city, zip]
                              .where((String part) => part.trim().isNotEmpty)
                              .join('  '),
                          style: LavkooType.label.copyWith(color: palette.text),
                          width: 96),
                      const SizedBox(height: 6),
                      _written(phone,
                          style: quiet,
                          width: 120,
                          direction: TextDirection.ltr),
                    ],
                  ),
                ),
                if (stamp != null) ...<Widget>[
                  const SizedBox(width: 14),
                  stamp!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _written(String words,
          {required TextStyle style,
          required double width,
          int lines = 1,
          TextDirection? direction}) =>
      words.trim().isEmpty
          ? Builder(
              builder: (BuildContext context) => Container(
                margin: const EdgeInsets.only(top: 14, bottom: 6),
                width: width,
                height: 1.5,
                color: LavkooPalette.of(context).strongBorder,
              ),
            )
          : direction == null
              ? LavkooNameText(words.trim(), style: style, maxLines: lines)
              : Text(words.trim(),
                  textDirection: direction, style: style, maxLines: lines);
}

/// The stamp of the label: the place on the map, small, with the pin that lifts while the address is looked for.
class AddressStampWidget extends StatelessWidget {
  const AddressStampWidget({
    super.key,
    required this.place,
    required this.map,
    required this.isSearching,
    required this.onTap,
  });

  final LatLng? place;
  final MapController map;
  final bool isSearching;
  final VoidCallback onTap;

  static const Size _size = Size(104, 126);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String words = getTranslated('choose_on_the_map', context)!;

    return Semantics(
      button: true,
      label: words,
      excludeSemantics: true,
      onTap: onTap,
      child: Column(children: <Widget>[
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ClipPath(
            clipper: const _PerforatedEdge(),
            child: Container(
              width: _size.width,
              height: _size.height,
              color: palette.surfaceAlt,
              padding: const EdgeInsets.all(8),
              child: IgnorePointer(child: _picture()),
            ),
          ),
        ),
        SizedBox(
          width: _size.width,
          child: TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, LavkooShape.touch)),
            child: Text(getTranslated('on_the_map', context)!,
                textAlign: TextAlign.center),
          ),
        ),
      ]),
    );
  }

  Widget _picture() => place == null
      ? const Center(child: LavkooSceneWidget(LavkooScene.pin, size: 78))
      : Stack(alignment: Alignment.center, children: <Widget>[
          Positioned.fill(
              child: PlaceMapWidget(
                  place: place!, controller: map, isStill: true)),
          AnimatedSlide(
            duration: LavkooMotion.lightOut,
            curve: LavkooMotion.curve,
            offset: Offset(0, isSearching ? -.9 : -.5),
            child: const PlacePinWidget(size: 34),
          ),
        ]);
}

class _PerforatedEdge extends CustomClipper<Path> {
  const _PerforatedEdge();

  static const double _hole = 3;
  static const double _apart = 10;

  @override
  Path getClip(Size size) {
    final Path holes = Path();
    void row(double length, Offset Function(double along) at) {
      final int count = (length / _apart).floor();
      final double step = length / count;
      for (int hole = 0; hole <= count; hole++) {
        holes.addOval(Rect.fromCircle(center: at(hole * step), radius: _hole));
      }
    }

    row(size.width, (double along) => Offset(along, 0));
    row(size.width, (double along) => Offset(along, size.height));
    row(size.height, (double along) => Offset(0, along));
    row(size.height, (double along) => Offset(size.width, along));

    return Path.combine(
        PathOperation.difference, Path()..addRect(Offset.zero & size), holes);
  }

  @override
  bool shouldReclip(_PerforatedEdge old) => false;
}
