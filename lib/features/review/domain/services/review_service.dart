

import 'package:syriacosmeticsmanger/features/review/domain/repositories/product_review_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/review/domain/services/review_service_interface.dart';

class ReviewService implements ReviewServiceInterface{
  final ProductReviewRepositoryInterface productReviewRepoInterface;
  ReviewService({required this.productReviewRepoInterface});

  @override
  Future filterProductReviewList(int? productId, String? customerId, int status, String? from, String? to, {String? search}) {
    return productReviewRepoInterface.filterProductReviewList(productId, customerId, status, from, to, search: search);
  }

  @override
  Future productReviewList() {
    return productReviewRepoInterface.productReviewList();
  }

  @override
  Future reviewStatusOnOff(int? reviewId, int status) {
    return productReviewRepoInterface.reviewStatusOnOff(reviewId, status);
  }

  @override
  Future getProductWiseReviewList(int? productId, int offset) {
    return productReviewRepoInterface.getProductWiseReviewList(productId, offset);
  }


  @override
  Future sendReviewReply(int? reviewId,String replyText) {
    return productReviewRepoInterface.sendReviewReply(reviewId, replyText);
  }

}