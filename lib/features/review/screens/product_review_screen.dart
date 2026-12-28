import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/features/review/screens/review_reply_widget.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_filter_bottom_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_widget.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/stars_wall_widget.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// What the buyers say about the products of the shop: the stars on a wall, and beneath them every voice
/// with the answer it was given.
class ProductReviewScreen extends StatefulWidget {
  const ProductReviewScreen({super.key});

  @override
  State<ProductReviewScreen> createState() => _ProductReviewScreenState();
}

class _ProductReviewScreenState extends State<ProductReviewScreen> {
  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);
  final TextEditingController searchController = TextEditingController();
  int? _stars;

  @override
  void initState() {
    super.initState();
    context.read<ProductReviewController>()
      ..resetReviewData(isUpdate: false)
      ..getReviewList(context);
    context.read<CustomerController>().getCustomerList('');
    context.read<CouponController>().getCouponCustomerList(context, '');
    context.read<ProductController>().getSellerProductList(
        context.read<ProfileController>().userInfoModel!.id.toString(),
        1,
        LocalizationController.apiLanguageCode(context),
        '',
        filterSearchModel: FilterModel(reload: false));
  }

  @override
  void dispose() {
    _debounce.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _open(ReviewModel review, int index) =>
      Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
              builder: (_) => ReviewReplyScreen(
                  reviewModel: review,
                  index: index,
                  productId: review.productId,
                  formProduct: false)));

  @override
  Widget build(BuildContext context) => Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CustomAppBarWidget(title: getTranslated('reviews', context)),
        body: Consumer<ProductReviewController>(
          builder: (BuildContext context, ProductReviewController controller, _) =>
              RefreshIndicator(
            onRefresh: () => controller.getReviewList(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 4, bottom: 28),
              children: _page(context, controller),
            ),
          ),
        ),
      );

  List<Widget> _page(BuildContext context, ProductReviewController controller) {
    final List<ReviewModel> reviews = controller.reviewList;
    final bool isWaiting = controller.isLoading && reviews.isEmpty;

    return <Widget>[
      if (isWaiting)
        const LavkooBonesWidget(
            of: LavkooBones.stage, height: 196, count: 1)
      else if (reviews.isNotEmpty)
        StarsWallWidget(
            reviews: reviews,
            chosen: _stars,
            onChosen: (int? stars) => setState(() => _stars = stars)),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: CustomSearchFieldWidget(
          controller: searchController,
          hint: getTranslated('search_by_product_name', context),
          prefix: Images.iconsSearch,
          iconPressed: () {},
          onChanged: (String words) => _debounce
              .run(() => controller.searchReviewList(context, words)),
          isFilter: true,
          filterAction: () => showLavkooSheet<void>(
              context, (_) => const ReviewFilterBottomSheetWidget()),
        ),
      ),
      if (isWaiting)
        const LavkooBonesWidget(
            height: 130, count: 3, padding: EdgeInsets.symmetric(horizontal: 16))
      else if (reviews.isEmpty)
        LavkooUnreadWidget(
          why: controller.whyNotRead(),
          again: () => controller.getReviewList(context),
          waiting: LavkooEmptyWidget(
              scene: LavkooScene.star,
              title: getTranslated('no_reviews_found', context)!),
        )
      else
        for (final (int index, ReviewModel review) in reviews.indexed)
          if (_stars == null || (review.rating ?? 0).round() == _stars)
            Padding(
              key: ValueKey<int?>(review.id),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
              child: ReviewWidget(
                  reviewModel: review, onTap: () => _open(review, index)),
            ),
    ];
  }
}
