abstract class ProductQuestionRepositoryInterface {
  Future<dynamic> getQuestions({required int page, String? status});
  Future<dynamic> answer(int id, String words);
}
