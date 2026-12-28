import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/chat_shimmer_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/held_for_sending_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/message_bubble_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/send_message_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/talk_day_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One conversation: whose it is over it, what was said in bubbles that grow from the foot of the page,
/// and the answer over the thumb.
class ChatScreen extends StatefulWidget {
  final String name;
  final int? userId;
  final Chat chat;
  const ChatScreen(
      {super.key, required this.userId, this.name = '', required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  late final ChatController _chats = context.read<ChatController>();

  @override
  void initState() {
    super.initState();
    _chats.setOpenConversation(widget.userId);
    _chats.getMessageList(widget.userId, 1);
    _chats.setEmojiPickerValue(false, notify: false);
  }

  @override
  void dispose() {
    _chats.clearOpenConversation();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCustomer = _chats.userTypeIndex == 0;

    return Scaffold(
      appBar: _TalkHead(
        name: widget.name,
        address: isCustomer
            ? widget.chat.customer?.imageFullUrl?.path
            : widget.chat.deliveryMan?.imageFullUrl?.path,
        role: getTranslated(isCustomer ? 'a_customer' : 'delivery-man', context)!,
      ),
      body: Consumer<ChatController>(
        builder: (BuildContext context, ChatController chats, _) =>
            Column(children: <Widget>[
          Expanded(child: _whatWasSaid(chats)),
          if (chats.isLoading) const _OnItsWay(),
          HeldForSendingWidget(chats: chats),
          SendMessageWidget(id: widget.userId),
        ]),
      ),
    );
  }

  Widget _whatWasSaid(ChatController chats) {
    final List<Message>? messages = chats.messageModel?.message;
    if (messages == null) {
      return LavkooUnreadWidget(
        why: chats.whyTheTalkWasNotRead,
        again: () => chats.getMessageList(widget.userId, 1),
        waiting: const ChatShimmerWidget(),
      );
    }
    if (messages.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.chat,
        title: getTranslated('no_messages_here_yet', context)!,
        note: getTranslated('no_messages_here_yet_note', context),
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        reverse: true,
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: PaginatedListViewWidget(
          reverse: true,
          scrollController: _scrollController,
          totalSize: chats.messageModel?.totalSize,
          offset: chats.messageModel?.offset,
          onPaginate: (int? offset) =>
              chats.getMessageList(widget.userId, offset!, reload: false),
          itemView: ListView.builder(
            itemCount: messages.length,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            reverse: true,
            itemBuilder: (_, int at) =>
                Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              if (_dayThatBeginsWith(messages, at) case final DateTime day)
                TalkDayWidget(day: day),
              MessageBubbleWidget(
                key: ValueKey<int?>(messages[at].id),
                message: messages[at],
                previous: at == 0 ? null : messages[at - 1],
                next: at == messages.length - 1 ? null : messages[at + 1],
                isNewest: at == 0,
              ),
            ]),
          ),
        ),
      ),
    );
  }

  /// The day over a message, where the one before it was said on another day.
  DateTime? _dayThatBeginsWith(List<Message> messages, int at) {
    final DateTime? day = DayNames.dateOnly(messages[at].createdAt);
    final DateTime? before = at == messages.length - 1
        ? null
        : DayNames.dateOnly(messages[at + 1].createdAt);

    return day == before ? null : day;
  }
}

/// Whose conversation it is: a face, a name and what they are to the shop.
class _TalkHead extends StatelessWidget implements PreferredSizeWidget {
  const _TalkHead({required this.name, required this.role, this.address});

  final String name;
  final String role;
  final String? address;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AppBar(
      toolbarHeight: preferredSize.height,
      titleSpacing: 4,
      leadingWidth: 64,
      leading: Center(
        child: LavkooRoundButtonWidget(
          icon: Icons.arrow_back_ios,
          label: MaterialLocalizations.of(context).backButtonTooltip,
          size: 44,
          onTap: () => Navigator.of(context).pop(),
        ),
      ),
      title: Row(children: <Widget>[
        LavkooFaceWidget(name: name, address: address, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.title.copyWith(color: palette.text)),
                Text(role,
                    style: LavkooType.note
                        .copyWith(fontSize: 13, color: palette.mutedText)),
              ]),
        ),
        const SizedBox(width: 12),
      ]),
    );
  }
}

/// A message has left the hand and has not arrived.
class _OnItsWay extends StatelessWidget {
  const _OnItsWay();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: 6,
          children: <Widget>[
            Icon(Icons.schedule_rounded, size: 16, color: palette.mutedText),
            Text(getTranslated('sending', context)!,
                style: LavkooType.small.copyWith(color: palette.mutedText)),
          ]),
    );
  }
}
