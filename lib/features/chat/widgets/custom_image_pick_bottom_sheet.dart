import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';

class CustomImagePickBottomSheet extends StatelessWidget {
  final ChatController chatController;
   const CustomImagePickBottomSheet(this.chatController, {super.key});

  @override
  Widget build(BuildContext context) {
    return LavkooSheetWidget(
      title: getTranslated('add_photos_or_a_video', context)!,
      child: LavkooRowsWidget(margin: EdgeInsets.zero, children: [
        LavkooRowWidget(
          icon: Icons.photo_library_outlined,
          title: getTranslated('from_gallery', context)!,
          onTap: () {
            chatController.pickMultipleMedia(false);
            Navigator.pop(context);
          },
        ),
        LavkooRowWidget(
          icon: Icons.photo_camera_outlined,
          title: getTranslated('open_camera', context)!,
          onTap: () {
            chatController.pickMultipleMedia(false, openCamera: true);
            Navigator.pop(context);
          },
        ),
      ]),
    );
  }
}
