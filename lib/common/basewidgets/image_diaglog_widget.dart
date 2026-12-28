import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One picture held up to the light: as large as the page allows, drawn nearer with two fingers, and put
/// away with the button under it, where the thumb is.
class ImageDialogWidget extends StatelessWidget {
  final String imageUrl;
  const ImageDialogWidget({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        child:
            Column(mainAxisSize: MainAxisSize.min, spacing: 18, children: <
                Widget>[
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(LavkooShape.card),
              child: InteractiveViewer(
                  maxScale: 4, child: CustomImageWidget(image: imageUrl)),
            ),
          ),
          LavkooRoundButtonWidget(
            icon: Icons.close_rounded,
            label: MaterialLocalizations.of(context).closeButtonTooltip,
            look: LavkooRoundLook.lamp,
            size: 54,
            onTap: () => Navigator.of(context).pop(),
          ),
        ]),
      );
}
