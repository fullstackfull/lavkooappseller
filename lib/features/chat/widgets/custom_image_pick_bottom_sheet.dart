import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Three niches from which something is put into a message: the pictures of the phone, its camera, its
/// files.
class CustomImagePickBottomSheet extends StatelessWidget {
  final ChatController chatController;
  const CustomImagePickBottomSheet(this.chatController, {super.key});

  @override
  Widget build(BuildContext context) {
    void take(VoidCallback from) {
      from();
      Navigator.pop(context);
    }

    return LavkooSheetWidget(
      title: getTranslated('what_to_attach', context)!,
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: <Widget>[
            _Niche(
              icon: Icons.photo_library_outlined,
              words: getTranslated('from_gallery', context)!,
              onTap: () =>
                  take(() => chatController.pickMultipleMedia(false)),
            ),
            _Niche(
              icon: Icons.photo_camera_outlined,
              words: getTranslated('open_camera', context)!,
              onTap: () => take(() =>
                  chatController.pickMultipleMedia(false, openCamera: true)),
            ),
            _Niche(
              icon: Icons.attach_file_rounded,
              words: getTranslated('attach_a_file', context)!,
              onTap: () => take(() => chatController.pickOtherFile(false)),
            ),
          ]),
    );
  }
}

class _Niche extends StatelessWidget {
  const _Niche({required this.icon, required this.words, required this.onTap});

  final IconData icon;
  final String words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Expanded(
      child: LavkooPressWidget(
        onTap: onTap,
        child: Column(spacing: 10, children: <Widget>[
          LayoutBuilder(
            builder: (_, BoxConstraints room) => LavkooNicheWidget(
              width: room.maxWidth,
              height: 124,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Icon(icon, size: 32, color: palette.text),
              ),
            ),
          ),
          Text(words,
              textAlign: TextAlign.center,
              style: LavkooType.label
                  .copyWith(height: 1.35, color: palette.text)),
        ]),
      ),
    );
  }
}
