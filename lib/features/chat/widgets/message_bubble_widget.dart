import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/media_viewer_screen.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class MessageBubbleWidget extends StatelessWidget {
  final Message message;
  final Message? previous;
  final Message? next;
  const MessageBubbleWidget({super.key, required this.message, this.previous, this.next});

  @override
  Widget build(BuildContext context) {

    return Consumer<ChatController>(
        builder: (context, chatProvider,child) {
          final bool isMe = message.sentBySeller!;
          final bool isSameUserWithPreviousMessage = chatProvider.isSameUserWithPreviousMessage(previous, message);
          final bool isSameUserWithNextMessage = chatProvider.isSameUserWithNextMessage(message, next);
          final bool endsARun = !isSameUserWithPreviousMessage || chatProvider.getChatTimeWithPrevious(message, previous).isNotEmpty;

          final List<Attachment> images = message.attachment?.where((a) => a.type == 'media').toList() ?? [];
          final List<Attachment> files = message.attachment?.where((a) => a.type == 'file').toList() ?? [];

          return Padding(
            padding: EdgeInsets.only(
                top: isSameUserWithNextMessage && chatProvider.getChatTime(message.createdAt!, next?.createdAt).isEmpty ? 0 : 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
              children: [
                if (!isMe)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8, bottom: 4),
                    child: endsARun
                        ? LavkooFaceWidget(name: '', address: _getAvatarImage(userTypeIndex: chatProvider.userTypeIndex), size: 30)
                        : const SizedBox(width: 30),
                  ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .76),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (message.message?.isNotEmpty ?? false)
                          _MessageText(message: message, isMe: isMe, endsARun: endsARun, chatProvider: chatProvider),

                        if (images.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          _MediaGridWidget(images: images, isMe: isMe),
                          TextButton.icon(
                            onPressed: () => _downloadMediaForAll(context, images),
                            icon: const Icon(Icons.file_download_outlined, size: 19),
                            label: Text(getTranslated('download', context)!,
                                style: robotoMedium.copyWith(fontSize: 13)),
                          ),
                        ],

                        for (final Attachment file in files)
                          Padding(padding: const EdgeInsets.only(top: 6), child: _FileItem(file: file)),

                        if (!(message.message?.isNotEmpty ?? false))
                          Text(DayNames.hour(context, message.createdAt),
                              style: robotoRegular.copyWith(fontSize: 12.5, color: LavkooPalette.of(context).mutedText)),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
    );
  }

  String? _getAvatarImage({required int userTypeIndex}) {
    return userTypeIndex == 0 ?
    message.customer != null? message.customer?.imageFullUrl?.path :'' : message.deliveryMan?.imageFullUrl?.path;
  }

  Future<void> _downloadMediaForAll(BuildContext context, List<Attachment> mediaList) async {
    if (mediaList.isEmpty) return;

    final ChatController chatController = Provider.of<ChatController>(context, listen: false);

    final status = await Permission.notification.request();

    if (status.isGranted) {
      Directory? directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = Platform.isAndroid ? await getExternalStorageDirectory() : await getApplicationSupportDirectory();
      }

      if (directory == null || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${getTranslated('downloading_files', context)} (${mediaList.length})'),
          duration: const Duration(seconds: 3),
        ),
      );

      for (var media in mediaList) {
        if (media.path == null || media.path!.isEmpty) continue;

        String fileName = Uri.parse(media.path!).pathSegments.last;

        chatController.downloadFile(media.path!, directory.path, "${directory.path}/$fileName", fileName);
      }
    } else if (status.isDenied || status.isPermanentlyDenied) {
      await openAppSettings();
    }
  }



}


class _MessageText extends StatelessWidget {
  final Message message;
  final bool isMe;

  /// The last of what one side said in a row, which is where the bubble points.
  final bool endsARun;
  final ChatController chatProvider;

