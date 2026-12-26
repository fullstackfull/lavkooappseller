import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';



class ImageDialogWidget extends StatelessWidget {
  final String imageUrl;
  const ImageDialogWidget({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LavkooShape.card),
        child: Stack(children: [
          InteractiveViewer(maxScale: 4, child: CustomImageWidget(image: imageUrl)),
          PositionedDirectional(
            top: 8,
            end: 8,
            child: LavkooIconButtonWidget(
              icon: Icons.close_rounded,
              label: MaterialLocalizations.of(context).closeButtonTooltip,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
        ]),
      ),
    );
  }
}
