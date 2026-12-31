import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/product_questions/domain/models/product_question.dart';
import 'package:syriacosmeticsmanger/features/product_questions/domain/repositories/product_question_repository_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// The questions about the products of the shop, a page at a time, and the answer to one of them.
class ProductQuestionController with ChangeNotifier, TellsWhatWasNotRead {
  ProductQuestionController({required this.repository});

  final ProductQuestionRepositoryInterface repository;

  List<ProductQuestion> questions = const <ProductQuestion>[];
  Map<String, int> counts = const <String, int>{};
  String? status;
  bool isLoading = true;
  bool isSending = false;
  int _page = 0;
  int _total = 0;

  bool get hasMore => questions.length < _total;

  Future<void> choose(String? of) {
    status = of;
    questions = const <ProductQuestion>[];

    return load();
  }

  Future<void> load() => _read(1);

  Future<void> more() => _read(_page + 1);

  Future<void> _read(int page) async {
    final String? asked = status;
    isLoading = true;
    readsAgain();
    notifyListeners();
    final ApiResponse answer =
        await repository.getQuestions(page: page, status: asked) as ApiResponse;
    if (asked != status) return;

    if (answer.response?.statusCode == 200) {
      final Map<String, dynamic> told =
          Map<String, dynamic>.from(answer.response!.data as Map);
      _page = page;
      _total = int.tryParse('${told['total_size']}') ?? 0;
      counts = <String, int>{
        for (final MapEntry<dynamic, dynamic> one
            in (told['counts'] as Map? ?? const <dynamic, dynamic>{}).entries)
          '${one.key}': int.tryParse('${one.value}') ?? 0
      };
      questions = <ProductQuestion>[
        if (page > 1) ...questions,
        for (final Object? one
            in told['questions'] as List? ?? const <dynamic>[])
          if (one is Map)
            ProductQuestion.fromJson(Map<String, dynamic>.from(one))
      ];
    } else {
      wasNotRead(answer);
    }
    isLoading = false;
    notifyListeners();
  }

  /// Sends the answer, and says why it was not taken, or nothing once it was.
  Future<String?> answer(ProductQuestion question, String words) async {
    isSending = true;
    notifyListeners();
    final ApiResponse answer =
        await repository.answer(question.id, words) as ApiResponse;
    isSending = false;
    notifyListeners();
    if (answer.response?.statusCode != 200) return ApiChecker.reasonOf(answer);
    await load();

    return null;
  }
}
