import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/helper/only_https.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The face of a person: the picture just chosen, else the one the server has, else the first letter of
/// the name. With [onPick] it is pressed to choose another.
class LavkooFaceWidget extends StatelessWidget {
  const LavkooFaceWidget(
      {super.key,
      required this.name,
      this.address,
      this.path,
      this.size = 46,
      this.onPick});

  final String name;
  final String? address;
  final String? path;
  final double size;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String letter =
        name.trim().isEmpty ? '' : name.trim().characters.first.toUpperCase();
    final Widget nameless = Center(
      child: letter.isEmpty
          ? Icon(Icons.person_rounded, size: size * .5, color: palette.primary)
          : Text(letter,
              style:
                  LavkooType.words(size * .4, FontWeight.w700, palette.primary)
                      .copyWith(height: 1.2)),
    );

    final Widget face = Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration:
          BoxDecoration(color: palette.surfaceAlt, shape: BoxShape.circle),
      foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle, border: Border.all(color: palette.border)),
      child: path != null
          ? Image.file(File(path!), fit: BoxFit.cover)
          : (address?.isEmpty ?? true)
              ? nameless
              : CachedNetworkImage(
                  imageUrl: onlyHttps(address!),
                  fit: BoxFit.cover,
                  memCacheWidth: CustomImageWidget.readAt(context, width: size),
                  placeholder: (_, __) => nameless,
                  errorWidget: (_, __, ___) => nameless,
                ),
    );

    if (onPick == null) return ExcludeSemantics(child: face);

    return Semantics(
      button: true,
      label: getTranslated('edit', context),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPick,
        child: Stack(children: <Widget>[
          face,
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                  color: palette.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.surface, width: 2)),
              child: Icon(Icons.photo_camera_rounded,
                  size: 16, color: palette.onPrimary),
            ),
          ),
        ]),
      ),
    );
  }
}
