import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/product_review_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/rating_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_review_item_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';

class ProductReviewWidget extends StatefulWidget {
  final Product? productModel;
  const ProductReviewWidget({super.key, this.productModel});
  @override
  State<ProductReviewWidget> createState() => _ProductReviewWidgetState();
}

class _ProductReviewWidgetState extends State<ProductReviewWidget> {
  final ScrollController scrollController = ScrollController();

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async{
        Provider.of<ProductReviewController>(context, listen: false).getProductWiseReviewList(context, 1, widget.productModel!.id);
      },
      child: Consumer<ProductReviewController>(
          builder: (context, review,_) {
            double fiveStar = 0.0, fourStar = 0.0, threeStar = 0.0, twoStar = 0.0, oneStar = 0.0;

            if(review.productReviewModel != null && review.productReviewModel!.groupWiseRating!.isNotEmpty){
              List<GroupWiseRating> rating = review.productReviewModel!.groupWiseRating!;
              for(int i =0 ; i< rating.length; i++){
                if(rating[i].rating == 1){
                  oneStar = (rating[i].rating! * rating[i].total!) / (rating.length * 5);
                }
                if(rating[i].rating == 2){
                  twoStar = (rating[i].rating! * rating[i].total!) / (rating.length * 5);
                }
                if(rating[i].rating == 3){
                  threeStar = (rating[i].rating! * rating[i].total!) / (rating.length * 5);
                }
                if(rating[i].rating == 4){
                  fourStar = (rating[i].rating! * rating[i].total!) / (rating.length * 5);
                }
                if(rating[i].rating == 5){
                  fiveStar = (rating[i].rating! * rating[i].total!) / (rating.length * 5);
                }
              }
            }

            if (review.productReviewModel == null) return const LavkooBonesWidget(height: 150, count: 4);

            final bool hasReviews = (review.productReviewModel?.totalSize ?? 0) > 0;

            return ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: hasReviews ? [
                _summary(review, {
                  'excellent': fiveStar,
                  'good': fourStar,
                  'average': threeStar,
                  'below_average': twoStar,
                  'poor': oneStar,
                }),
                LavkooSectionTitleWidget(title: getTranslated('review_list', context)!, padding: const EdgeInsets.only(top: 6, bottom: 10)),
                PaginatedListViewWidget(
                  reverse: false,
                  scrollController: scrollController,
                  totalSize: review.productReviewModel!.totalSize,
                  offset: review.productReviewModel != null ? int.parse(review.productReviewModel!.offset!) : null,
                  onPaginate: (int? offset) async {
                    await review.getProductWiseReviewList(context, offset!, widget.productModel!.id);
                  },
                  itemView: Column(children: [
                    for (final (int index, reviewModel) in review.productReviewList.indexed)
                      ProductReviewItemWidget(reviewModel: reviewModel, index: index, productId: widget.productModel!.id!),
                  ]),
                ),
              ] : [
                const SizedBox(height: 40),
                NoDataScreen(title: getTranslated('no_reviews_found', context), padding: EdgeInsets.zero),
              ],
            );
          }
      ),
    );
  }

  Widget _summary(ProductReviewController review, Map<String, double> shares) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Column(children: [
          Text(review.productReviewModel?.averageRating ?? '', style: robotoBold.copyWith(fontSize: 32, height: 1.2, color: palette.text)),
          RatingBarIndicatorWidget(
            rating: review.productReviewModel?.averageRating != null ? double.parse(review.productReviewModel!.averageRating.toString()) : 0,
            itemBuilder: (context, index) => Icon(Icons.star_rate_rounded, color: palette.accent),
            itemCount: 5,
            itemSize: 17,
            unratedColor: palette.border,
            direction: Axis.horizontal,
          ),
          const SizedBox(height: 6),
          Text('${getTranslated('reviews', context)}: ${review.productReviewModel?.totalSize}', style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
        ]),
        const SizedBox(width: 20),
        Expanded(child: Column(children: [for (final share in shares.entries) _progressBar(title: share.key, percent: share.value)])),
      ]),
    );
  }

  Widget _progressBar({required String title, required double percent}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle words = robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        SizedBox(width: 84, child: Text(getTranslated(title, context)!, maxLines: 1, overflow: TextOverflow.ellipsis, style: words)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(minHeight: 7, value: percent, color: palette.primary, backgroundColor: palette.surfaceAlt),
          ),
        ),
        SizedBox(width: 42, child: Text('${(percent * 100).round()}%', textAlign: TextAlign.end, style: words)),
      ]),
    );
  }
}
