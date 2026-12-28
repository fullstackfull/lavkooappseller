import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_body.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/custom_image_pick_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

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


  Future<void> _send(ChatController chats) async {
    final http.StreamedResponse answer = await chats.sendMessage(
        MessageBody(sellerId: widget.id, message: _controller.text.trim()));
    if (answer.statusCode != 200) return;

    LavkooHaptics.light();
    _controller.clear();
    if (chats.isSendButtonActive) chats.toggleSendButtonActivity();
  }

  void _swapFacesAndKeys(ChatController chats) => setState(() {
        chats.setEmojiPickerValue(!emojiPicker, notify: true);
        emojiPicker = !emojiPicker;
        FocusManager.instance.primaryFocus?.unfocus();
      });

  Widget _field(ChatController chats, LavkooPalette palette) => TextField(
        controller: _controller,
        style: LavkooType.note.copyWith(fontSize: 15, height: 1.4, color: palette.text),
        keyboardType: TextInputType.multiline,
        minLines: 1,
        maxLines: 5,
        onTap: () => setState(() {
          emojiPicker = false;
          chats.setEmojiPickerValue(false, notify: true);
        }),
        decoration: InputDecoration(
          isDense: true,
          hintText: getTranslated('type_here', context),
          contentPadding: const EdgeInsetsDirectional.fromSTEB(18, 14, 8, 14),
          suffixIcon: IconButton(
            tooltip: getTranslated('emoji', context),
            onPressed: () => _swapFacesAndKeys(chats),
            icon: Icon(emojiPicker ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined, color: palette.mutedText),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatController>(
      builder: (context, chatController, _) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return DecoratedBox(
          decoration: LavkooShape.bar(context),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: 8, children: [
                  LavkooRoundButtonWidget(
                    icon: Icons.add_rounded,
                    label: getTranslated('add_photos_or_a_video', context)!,
                    size: 50,
                    onTap: () => showLavkooSheet<void>(context, (_) => CustomImagePickBottomSheet(chatController)),
                  ),
                  Expanded(child: _field(chatController, palette)),
                  _SendButton(
                    isOnItsWay: chatController.isLoading,
                    onSend: chatController.isLoading || !_isSendingButtonActive(chatController)
                        ? null
                        : () => _send(chatController),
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
                            textAlign: TextAlign.center, style: LavkooType.note.copyWith(fontSize: 15, color: palette.mutedText)),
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

/// Lies in the shade while there is nothing to send, and is lit once there is.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.isOnItsWay, required this.onSend});

  final bool isOnItsWay;
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isLit = onSend != null;

    return AnimatedContainer(
      duration: LavkooMotion.isReducedByDevice(context) ? Duration.zero : LavkooMotion.lightOut,
      curve: LavkooMotion.curve,
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isLit ? LavkooLight.sandLamp : <Color>[for (final Color _ in LavkooLight.sandLamp) palette.fill],
        ),
      ),
      child: IconButton(
        tooltip: getTranslated('send', context),
        onPressed: onSend,
        icon: Icon(
          isOnItsWay ? Icons.schedule_rounded : Icons.send_rounded,
          size: 22,
          color: isLit ? LavkooLight.onSandLamp : palette.mutedText,
        ),
      ),
    );
  }
}
