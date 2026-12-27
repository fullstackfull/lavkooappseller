import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/media_viewer_screen.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/chat_shimmer_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/message_bubble_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/send_message_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class ChatScreen extends StatefulWidget {
  final String name;
  final int? userId;
  final Chat chat;
  const ChatScreen({super.key, required this.userId, this.name = '', required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ImagePicker picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();
  String? image;
  late final ChatController _chats;

  @override
  void initState() {
    super.initState();

    final chatController = _chats = Provider.of<ChatController>(context, listen: false);
    image = chatController.userTypeIndex == 0 ? (widget.chat.customer?.imageFullUrl?.path ?? '') : (widget.chat.deliveryMan?.imageFullUrl?.path ?? '');

    chatController.setOpenConversation(widget.userId);
    chatController.getMessageList(widget.userId, 1);
    chatController.setEmojiPickerValue(false, notify: false);
  }

  @override
  void dispose() {
    _chats.clearOpenConversation();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: palette.surface,
        titleSpacing: 0,
        elevation: 0,
        shape: Border(bottom: BorderSide(color: palette.border)),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: palette.text),
        ),
        title: Row(children: [
          LavkooFaceWidget(name: widget.name, address: image, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 16, height: 1.3, color: palette.text)),
              Text(getTranslated(Provider.of<ChatController>(context, listen: false).userTypeIndex == 0 ? 'a_customer' : 'delivery-man', context)!,
                  style: robotoRegular.copyWith(fontSize: 12.5, height: 1.4, color: palette.mutedText)),
            ]),
          ),
          const SizedBox(width: 12),
        ]),
      ),
      body: Consumer<ChatController>(builder: (context, chatController, child) {
        final List<Message>? messages = chatController.messageModel?.message;
        final bool holdsPictures = (chatController.pickedMediaFileModelList?.isNotEmpty ?? false) && !chatController.isLoading;
        final bool holdsFiles = (chatController.pickedFiles?.isNotEmpty ?? false) && !chatController.isLoading;

        return Column(children: [
          Expanded(
            child: chatController.messageModel == null
                ? const ChatShimmerWidget()
                : (messages?.isEmpty ?? true)
                    ? LavkooEmptyWidget(
                        scene: LavkooScene.chat,
                        title: getTranslated('no_messages_here_yet', context)!,
                        note: getTranslated('no_messages_here_yet_note', context),
                      )
                    : Align(
                        alignment: Alignment.topCenter,
                        child: SingleChildScrollView(
                          reverse: true,
                          controller : _scrollController,
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          child: PaginatedListViewWidget(
                            reverse: true,
                            scrollController: _scrollController,
                            totalSize: chatController.messageModel?.totalSize,
                            offset: chatController.messageModel?.offset,
                            onPaginate: (int? offset) async => await chatController.getMessageList( widget.userId, offset!, reload: false),
                            itemView : ListView.builder(
                              itemCount: messages!.length,
                              padding: EdgeInsets.zero,
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              reverse: true,
                              itemBuilder: (context, index) => Column(mainAxisSize: MainAxisSize.min, children: [
                                if(_willShowDate(index, chatController.messageModel) != null)
                                  _day(context, messages[index].createdAt),
                                MessageBubbleWidget(
                                  message: messages[index],
                                  previous: (index != 0) ? messages[index -1 ] : null,
                                  next: index == (messages.length -1) ?  null : messages[index + 1],
                                ),
                              ]).animateListEntrance(index),
                            ),
                          ),
                        ),
                      ),
          ),

          if (chatController.isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(getTranslated('sending', context)!,
                    style: robotoMedium.copyWith(fontSize: 13, color: palette.mutedText)),
              ),
            ),

          if (chatController.hasPicked)
            const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())
          else if (holdsPictures)
            _held(context, height: 84, refusal: (chatController.pickedFIleCrossMaxLimit || chatController.pickedImageCrossMaxLength || chatController.singleFIleCrossMaxLimit)
                ? [
                    if (chatController.pickedImageCrossMaxLength)
                      "${getTranslated('can_not_select_more_than', context)!} ${AppConstants.maxLimitOfTotalFileSent.floor()} ${getTranslated('files', context)!}",
                    if (chatController.pickedFIleCrossMaxLimit)
                      "${getTranslated('total_images_size_can_not_be_more_than', context)!} ${AppConstants.maxLimitOfFileSentINConversation.floor()} MB",
                    if (chatController.singleFIleCrossMaxLimit)
                      "${getTranslated('single_file_size_can_not_be_more_than', context)!} "
                          "${(Provider.of<SplashController>(Get.context!, listen: false).configModel?.systemGeneralFileUploadMaxSize ?? AppConstants.maxSizeOfASingleFile)} MB",
                  ]
                : const [],
              children: [
                for (int index = 0; index < chatController.pickedMediaFileModelList!.length; index++)
                  _heldPicture(context, chatController, index),
              ],
            ),

          if (holdsFiles)
            _held(context, height: 60, refusal: (chatController.pickedFIleCrossMaxLimit || chatController.pickedFIleCrossMaxLength || chatController.singleFIleCrossMaxLimit)
                ? [
                    if (chatController.pickedFIleCrossMaxLength)
                      "${getTranslated('can_not_select_more_than', context)!} ${AppConstants.maxLimitOfTotalFileSent.floor()} ${getTranslated('files', context)!}",
                    if (chatController.pickedFIleCrossMaxLimit)
                      "${getTranslated('total_images_size_can_not_be_more_than', context)!} ${Provider.of<SplashController>(Get.context!, listen: false).configModel?.systemGeneralFileUploadMaxSize ?? AppConstants.maxLimitOfFileSentINConversation.floor()} MB",
                    if (chatController.singleFIleCrossMaxLimit)
                      "${getTranslated('single_file_size_can_not_be_more_than', context)!} ${Provider.of<SplashController>(Get.context!, listen: false).configModel?.systemGeneralFileUploadMaxSize ?? AppConstants.maxSizeOfASingleFile.floor()} MB",
                  ]
                : const [],
              children: [
                for (int index = 0; index < chatController.pickedFiles!.length; index++)
                  _heldFile(context, chatController, index),
              ],
            ),

          SendMessageWidget(id: widget.userId),
        ]);
      }),
    );
  }

  Widget _day(BuildContext context, String? moment) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? day = DayNames.dateOnly(moment);

    return day == null ? const SizedBox() : Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: ShapeDecoration(color: palette.surfaceAlt, shape: const StadiumBorder()),
      child: Text(DayNames.near(context, day),
          style: robotoMedium.copyWith(fontSize: 12.5, color: palette.mutedText)),
    );
  }

  /// What was picked and waits to be sent, and why it cannot be sent when it cannot.
  Widget _held(BuildContext context, {required double height, required List<String> refusal, required List<Widget> children}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      width: double.infinity,
      color: palette.surfaceAlt.withValues(alpha: .5),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: children.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, index) => children[index],
          ),
        ),
        for (final String reason in refusal)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Text(reason, style: robotoMedium.copyWith(fontSize: 13, height: 1.45, color: palette.error)),
          ),
      ]),
    );
  }

  Widget _heldPicture(BuildContext context, ChatController chatController, int index) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return SizedBox.square(
      dimension: 84,
      child: Stack(fit: StackFit.expand, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          child: Image.file(File(chatController.pickedMediaFileModelList![index].thumbnailPath ?? ''), fit: BoxFit.cover),
        ),
        if(chatController.pickedMediaFileModelList?[index].isVideo ?? false)
          Center(
            child: IconButton(
              tooltip: getTranslated('view', context),
              style: IconButton.styleFrom(backgroundColor: palette.primary, foregroundColor: palette.onPrimary),
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => MediaViewerScreen(
                  clickedIndex: index,
                  localMedia: chatController.getXFileFromMediaFileModel(chatController.pickedMediaFileModelList ?? []),
                ),
              )),
              icon: const Icon(Icons.play_arrow_rounded),
            ),
          ),
        PositionedDirectional(
          end: 0,
          top: 0,
          child: IconButton(
            tooltip: getTranslated('delete', context),
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(backgroundColor: palette.surface, foregroundColor: palette.error),
            onPressed: () => chatController.pickMultipleMedia(true,index: index),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ),
      ]),
    );
  }

  Widget _heldFile(BuildContext context, ChatController chatController, int index) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      width: 232,
      padding: const EdgeInsetsDirectional.only(start: 14),
      decoration: LavkooShape.paper(context),
      child: Row(children: [
        Icon(Icons.description_outlined, color: palette.primary),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(chatController.pickedFiles![index].name,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoMedium.copyWith(fontSize: 13.5, color: palette.text),
          ),
          Text(ImageValidationHelper.getFileSizeFromPlatformFileToString(chatController.pickedFiles![index]),
              style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
        ])),
        IconButton(
          tooltip: getTranslated('delete', context),
          onPressed: () => chatController.pickOtherFile(true, index: index),
          icon: Icon(Icons.close_rounded, size: 19, color: palette.error),
        ),
      ]),
    );
  }

  String? _willShowDate(int index, MessageModel? messageModel) {

    if(messageModel?.message == null) return null;

    final Message currentMessage = messageModel!.message![index];
    final nextMessage = index < ((messageModel.message?.length ?? 0) - 1) ? messageModel.message![index + 1] : null;

    DateTime? currentMessageDate = currentMessage.createdAt == null ? null : DateTime.tryParse(currentMessage.createdAt!)?.toLocal();
    DateTime? nextMessageDate = nextMessage?.createdAt == null ? null : DateTime.tryParse(nextMessage!.createdAt!)?.toLocal();
    bool isFirst = index == ((messageModel.message?.length ?? 0) - 1);

    if (isFirst || (nextMessageDate?.day != currentMessageDate?.day)) {
      return DateConverter.dateStringMonthYear(currentMessageDate);
    }
    return null;
  }
}



