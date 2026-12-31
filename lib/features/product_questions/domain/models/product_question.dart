/// What a customer asked about a product of the shop, and how far the answer has come.
class ProductQuestion {
  const ProductQuestion({
    required this.id,
    required this.status,
    required this.question,
    this.askedAt = '',
    this.askedBy = '',
    this.answer = '',
    this.productName = '',
    this.productPhoto,
  });

  factory ProductQuestion.fromJson(Map<String, dynamic> json) {
    final Map<dynamic, dynamic> product = json['product'] is Map
        ? json['product'] as Map
        : const <dynamic, dynamic>{};
    final Object? photo = product['thumbnail_full_url'];

    return ProductQuestion(
      id: int.parse('${json['id']}'),
      status: '${json['status']}',
      question: '${json['question'] ?? ''}',
      askedAt: '${json['asked_at'] ?? ''}',
      askedBy: '${json['asked_by'] ?? ''}',
      answer: '${json['answer'] ?? ''}',
      productName: '${product['name'] ?? ''}',
      productPhoto: photo is Map ? photo['path'] as String? : null,
    );
  }

  /// In the order somebody works through them: `waiting` for an answer, `answered` and not approved yet, `shown` to the customers, `hidden`.
  static const List<String> statuses = <String>[
    'waiting',
    'answered',
    'shown',
    'hidden'
  ];

  final int id;
  final String status;
  final String question;
  final String askedAt;
  final String askedBy;
  final String answer;
  final String productName;
  final String? productPhoto;
}
