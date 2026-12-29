import 'dart:io';

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A picture of the product, from its address or from this phone.
class ProductPictureWidget extends StatelessWidget {
  const ProductPictureWidget(
    this.picture, {
    super.key,
    this.width,
    this.height,
    this.corners = const BorderRadius.all(Radius.circular(LavkooShape.photo)),
    this.label,
  });

  final PictureSource picture;
  final double? width;
  final double? height;
  final BorderRadius corners;
  final String? label;

  @override
  Widget build(BuildContext context) => picture.path == null
      ? LavkooPhotoWidget(
          url: picture.address ?? '',
          width: width,
          height: height,
          corners: corners,
          label: label)
      : Semantics(
          image: true,
          label: label,
          child: ClipRRect(
            borderRadius: corners,
            child: Image.file(File(picture.path!),
                width: width,
                height: height,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext context, _, __) => SizedBox(
                      width: width,
                      height: height,
                      child: ColoredBox(
                          color: LavkooPalette.of(context).surfaceAlt),
                    )),
          ),
        );
}
