import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/message_file_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/message_pictures_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One message with everything that was sent with it. The last of a run bears its hour and, from the other
/// side, the face; a touch tells the day and the hour of any other.
class MessageBubbleWidget extends StatelessWidget {
  final Message message;

  /// The message below it, which was said after it.
  final Message? previous;

  /// The message above it, which was said before it.
  final Message? next;

  /// The last word of the conversation rises into its place.
  final bool isNewest;
  const MessageBubbleWidget(
      {super.key,
      required this.message,
      this.previous,
      this.next,
      this.isNewest = false});

  static const double _face = 32;

  @override
  Widget build(BuildContext context) => Consumer<ChatController>(
        builder: (BuildContext context, ChatController chats, _) {
          final bool isMine = message.sentBySeller ?? false;
          final bool endsARun =
              !chats.isSameUserWithPreviousMessage(previous, message) ||
                  chats.getChatTimeWithPrevious(message, previous).isNotEmpty;
          final bool goesOn = chats.isSameUserWithNextMessage(message, next) &&
              chats.getChatTime(message.createdAt!, next?.createdAt).isEmpty;
          final Widget said = Padding(
            padding: EdgeInsets.only(top: goesOn ? 4 : 14),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  if (!isMine) ...<Widget>[
                    if (endsARun)
                      LavkooFaceWidget(
                          name: _name(chats) ?? '',
                          address: _address(chats),
                          size: _face)
                    else
                      const SizedBox(width: _face),
                    const SizedBox(width: 8),
                  ],
                  Expanded(child: _content(context, chats, isMine, endsARun)),
                ]),
          );

          return isNewest ? _Rising(child: said) : said;
        },
      );

  Widget _content(
      BuildContext context, ChatController chats, bool isMine, bool endsARun) {
    final List<Attachment> pictures = _sent('media');
    final List<Attachment> files = _sent('file');
    final bool hasWords = message.message?.isNotEmpty ?? false;
    final bool isTouched = chats.onMessageTimeShowID == '${message.id}';
    final String? when = isTouched
        ? DayNames.dayAndHour(context, message.createdAt)
        : endsARun
            ? DayNames.hour(context, message.createdAt)
            : null;

    return Column(
        crossAxisAlignment:
            isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        spacing: 6,
        children: <Widget>[
          if (pictures.isNotEmpty)
            MessagePicturesWidget(pictures: pictures, isMine: isMine),
          for (final Attachment file in files) MessageFileWidget(file: file),
          if (hasWords)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => chats.toggleOnClickMessage(
                  onMessageTimeShowID: '${message.id}'),
              child: LavkooBubbleWidget(
                isMine: isMine,
                isLastOfRun: endsARun,
                when: when,
                child: Text(lavkooApart(message.message!)),
              ),
            )
          else if (when != null)
            Text(when,
                style: LavkooType.small.copyWith(
                    fontWeight: FontWeight.w500,
                    color: LavkooPalette.of(context).mutedText)),
        ]);
  }

  List<Attachment> _sent(String kind) => <Attachment>[
        for (final Attachment sent in message.attachment ?? <Attachment>[])
          if (sent.type == kind) sent
      ];

  String? _name(ChatController chats) => chats.userTypeIndex == 0
      ? message.customer?.fName
      : message.deliveryMan?.fName;

  String? _address(ChatController chats) => chats.userTypeIndex == 0
      ? message.customer?.imageFullUrl?.path
      : message.deliveryMan?.imageFullUrl?.path;
}

/// Comes up a little from the answer beneath it, once.
class _Rising extends StatelessWidget {
  const _Rising({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(
            begin: LavkooMotion.isReducedByDevice(context) ? 1 : 0, end: 1),
        duration: LavkooMotion.lightOut,
        curve: LavkooMotion.curve,
        builder: (_, double way, Widget? message) => Opacity(
          opacity: way,
          child: Transform.translate(
              offset: Offset(0, 22 * (1 - way)), child: message),
        ),
        child: child,
      );
}
