import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

class CustomImageWidget extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit fit;
  final String? placeholder;
  const CustomImageWidget({super.key, required this.image, this.height, this.width, this.fit = BoxFit.cover, this.placeholder = Images.placeholderImage});

  @override
  Widget build(BuildContext context) {
    final Widget standIn = Image.asset(placeholder?? Images.placeholderImage, height: height, width: width, fit: BoxFit.cover);
    if (image.isEmpty) return standIn;

    return CachedNetworkImage(
      placeholder: (context, url) => standIn,
      imageUrl: image, fit: fit,
      height: height,width: width,
      errorWidget: (c, o, s) => standIn,
    );
  }
}
