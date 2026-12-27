import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/product_review_model.dart';

void main() {
  test('one review of four stars is all of the reviews', () {
    expect(
        GroupWiseRating.sharesOf(
            <GroupWiseRating>[GroupWiseRating(rating: 4, total: 1)]),
        <int, double>{4: 1});
  });

  test('the shares of many reviews are parts of one whole', () {
    final Map<int, double> shares = GroupWiseRating.sharesOf(<GroupWiseRating>[
      GroupWiseRating(rating: 5, total: 30),
      GroupWiseRating(rating: 4, total: 6),
      GroupWiseRating(rating: 1, total: 4),
    ]);

    expect(shares, <int, double>{5: 0.75, 4: 0.15, 1: 0.1});
  });

  test('no reviews, no shares', () {
    expect(GroupWiseRating.sharesOf(null), isEmpty);
    expect(GroupWiseRating.sharesOf(<GroupWiseRating>[]), isEmpty);
  });
}
