import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/media_file_model.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/media_viewer_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_file_leaf_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// What was picked and lies ready over the answer: prints and papers, each with its cross, and beneath
/// them why they cannot be sent when they cannot.
class HeldForSendingWidget extends StatelessWidget {
  const HeldForSendingWidget({super.key, required this.chats});

  final ChatController chats;

  static const double _height = 88;

  @override
  Widget build(BuildContext context) {
    final List<MediaFileModel> pictures =
        chats.pickedMediaFileModelList ?? <MediaFileModel>[];
    final List<PlatformFile> files = chats.pickedFiles ?? <PlatformFile>[];
    final bool isNothing = chats.isLoading || pictures.isEmpty && files.isEmpty;
    if (isNothing && !chats.hasPicked) return const SizedBox.shrink();
    if (chats.hasPicked) {
      return const LavkooBonesWidget(
          height: _height,
          count: 1,
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12));
    }
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(spacing: 10, children: <Widget>[
                for (final (int at, MediaFileModel picture) in pictures.indexed)
                  _HeldPicture(
                    picture: picture,
                    onOpen: () => _open(context, at),
                    onRemove: () => chats.pickMultipleMedia(true, index: at),
                  ),
                for (final (int at, PlatformFile file) in files.indexed)
                  _HeldFile(
                    file: file,
                    onRemove: () => chats.pickOtherFile(true, index: at),
                  ),
              ]),
            ),
            for (final String reason in _whyNot(context, pictures, files))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(reason,
                    style: LavkooType.small
                        .copyWith(height: 1.45, color: palette.error)),
              ),
          ]),
    );
  }

  void _open(BuildContext context, int at) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MediaViewerScreen(
            clickedIndex: at,
            localMedia: chats.getXFileFromMediaFileModel(
                chats.pickedMediaFileModelList ?? <MediaFileModel>[]),
          ),
        ),
      );

  Set<String> _whyNot(BuildContext context, List<MediaFileModel> pictures,
      List<PlatformFile> files) {
    final num mostOfOne = context
            .read<SplashController>()
            .configModel
            ?.systemGeneralFileUploadMaxSize ??
        AppConstants.maxSizeOfASingleFile;
    String said(String word, String figure) =>
        '${getTranslated(word, context)} ${lavkooApart(figure)}';

    return <String>{
      if (chats.pickedImageCrossMaxLength || chats.pickedFIleCrossMaxLength)
        said('can_not_select_more_than',
            '${AppConstants.maxLimitOfTotalFileSent.floor()} ${getTranslated('files', context)}'),
      if (chats.pickedFIleCrossMaxLimit && pictures.isNotEmpty)
        said('total_images_size_can_not_be_more_than',
            '${AppConstants.maxLimitOfFileSentINConversation.floor()} MB'),
      if (chats.pickedFIleCrossMaxLimit && files.isNotEmpty)
        said('total_images_size_can_not_be_more_than', '$mostOfOne MB'),
      if (chats.singleFIleCrossMaxLimit)
        said('single_file_size_can_not_be_more_than', '$mostOfOne MB'),
    };
  }
}

class _HeldPicture extends StatelessWidget {
  const _HeldPicture(
      {required this.picture, required this.onOpen, required this.onRemove});

  final MediaFileModel picture;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: HeldForSendingWidget._height,
        child: Stack(fit: StackFit.expand, children: <Widget>[
          LavkooPressWidget(
            label: getTranslated('view', context),
            onTap: onOpen,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(LavkooShape.photo),
              child: Image.file(File(picture.thumbnailPath ?? ''),
                  fit: BoxFit.cover),
            ),
          ),
          if (picture.isVideo ?? false)
            const IgnorePointer(
                child: Center(
                    child: Icon(Icons.play_arrow_rounded,
                        size: 34, color: Colors.white))),
          PositionedDirectional(top: 2, end: 2, child: _Cross(onTap: onRemove)),
        ]),
      );
}

class _HeldFile extends StatelessWidget {
  const _HeldFile({required this.file, required this.onRemove});

  final PlatformFile file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      width: 232,
      height: HeldForSendingWidget._height,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
      decoration: LavkooShape.paper(context),
      child: Row(spacing: 12, children: <Widget>[
        LavkooFileLeafWidget(name: file.name),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: LavkooType.small.copyWith(color: palette.text)),
                Text(
                    ImageValidationHelper.getFileSizeFromPlatformFileToString(
                        file),
                    textDirection: TextDirection.ltr,
                    style: LavkooType.note
                        .copyWith(fontSize: 13, color: palette.mutedText)),
              ]),
        ),
        _Cross(onTap: onRemove),
      ]),
    );
  }
}

class _Cross extends StatelessWidget {
  const _Cross({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LavkooRoundButtonWidget(
        icon: Icons.close_rounded,
        label: getTranslated('delete', context)!,
        look: LavkooRoundLook.dark,
        size: 36,
        onTap: onTap,
      );
}
