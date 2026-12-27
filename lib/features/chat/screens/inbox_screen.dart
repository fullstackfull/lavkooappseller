import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/chat_card_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/chat_header_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/helper/leave_page.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';

class InboxScreen extends StatefulWidget {
  final bool isBackButtonExist;
  final bool fromNotification;
  final int initIndex;
  const InboxScreen({super.key, this.isBackButtonExist = true, this.fromNotification = false, this.initIndex = 0});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final ScrollController _scrollController = ScrollController();

@override
  void initState() {
    if(widget.fromNotification) {
      Provider.of<ChatController>(context, listen: false).setUserTypeIndex(context, widget.initIndex, isUpdate: false);
    }

    Provider.of<ChatController>(context, listen: false).getChatList(context, 1, reload: true);

    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leavePage(context, home: const DashboardScreen());
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated('inbox', context),
          onBackPressed: () => leavePage(context, home: const DashboardScreen()),
        ),
        body: Consumer<ChatController>(builder: (context, chatProvider, child) {
          final List<Chat>? chats = chatProvider.chatModel?.chat;

          return Column(children: [
            const ChatHeaderWidget(),
            Expanded(
              child: chatProvider.chatModel == null
                  ? LavkooUnreadWidget(
                      why: chatProvider.whyNotRead(),
                      again: () => chatProvider.getChatList(context, 1),
                      waiting: const SingleChildScrollView(physics: NeverScrollableScrollPhysics(), child: LavkooBonesWidget(height: 74, count: 8, padding: EdgeInsets.fromLTRB(16, 4, 16, 16))),
                    )
                  : (chats?.isEmpty ?? true)
                      ? LavkooEmptyWidget(
                          scene: LavkooScene.chat,
                          title: getTranslated(chatProvider.userTypeIndex == 0 ? 'no_customer_found' : 'no_deliveryman_talks', context)!,
                          note: getTranslated('no_conversations_note', context),
                        )
                      : RefreshIndicator(
                          onRefresh: () async {
                            chatProvider.getChatList(context,1);
                          },
                          child: Scrollbar(
                            controller: _scrollController,
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              child: PaginatedListViewWidget(
                                reverse: false,
                                scrollController: _scrollController,
                                onPaginate: (int? offset) => chatProvider.getChatList(context,offset!, reload: false),
                                totalSize: chatProvider.chatModel!.totalSize,
                                offset: int.parse(chatProvider.chatModel!.offset!),
                                enabledPagination: chatProvider.chatModel == null,
                                itemView: LavkooRowsWidget(margin: EdgeInsets.zero, children: [
                                  for (final (int index, Chat chat) in chats!.indexed)
                                    ChatCardWidget(chat: chat, callBack: () => chatProvider.updateMessageSeen(index)),
                                ]),
                              ),
                            ),
                          ),
                        ),
            ),
          ]);
        }),
      ),
    );
  }
}
