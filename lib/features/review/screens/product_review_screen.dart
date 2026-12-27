import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/review_model.dart';
import 'package:syriacosmeticsmanger/features/review/screens/review_reply_widget.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_filter_bottom_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';


class ProductReviewScreen extends StatefulWidget {
  const ProductReviewScreen({super.key});

  @override
  State<ProductReviewScreen> createState() => _ProductReviewScreenState();
}

class _ProductReviewScreenState extends State<ProductReviewScreen> {

  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);

  @override
  void initState() {
    Provider.of<ProductReviewController>(context, listen: false).resetReviewData(isUpdate: false);
    Provider.of<CustomerController>(context, listen: false).getCustomerList('');
    Provider.of<CouponController>(context, listen: false).getCouponCustomerList(context,'');
    Provider.of<ProductController>(context, listen: false).getSellerProductList(Provider.of<ProfileController>(context, listen: false).
    userInfoModel!.id.toString(), 1, LocalizationController.apiLanguageCode(context),'', filterSearchModel: FilterModel(reload: false)
    );
    super.initState();
  }


  @override
  void dispose() {
    _debounce.dispose();
    super.dispose();
  }

  TextEditingController searchController = TextEditingController();
  ScrollController scrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    Provider.of<ProductReviewController>(context, listen: false).getReviewList(context);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBarWidget(title: getTranslated('reviews', context),),
      body: Consumer<ProductReviewController>(
        builder: (context, reviewProvider, child) {
          final List<ReviewModel> reviewList = reviewProvider.reviewList;

          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: CustomSearchFieldWidget(
                controller: searchController,
                hint: getTranslated('search_by_product_name', context),
                prefix: Images.iconsSearch,
                iconPressed: () => () {},
                onSubmit: (text) => () {},
                onChanged: (value) {
                  _debounce.run(() async {
                    await reviewProvider.searchReviewList(context, value);
                  });
                },
                isFilter: true,
                filterAction: () => showLavkooSheet<void>(context, (_) => const ReviewFilterBottomSheetWidget()),
              ),
            ),
            Expanded(
              child: (!reviewProvider.isLoading || !reviewProvider.isSearching)
                  ? reviewList.isNotEmpty
                      ? ListView.builder(
                          itemCount: reviewList.length,
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemBuilder: (BuildContext context, int index) => ReviewWidget(
                            reviewModel: reviewList[index],
                            index: index,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewReplyScreen(
                              reviewModel: reviewList[index], index: index, productId: reviewList[index].productId, formProduct: false,
                            ))),
                          ).animateListEntrance(index),
                        )
                      : reviewProvider.isLoading ? const LavkooBonesWidget(height: 150, count: 5) : const NoDataScreen(title: 'no_reviews_found', scene: LavkooScene.star)
                  : const LavkooBonesWidget(height: 150, count: 5),
            ),
          ]);
        }
      ),
    );
  }
}
