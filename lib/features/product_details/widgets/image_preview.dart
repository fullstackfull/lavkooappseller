import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/preview_frame_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';

class ImagePreview extends StatefulWidget {
  final String url;
  final String fileName;
  const ImagePreview({super.key, required this.url, required this.fileName});

  @override
  State<ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends State<ImagePreview> {

  @override
  Widget build(BuildContext context) => PreviewFrameWidget(
        title: widget.fileName,
        height: .8,
        child: InteractiveViewer(
            maxScale: 4,
            child: CustomImageWidget(image: widget.url, fit: BoxFit.contain)),
      );
}
