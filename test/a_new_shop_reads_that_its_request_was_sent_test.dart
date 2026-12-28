import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/auth/widgets/register_successfull_dialog_widget.dart';

import 'support/a_page_with_words.dart';

void main() {
  for (final MapEntry<String, String> sentence in <String, String>{
    'ar': 'طلب فتح متجرك أُرسل بنجاح إلى الإدارة',
    'en': 'Your request to open a shop has been sent successfully to the platform',
  }.entries) {
    testWidgets('a new shop reads one whole sentence in ${sentence.key}',
        (WidgetTester tester) async {
      await openWithWords(tester, const RegisterSuccessfulWidget(),
          locale: Locale(sentence.key, sentence.key == 'ar' ? 'SA' : 'US'));

      expect(find.text(sentence.value), findsOneWidget);
    });
  }
}
