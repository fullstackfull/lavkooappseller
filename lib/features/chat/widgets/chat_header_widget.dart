import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// Whose messages are read, those of the customers or of the riders, and the search for one of them.
class ChatHeaderWidget extends StatefulWidget {
  const ChatHeaderWidget({super.key});

  @override
  State<ChatHeaderWidget> createState() => _ChatHeaderWidgetState();
}

class _ChatHeaderWidgetState extends State<ChatHeaderWidget> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  void _search(String name) {
    final ChatController chats = context.read<ChatController>();
    if (name.isEmpty) {
      chats.getChatList(context, 1, reload: true);
    } else {
      chats.searchedChatList(context, name);
    }
  }

  void _readThoseOf(int whom) {
    _textEditingController.clear();
    context.read<ChatController>().setUserTypeIndex(context, whom);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Column(spacing: 12, children: <Widget>[
          LavkooSegmentsWidget<int>(
            segments: <int, String>{
              0: getTranslated('customers', context)!,
              1: getTranslated('riders', context)!,
            },
            chosen: context.watch<ChatController>().userTypeIndex,
            onChosen: _readThoseOf,
          ),
          CustomSearchFieldWidget(
            controller: _textEditingController,
            hint: getTranslated('search_a_conversation', context),
            prefix: Images.iconsSearch,
            iconPressed: () {},
            onChanged: (dynamic name) => _search('$name'),
          ),
        ]),
      );
}
