import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_person.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/unread_mark_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One conversation: a face, and the last thing that was said in a bubble that points to it.
class ChatCardWidget extends StatelessWidget {
  const ChatCardWidget({
    super.key,
    required this.chat,
    required this.person,
    required this.onOpen,
  });

  final Chat chat;
  final ChatPerson person;
  final VoidCallback onOpen;

  static const Radius _round = Radius.circular(20);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int unread = chat.unseenMessageCount ?? 0;

    return LavkooPressWidget(
      onTap: onOpen,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
        LavkooFaceWidget(name: person.name, address: person.address, size: 48),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 11, 14, 12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: const BorderRadiusDirectional.only(
                  topStart: _round,
                  topEnd: _round,
                  bottomEnd: _round,
                  bottomStart: Radius.circular(5)),
              border: Border.all(
                  color: unread > 0 ? palette.accent : palette.border),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(children: <Widget>[
                    Expanded(
                      child: Text(person.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              LavkooType.label.copyWith(color: palette.text)),
                    ),
                    const SizedBox(width: 10),
                    Text(DayNames.hour(context, chat.createdAt),
                        style: LavkooType.small.copyWith(
                            fontWeight: FontWeight.w500,
                            color: palette.mutedText)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: <Widget>[
                    Expanded(child: _lastSaid(context, palette, unread > 0)),
                    if (unread > 0) ...<Widget>[
                      const SizedBox(width: 10),
                      UnreadMarkWidget(count: unread),
                    ],
                  ]),
                ]),
          ),
        ),
      ]),
    );
  }

  Widget _lastSaid(BuildContext context, LavkooPalette palette, bool isNew) {
    final bool isMine =
        chat.sentByCustomer == false && chat.sentByDeliveryMan == false;
    final bool isAttachment =
        (chat.message?.isEmpty ?? true) && chat.attachment != null;

    return Text.rich(
      TextSpan(children: <InlineSpan>[
        if (isMine)
          TextSpan(
              text: '${getTranslated('you_wrote', context)}: ',
              style: TextStyle(color: palette.mutedText)),
        TextSpan(
            text: isAttachment
                ? getTranslated('sent_attachment', context)
                : lavkooApart(chat.message ?? '')),
      ]),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: LavkooType.note.copyWith(
          height: 1.5,
          fontWeight: isNew ? FontWeight.w700 : FontWeight.w500,
          color: isNew ? palette.text : palette.secondText),
    );
  }
}