  const _MessageText({
    required this.message,
    required this.isMe,
    required this.endsARun,
    required this.chatProvider,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color ink = isMe ? palette.onPrimary : palette.text;
    final bool saysWhen = chatProvider.onMessageTimeShowID == message.id.toString();

    const Radius round = Radius.circular(18);
    final Radius tail = Radius.circular(endsARun ? 5 : 18);
    final BorderRadiusDirectional shape = BorderRadiusDirectional.only(
      topStart: round,
      topEnd: round,
      bottomStart: isMe ? round : tail,
      bottomEnd: isMe ? tail : round,
    );

    return Material(
      color: isMe ? palette.primary : palette.surface,
      shape: RoundedRectangleBorder(
          borderRadius: shape.resolve(Directionality.of(context)),
          side: isMe ? BorderSide.none : BorderSide(color: palette.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => chatProvider.toggleOnClickMessage(onMessageTimeShowID : message.id.toString()),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(message.message!, style: robotoRegular.copyWith(fontSize: 15, height: 1.5, color: ink)),
            Text(
              saysWhen
                  ? chatProvider.getOnPressChatTime(message) ?? DayNames.dayAndHour(context, message.createdAt)
                  : DayNames.hour(context, message.createdAt),
              style: robotoRegular.copyWith(
                  fontSize: 12.5, height: 1.6, color: isMe ? ink.withValues(alpha: .8) : palette.mutedText),
            ),
          ]),
        ),
      ),
    );
  }
}

class _FileItem extends StatelessWidget {
  final Attachment file;

  const _FileItem({required this.file});

  @override
  Widget build(BuildContext context) {
    final ChatController chatController = Provider.of<ChatController>(context, listen: false);
    final LavkooPalette palette = LavkooPalette.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(LavkooShape.card),
      onTap: () async {
        final status = await Permission.notification.request();
        if (kDebugMode) {
          print("Status is $status");
        }
        if (status.isGranted) {
          Directory? directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            directory = Platform.isAndroid
                ? await getExternalStorageDirectory() // FOR ANDROID
                : await getApplicationSupportDirectory();
          }
          chatController.downloadFile(file.path!, directory!.path, "${directory.path}/${file.key}", "${file.key}");

        } else if (status.isDenied || status.isPermanentlyDenied) {
          await openAppSettings();
        }
      },
      child: Container(
        width: 250,
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 12, 8),
        decoration: LavkooShape.paper(context),
        child: Row(children: [
          Icon(Icons.description_outlined, color: palette.primary),
          const SizedBox(width: 10),
          Expanded(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(file.key.toString(), maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                  style: robotoMedium.copyWith(fontSize: 13.5, color: palette.text)),
              Text("${file.size}", textDirection: TextDirection.ltr,
                  style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
            ],
          )),
          const SizedBox(width: 8),
          Icon(Icons.file_download_outlined, size: 21, color: palette.primary, semanticLabel: getTranslated('download', context)),
        ]),
      ),
    );
  }
}

class _MediaGridWidget extends StatefulWidget {
  final List<Attachment> images;
  final bool isMe;

  const _MediaGridWidget({
    required this.images,
    required this.isMe,
  });

  @override
  State<_MediaGridWidget> createState() => _MediaGridWidgetState();
}

class _MediaGridWidgetState extends State<_MediaGridWidget> {
  List<String> _videoThumbnails = [];
  final Map<String, String?> _thumbnailCache = {};

  @override
  void initState() {
    super.initState();
    _generateThumbnails();
  }

  @override
  void didUpdateWidget(covariant _MediaGridWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images != widget.images) {
      _generateThumbnails();
    }
  }

  Future<void> _generateThumbnails() async {
    final chatController = Provider.of<ChatController>(context, listen: false);

    final List<String> thumbnails = [];
    for (var image in widget.images) {
      if (chatController.isVideoExtension(image.path ?? '')) {
        if (_thumbnailCache.containsKey(image.path)) {
          thumbnails.add(_thumbnailCache[image.path] ?? '');
        } else {
          final thumbnail = await chatController.generateThumbnail(image.path ?? '');
          _thumbnailCache[image.path ?? ''] = thumbnail;
          thumbnails.add(thumbnail ?? '');
        }
      } else {
        thumbnails.add('');
      }
    }

    if (mounted) setState(() => _videoThumbnails = thumbnails);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) return const SizedBox.shrink();

    final chatController = Provider.of<ChatController>(context, listen: false);

    final hasVideo = widget.images.any((a) => chatController.isVideoExtension(a.path ?? ''));

    return hasVideo ? VideoLayout(images: widget.images, isMe: widget.isMe, videoThumbnails: _videoThumbnails,)
        : ImageGridLayout(images: widget.images, isMe: widget.isMe);
  }
}

class VideoLayout extends StatelessWidget {
  final List<Attachment> images;
  final bool isMe;
  final List<String> videoThumbnails;

