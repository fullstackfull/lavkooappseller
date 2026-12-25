import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';



class ImageDialogWidget extends StatelessWidget {
  final String imageUrl;
  const ImageDialogWidget({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: IconButton(
            tooltip: getTranslated('close', context),
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        Flexible(
          child: InteractiveViewer(
            maxScale: 4,
            child: CustomImageWidget(
              image: imageUrl,
              fit: BoxFit.contain,
              width: double.infinity,
              height: MediaQuery.sizeOf(context).height * .6,
            ),
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
