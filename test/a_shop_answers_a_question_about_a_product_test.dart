import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/product_questions/controllers/product_question_controller.dart';
import 'package:syriacosmeticsmanger/features/product_questions/domain/repositories/product_question_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/product_questions/screens/product_questions_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';

import 'support/a_page_with_words.dart';

class _Platform implements ProductQuestionRepositoryInterface {
  final List<String?> askedFor = <String?>[];
  final List<(int, String)> answers = <(int, String)>[];

  @override
  Future<ApiResponse> getQuestions({required int page, String? status}) async {
    askedFor.add(status);
    final bool isAnswered = answers.isNotEmpty;

    return answered(<String, Object?>{
      'total_size': status == 'hidden' ? 0 : 1,
      'counts': <String, int>{
        'waiting': isAnswered ? 0 : 1,
        'answered': isAnswered ? 1 : 0,
      },
      'questions': <Object>[
        if (status != 'hidden')
          <String, Object?>{
            'id': 5,
            'status': isAnswered ? 'answered' : 'waiting',
            'question': 'هل يناسب البشرة الجافة؟',
            'asked_at': '2026-12-01T10:00:00+00:00',
            'asked_by': 'سارة',
            'answer': isAnswered ? answers.last.$2 : null,
            'product': <String, Object?>{
              'id': 9,
              'name': 'كريم',
              'thumbnail_full_url': null
            },
          },
      ],
    });
  }

  @override
  Future<ApiResponse> answer(int id, String words) async {
    if (words == 'لا') return ApiResponse.withError('too_short');
    answers.add((id, words));

    return answered(<String, Object?>{'message': 'ok'});
  }
}

void main() {
  late _Platform platform;

  Future<void> open(WidgetTester tester) async {
    platform = _Platform();
    await openWithWords(tester, const ProductQuestionsScreen(),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<ProductQuestionController>(
              create: (_) => ProductQuestionController(repository: platform)),
        ]);
    await tester.pumpAndSettle();
  }

  testWidgets('a waiting question is answered, and then waits for approval',
      (WidgetTester tester) async {
    await open(tester);
    expect(find.text('هل يناسب البشرة الجافة؟'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.reply_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(platform.answers, isEmpty, reason: 'nothing was written yet');

    await tester.enterText(find.byType(TextField), 'لا');
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(find.text('too_short'), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' نعم، يناسبها ');
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
    expect(platform.answers, <(int, String)>[(5, 'نعم، يناسبها')]);
    expect(find.text('نعم، يناسبها'), findsOneWidget);
    expect(find.text('عدّل الجواب'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the list keeps to what was chosen', (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('مخفي'));
    await tester.pumpAndSettle();

    expect(platform.askedFor, <String?>[null, 'hidden']);
    expect(find.text('لا أسئلة هنا'), findsOneWidget);
  });

  test('a platform that says nothing of its features offers none of them', () {
    expect(ConfigModel().offers('product_questions'), isFalse);
    expect(
        ConfigModel.fromJson(<String, dynamic>{
          'colors': <Object>[],
          'unit': <Object>[],
          'features': <String, dynamic>{
            'product_questions': true,
            'other': false
          }
        }).features,
        <String>{'product_questions'});
  });
}
