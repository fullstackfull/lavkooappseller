import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

class CustomImageWidget extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit fit;
  final String? placeholder;

  /// Read from the file at its whole size, for a picture that grows into a larger one on the next page.
  final bool isReadWhole;
  const CustomImageWidget({super.key, required this.image, this.height, this.width, this.fit = BoxFit.cover, this.placeholder = Images.placeholderImage, this.isReadWhole = false});

  /// How wide a picture is read into memory to be sharp in a room of [width] by [height], or null for its whole size. It is read at twice its
  /// room, so that one twice as wide as it is high still fills the height; a smaller file is never blown up.
  static int? readAt(BuildContext context, {double? width, double? height}) {
    final double room = math.max(width ?? 0, height ?? 0);
    if (room == 0 || !room.isFinite) return null;

    return (room * 2 * MediaQuery.devicePixelRatioOf(context)).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final Widget standIn = Image.asset(placeholder?? Images.placeholderImage, height: height, width: width, fit: BoxFit.cover);
    if (image.isEmpty) return standIn;

    return CachedNetworkImage(
      placeholder: (context, url) => standIn,
      imageUrl: image, fit: fit,
      height: height,width: width,
      memCacheWidth: isReadWhole ? null : readAt(context, width: width, height: height),
      errorWidget: (c, o, s) => standIn,
    );
  }
}