  const VideoLayout({
    required this.images,
    required this.isMe,
    required this.videoThumbnails,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final chatController = Provider.of<ChatController>(context, listen: false);
    final LavkooPalette palette = LavkooPalette.of(context);
    final videoIndex = images.indexWhere((a) => chatController.isVideoExtension(a.path ?? ''));
    final mainVideo = images[videoIndex];
    final remainingEntries = images.asMap().entries.where((e) => e.key != videoIndex).toList();
    final extraCount = remainingEntries.length > 2 ? remainingEntries.length - 2 : 0;
    final visibleItems = remainingEntries.take(2).toList();
    final mainThumbnail = videoThumbnails.isNotEmpty && videoIndex < videoThumbnails.length ? videoThumbnails[videoIndex] : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SizedBox(width: MediaQuery.of(context).size.width / 1.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MediaViewerScreen(clickedIndex: videoIndex, serverMedia: images)),),
              child: ClipRRect(borderRadius: BorderRadius.circular(LavkooShape.inner),
                child: AspectRatio(aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (mainThumbnail != null && mainThumbnail.isNotEmpty) Image.file(File(mainThumbnail), fit: BoxFit.cover)
                      else CustomImageWidget(image: mainVideo.path ?? '', fit: BoxFit.cover),

                      Center(child: _play(palette, 48)),
                    ],
                  ),
                ),
              ),
            ),

            if (visibleItems.isNotEmpty) ...[
              const SizedBox(height: Dimensions.paddingSizeSmall),

              SizedBox(height: MediaQuery.of(context).size.width / 4.5,
                child: Row(
                  children: List.generate(visibleItems.length, (i) {
                      final originalIndex = visibleItems[i].key;
                      final attachment = visibleItems[i].value;

                      final isVideo = chatController.isVideoExtension(attachment.path ?? '');
                      final thumbnail = isVideo && originalIndex < videoThumbnails.length ? videoThumbnails[originalIndex] : null;
                      final isLast = i == visibleItems.length - 1;
                      final showOverlay = isLast && extraCount > 0;

                      return Expanded(
                        child: Padding(padding: EdgeInsetsDirectional.only(start: i == 0 ? 0 : 8),
                          child: InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MediaViewerScreen(clickedIndex: originalIndex, serverMedia: images))),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(LavkooShape.inner),
                              child: Stack(fit: StackFit.expand,
                                children: [
                                  if (isVideo && thumbnail != null && thumbnail.isNotEmpty) Image.file(File(thumbnail), fit: BoxFit.cover)
                                  else CustomImageWidget(image: attachment.path ?? '', fit: BoxFit.cover),

                                  if (isVideo) Center(child: _play(palette, 32)),

                                  if (showOverlay)
                                    Container(color: palette.primary.withValues(alpha: .72),
                                      child: Center(
                                        child: Text('+$extraCount', textDirection: TextDirection.ltr,
                                          style: robotoBold.copyWith(color: palette.onPrimary, fontSize: 18),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Widget _play(LavkooPalette palette, double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: palette.primary.withValues(alpha: .85), shape: BoxShape.circle),
      child: Icon(Icons.play_arrow_rounded, size: size * .65, color: palette.onPrimary),
    );

class ImageGridLayout extends StatelessWidget {
  final List<Attachment> images;
  final bool isMe;

  const ImageGridLayout({
    required this.images,
    required this.isMe,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double width = MediaQuery.sizeOf(context).width / 1.8;

    void open(int index) => Navigator.push(context, MaterialPageRoute(builder: (_) => MediaViewerScreen(clickedIndex: index, serverMedia: images)));

    return SizedBox(
      width: width,
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          childAspectRatio: images.length == 1 ? 1.25 : 1,
          crossAxisCount: images.length == 1 ? 1 : 2,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: min(images.length, 4),
        itemBuilder: (context, index) => Material(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => open(index),
            child: Stack(fit: StackFit.expand, children: [
              CustomImageWidget(fit: BoxFit.cover, image: images[index].path ?? ''),
              if (images.length > 4 && index == 3)
                ColoredBox(
                  color: palette.primary.withValues(alpha: .72),
                  child: Center(
                    child: Text('+${images.length - 3}', textDirection: TextDirection.ltr,
                        style: robotoBold.copyWith(fontSize: 20, color: palette.onPrimary)),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
