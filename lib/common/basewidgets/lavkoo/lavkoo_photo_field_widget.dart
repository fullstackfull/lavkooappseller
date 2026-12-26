import 'dart:io';

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A picture of a form: the one just chosen, else the one the server has, else a place to add it. All of
/// it is pressed to choose another.
class LavkooPhotoFieldWidget extends StatelessWidget {
  const LavkooPhotoFieldWidget({
    super.key,
    required this.onPick,
    this.path,
    this.address,
    this.height = 140,
    this.width = double.infinity,
    this.onRemove,
  });

  final VoidCallback onPick;
  final String? path;
  final String? address;
  final double height;
  final double width;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isGiven = path != null || (address?.isNotEmpty ?? false);
    final Widget badge = Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: palette.primary,
          shape: BoxShape.circle,
          border: Border.all(color: palette.surface, width: 2)),
      child:
          Icon(Icons.photo_camera_rounded, size: 17, color: palette.onPrimary),
    );

    return SizedBox(
      width: width,
      height: height,
      child: Stack(fit: StackFit.expand, children: <Widget>[
        Semantics(
          button: true,
          label: getTranslated(isGiven ? 'edit' : 'click_to_add', context),
          child: Material(
            color: palette.surfaceAlt,
            shape: LavkooShape.field(palette.border),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPick,
              child: path != null
                  ? Image.file(File(path!), fit: BoxFit.cover)
                  : isGiven
                      ? CustomImageWidget(image: address!, fit: BoxFit.cover)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                              Icon(Icons.add_photo_alternate_outlined,
                                  size: 30, color: palette.primary),
                              const SizedBox(height: 6),
                              Text(getTranslated('click_to_add', context)!,
                                  textAlign: TextAlign.center,
                                  style: robotoMedium.copyWith(
                                      fontSize: 13, color: palette.primary)),
                            ]),
            ),
          ),
        ),
        if (isGiven)
          PositionedDirectional(
              end: 0, bottom: 0, child: IgnorePointer(child: badge)),
        if (onRemove != null)
          PositionedDirectional(
            end: 0,
            top: 0,
            child: IconButton(
              tooltip: getTranslated('delete', context),
              onPressed: onRemove,
              style: IconButton.styleFrom(backgroundColor: palette.surface),
              icon: Icon(Icons.close_rounded, size: 20, color: palette.error),
            ),
          ),
      ]),
    );
  }
}
