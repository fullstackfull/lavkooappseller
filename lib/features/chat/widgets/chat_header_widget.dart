import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';


class ChatHeaderWidget extends StatefulWidget {
  const ChatHeaderWidget({super.key});

  @override
  State<ChatHeaderWidget> createState() => _ChatHeaderWidgetState();
}

class _ChatHeaderWidgetState extends State<ChatHeaderWidget> {
  final TextEditingController _textEditingController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Consumer<ChatController>(
        builder: (context, chat, _) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CustomSearchFieldWidget(
                controller: _textEditingController,
                hint: getTranslated('search_a_conversation', context),
                prefix: Images.iconsSearch,
                iconPressed: () => (){},
                onSubmit: (text) => (){},
                onChanged: (value){
                  if(value.toString().isNotEmpty){
                    chat.searchedChatList(context, value);
                  }
                  if(value.toString().isEmpty){
                    chat.getChatList(context, 1, reload: true);
                  }
                },
              ),
              const SizedBox(height: 10),
              LavkooChoicesWidget<int>(
                padding: EdgeInsets.zero,
                choices: {
                  0: getTranslated('customers', context)!,
                  1: getTranslated('delivery-man', context)!,
                },
                chosen: chat.userTypeIndex,
                onChosen: (index) {
                  _textEditingController.clear();
                  chat.setUserTypeIndex(context, index);
                },
              ),
            ]),
          );
        }
    );
  }
}
