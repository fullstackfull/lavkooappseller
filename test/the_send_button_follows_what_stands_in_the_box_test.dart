import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/controllers/chat_controller.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/services/chat_service_interface.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/send_message_widget.dart';

import 'support/a_page_with_words.dart';

class _Talks implements ChatServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

bool _canSend(WidgetTester tester) =>
    tester
        .widget<IconButton>(find.ancestor(
            of: find.byIcon(Icons.send_rounded),
            matching: find.byType(IconButton)))
        .onPressed !=
    null;

void main() {
  testWidgets('a face alone can be sent, and nothing written cannot',
      (WidgetTester tester) async {
    final ChatController talks = ChatController(chatServiceInterface: _Talks());
    final List<SingleChildWidget> providers = <SingleChildWidget>[
      ChangeNotifierProvider<ChatController>.value(value: talks)
    ];
    talks.toggleSendButtonActivity();
    await openWithWords(tester, const Scaffold(body: SendMessageWidget(id: 3)),
        locale: const Locale('ar', 'SA'), providers: providers);
    await tester.pump();
    expect(_canSend(tester), isFalse,
        reason: 'nothing stands in the box of this talk');

    await tester.tap(find.byIcon(Icons.emoji_emotions_outlined));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No Recents'), findsNothing);

    tester
        .widget<EmojiPicker>(find.byType(EmojiPicker))
        .textEditingController!
        .text = '😀';
    await tester.pump();
    expect(_canSend(tester), isTrue);

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.pump();
    expect(_canSend(tester), isFalse);
  });
}
