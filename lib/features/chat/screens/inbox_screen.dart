import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_person.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/chat_screen.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/chat_card_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/chat_header_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/unread_voices_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/leave_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Who wrote to the shop: the faces of those who were not read yet, and every conversation under the day
/// it was last spoken in.
class InboxScreen extends StatefulWidget {
  final bool isBackButtonExist;
  final bool fromNotification;
  final int initIndex;
  const InboxScreen(
      {super.key,
      this.isBackButtonExist = true,
      this.fromNotification = false,
      this.initIndex = 0});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

/// A conversation, who it is with, and its place in the list the server gave.
typedef _Talk = (int at, Chat chat, ChatPerson person);

class _InboxScreenState extends State<InboxScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final ChatController chats = context.read<ChatController>();
    if (widget.fromNotification) {
      chats.setUserTypeIndex(context, widget.initIndex, isUpdate: false);
    }
    chats.getChatList(context, 1, reload: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _leave() => leavePage(context, home: const DashboardScreen());

  void _open(_Talk talk) {
    final ChatController chats = context.read<ChatController>();
    final (int at, Chat chat, ChatPerson person) = talk;
    chats.seenMessage(context, person.id, person.id);
    chats.updateMessageSeen(at);

    if (!person.canBeAnswered) {
      showCustomSnackBarWidget(
          getTranslated('customer_was_deleted', context), context,
          sanckBarType: SnackBarType.warning);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            ChatScreen(userId: person.id, name: person.name, chat: chat)));
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, _) {
          if (!didPop) _leave();
        },
        child: Scaffold(
          appBar: CustomAppBarWidget(
              title: getTranslated('inbox', context), onBackPressed: _leave),
          body: Column(children: <Widget>[
            const ChatHeaderWidget(),
            Expanded(
              child: Consumer<ChatController>(
                  builder: (_, ChatController chats, __) => _talks(chats)),
            ),
          ]),
        ),
      );

  Widget _talks(ChatController chats) {
    final List<Chat>? list = chats.chatModel?.chat;
    if (list == null) {
      return LavkooUnreadWidget(
        why: chats.whyNotRead(),
        again: () => chats.getChatList(context, 1),
        waiting: const SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: LavkooBonesWidget(
              height: 78,
              count: 7,
              padding: EdgeInsetsDirectional.fromSTEB(74, 8, 16, 16)),
        ),
      );
    }
    final bool isCustomer = chats.userTypeIndex == 0;
    if (list.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.chat,
        title: getTranslated(
            isCustomer ? 'no_customer_found' : 'no_deliveryman_talks',
            context)!,
        note: getTranslated('no_conversations_note', context),
      );
    }
    final List<_Talk> talks = <_Talk>[
      for (final (int at, Chat chat) in list.indexed)
        (at, chat, ChatPerson.of(context, chat, isCustomer: isCustomer))
    ];

    return RefreshIndicator(
      onRefresh: () => chats.getChatList(context, 1),
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        child: PaginatedListViewWidget(
          reverse: false,
          scrollController: _scrollController,
          onPaginate: (int? offset) =>
              chats.getChatList(context, offset!, reload: false),
          totalSize: chats.chatModel!.totalSize,
          offset: int.tryParse('${chats.chatModel!.offset}') ?? 1,
          itemView: _wall(talks),
        ),
      ),
    );
  }

  Widget _wall(List<_Talk> talks) {
    final List<_Talk> unread = <_Talk>[
      for (final _Talk talk in talks)
        if ((talk.$2.unseenMessageCount ?? 0) > 0) talk
    ];
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (unread.isNotEmpty) ...<Widget>[
            UnreadVoicesWidget(
              voices: <(ChatPerson, int)>[
                for (final _Talk talk in unread)
                  (talk.$3, talk.$2.unseenMessageCount!)
              ],
              onOpen: (int at) => _open(unread[at]),
            ),
            const SizedBox(height: 26),
          ],
          for (final (int at, _Talk talk) in talks.indexed) ...<Widget>[
            if (_beginsADay(talks, at))
              Padding(
                padding: EdgeInsets.only(top: at == 0 ? 0 : 14, bottom: 10),
                child: Text(
                    DayNames.near(
                        context, DayNames.dateOnly(talk.$2.createdAt)!),
                    style: LavkooType.small.copyWith(color: palette.mutedText)),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ChatCardWidget(
                  chat: talk.$2, person: talk.$3, onOpen: () => _open(talk)),
            ),
          ],
        ]);
  }

  bool _beginsADay(List<_Talk> talks, int at) {
    final DateTime? day = DayNames.dateOnly(talks[at].$2.createdAt);
    return day != null &&
        (at == 0 || day != DayNames.dateOnly(talks[at - 1].$2.createdAt));
  }
}
