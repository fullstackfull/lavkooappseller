import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A photograph of what is sold. With [travels] it is the same picture on the next page and flies there:
/// one picture, never two.
class LavkooPhotoWidget extends StatelessWidget {
  const LavkooPhotoWidget({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.corners = const BorderRadius.all(Radius.circular(LavkooShape.photo)),
    this.travels,
    this.label,
  });

  /// A small one in a row, arched like a niche.
  const LavkooPhotoWidget.arched({
    super.key,
    required this.url,
    double size = 58,
    this.travels,
    this.label,
  })  : width = size,
        height = size,
        corners = const BorderRadius.vertical(
            top: Radius.circular(29), bottom: Radius.circular(14));

  final String url;
  final double? width;
  final double? height;
  final BorderRadius corners;

  /// What names this picture on both pages.
  final Object? travels;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final bool isNight = Theme.of(context).brightness == Brightness.dark;
    final Widget picture = ClipRRect(
      borderRadius: corners,
      child: DecoratedBox(
        // By night a white photograph would be the brightest thing in the room.
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
            color: isNight ? const Color(0x2904140D) : Colors.transparent),
        child: ColoredBox(
          color: LavkooPalette.of(context).surfaceAlt,
          child: CustomImageWidget(
              image: url,
              width: width,
              height: height,
              isReadWhole: travels != null),
        ),
      ),
    );

    return Semantics(
      image: label != null,
      label: label,
      child: travels == null ? picture : Hero(tag: travels!, child: picture),
    );
  }
}
