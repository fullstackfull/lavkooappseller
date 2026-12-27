import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_body.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/custom_image_pick_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';


class SendMessageWidget extends StatefulWidget {
  final int? id;
  const SendMessageWidget({super.key, this.id});

  @override
  State<SendMessageWidget> createState() => _SendMessageWidgetState();
}



class _SendMessageWidgetState extends State<SendMessageWidget> {
  final TextEditingController _controller = TextEditingController();
  bool emojiPicker = false;

  @override
  void initState() {
    super.initState();
    // The board of faces writes into the box by itself, so the box is listened to and not only the keyboard.
    _controller.addListener(_onWritten);
    // What was written to someone else and left unsent does not light the button of this talk.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onWritten();
    });
  }

  void _onWritten() {
    _toggleSendingButtonActive(context.read<ChatController>(), _controller.text.trim());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isSendingButtonActive(ChatController chatController){
    bool mediaCheck =  !chatController.pickedImageCrossMaxLength && !chatController.pickedFIleCrossMaxLength;
    bool textExist = (_controller.text.trim().isNotEmpty || chatController.isSendButtonActive);
    bool limitCheck = !chatController.pickedFIleCrossMaxLimit && !chatController.singleFIleCrossMaxLimit;
    return textExist && mediaCheck && limitCheck;
  }

  void _toggleSendingButtonActive(ChatController chatController, String newText){
    bool isMediaActive = (chatController.pickedMediaFileModelList?.isNotEmpty ?? false) || (chatController.pickedFiles?.isNotEmpty ?? false);
    if(!isMediaActive){
      if(newText.isNotEmpty && !chatController.isSendButtonActive ) {
        chatController.toggleSendButtonActivity();
      }else if(newText.isEmpty && chatController.isSendButtonActive) {
        chatController.toggleSendButtonActivity();
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<ChatController>(
      builder: (context, chatController, _) {
        final LavkooPalette palette = LavkooPalette.of(context);
        final bool isReady = _isSendingButtonActive(chatController);

        return DecoratedBox(
          decoration: LavkooShape.bar(context),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(6, 8, 10, 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  IconButton(
                    tooltip: getTranslated('add_photos_or_a_video', context),
                    onPressed: () => showLavkooSheet(context, (context) => CustomImagePickBottomSheet(chatController)),
                    icon: Icon(Icons.photo_camera_outlined, color: palette.primary),
                  ),
                  IconButton(
                    tooltip: getTranslated('attach_a_file', context),
                    onPressed: () => chatController.pickOtherFile(false),
                    icon: Icon(Icons.attach_file_rounded, color: palette.primary),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: robotoRegular.copyWith(fontSize: 15, height: 1.4, color: palette.text),
                      keyboardType: TextInputType.multiline,
                      minLines: 1,
                      maxLines: 5,
                      onTap: (){
                        setState(() {
                          emojiPicker = false;
                          chatController.setEmojiPickerValue(false, notify: true);
                        });
                      },
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: getTranslated('type_here', context),
                        contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 13, 8, 13),
                        suffixIcon: IconButton(
                          tooltip: getTranslated('emoji', context),
                          onPressed: () {
                            setState(() {
                              chatController.setEmojiPickerValue(!emojiPicker, notify: true);
                              emojiPicker = !emojiPicker;
                              FocusManager.instance.primaryFocus?.unfocus();
                            });
                          },
                          icon: Icon(emojiPicker ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                              color: palette.mutedText),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: getTranslated('send', context),
                    onPressed: chatController.isLoading || !isReady ? null : () {
                      MessageBody messageBody = MessageBody(sellerId: widget.id, message: _controller.text.trim());
                      chatController.sendMessage(messageBody).then((value){
                        if(value.statusCode == 200){
                          _controller.clear();
                          if (chatController.isSendButtonActive) chatController.toggleSendButtonActivity();
                        }
                      });
                    },
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(LavkooShape.touch),
                      backgroundColor: palette.primary,
                      foregroundColor: palette.onPrimary,
                      disabledBackgroundColor: palette.surfaceAlt,
                      disabledForegroundColor: palette.mutedText,
                    ),
                    icon: chatController.isLoading
                        ? SizedBox.square(
                            dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: palette.primary))
                        : const Icon(Icons.send_rounded, size: 21),
                  ),
                ]),
              ),

              if(emojiPicker)
                SizedBox(height: 250,
                  child: EmojiPicker(
                    onBackspacePressed: () {
                    },
                    textEditingController: _controller,
                    config: Config(
                      height: 256,
                      checkPlatformCompatibility: true,
                      emojiViewConfig: EmojiViewConfig(
                        backgroundColor: palette.surface,
                        noRecents: Text(getTranslated('no_faces_used_yet', context)!,
                            textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 15, color: palette.mutedText)),
                        // Issue: https://github.com/flutter/flutter/issues/28894
                        emojiSizeMax: 28 *
                            (foundation.defaultTargetPlatform ==
                                TargetPlatform.iOS
                                ? 1.2
                                : 1.0),
                      ),
                      skinToneConfig: const SkinToneConfig(),
                      categoryViewConfig: CategoryViewConfig(
                        backgroundColor: palette.surface,
                        dividerColor: palette.border,
                        indicatorColor: palette.primary,
                        iconColor: palette.mutedText,
                        iconColorSelected: palette.primary,
                      ),
                      bottomActionBarConfig: BottomActionBarConfig(
                        backgroundColor: palette.surfaceAlt,
                        buttonColor: palette.surfaceAlt,
                        buttonIconColor: palette.primary,
                      ),
                      searchViewConfig: SearchViewConfig(
                        backgroundColor: palette.surface,
                        buttonIconColor: palette.primary,
                        hintText: getTranslated('search', context),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        );
      }
    );
  }
}
