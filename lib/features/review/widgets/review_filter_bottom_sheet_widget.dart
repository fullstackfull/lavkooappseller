import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_leaves_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_product_filter_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Which reviews are looked for: shown or hidden ones, of one product, one buyer or some days.
class ReviewFilterBottomSheetWidget extends StatefulWidget {
  const ReviewFilterBottomSheetWidget({super.key});

  @override
  State<ReviewFilterBottomSheetWidget> createState() =>
      _ReviewFilterBottomSheetWidgetState();
}

class _ReviewFilterBottomSheetWidgetState
    extends State<ReviewFilterBottomSheetWidget> {
  /// The key of what is wrong with the choice, said above the button.
  String? _fault;

  @override
  void initState() {
    super.initState();
    context
        .read<ProductReviewController>()
        .setAllFieldSelected(true, isUpdate: false);
  }

  String? _faultOf(ProductReviewController reviews, int customer) {
    final DateTime? from = reviews.startDate;
    final DateTime? to = reviews.endDate;
    if (from == null &&
        to == null &&
        reviews.reviewStatusIndex == 0 &&
        customer == 0 &&
        reviews.selectedProductId == 0) {
      return 'select_all_fields';
    }
    if ((from == null) != (to == null)) return 'select_start_and_end_time';
    if (from != null && to!.isBefore(from)) {
      return 'end_date_should_not_before_start_date';
    }

    return null;
  }

  void _filter(ProductReviewController reviews) {
    final int customer = context.read<CouponController>().customerId ?? 0;
    setState(() => _fault = _faultOf(reviews, customer));
    if (_fault != null) return;
    reviews.setAllFieldSelected(true);
    reviews.filterReviewList(
        context, reviews.selectedProductId, customer == 0 ? null : '$customer');
  }

  void _clear(ProductReviewController reviews) {
    reviews
      ..resetReviewData()
      ..getReviewList(context);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Consumer3<ProductReviewController,
          ProductController, CouponController>(
        builder: (BuildContext context, ProductReviewController reviews,
                ProductController products, CouponController coupons, _) =>
            LavkooSheetWidget(
          title: getTranslated('filter_data', context)!,
          actions: <Widget>[
            OutlinedButton(
              onPressed: () => _clear(reviews),
              child: Text(getTranslated('clear_filter', context)!),
            ),
            LavkooBusyButtonWidget(
              text: getTranslated('filter', context)!,
              isBusy: reviews.isLoading,
              onPressed: () => _filter(reviews),
            ),
          ],
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: <Widget>[
                LavkooSegmentsWidget<int>(
                  segments: <int, String>{
                    for (final (int index, String status)
                        in reviews.reviewStatusList.indexed)
                      index: getTranslated(
                          index == 0 ? 'all' : status, context)!,
                  },
                  chosen: reviews.reviewStatusIndex,
                  onChosen: reviews.setReviewStatusIndex,
                ),
                if (products.sellerProductModel?.products?.isNotEmpty ?? false)
                  LavkooTapFieldWidget(
                    label: getTranslated('product', context)!,
                    value: reviews.selectedProductId == 0
                        ? null
                        : reviews.selectedProductName,
                    placeholder: getTranslated('select_product', context),
                    onTap: () => showLavkooSheet<void>(
                        context, (_) => const ReviewProductFilterWidget()),
                  ),
                LavkooTapFieldWidget(
                  label: getTranslated('customer', context)!,
                  value: coupons.searchCustomerController.text ==
                          CouponController.everyCustomer
                      ? getTranslated('all_customer', context)
                      : coupons.searchCustomerController.text.trim(),
                  placeholder: getTranslated('select_customer', context),
                  icon: Icons.search_rounded,
                  onTap: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) =>
                              const CustomerSearchScreen(isCoupon: true))),
                ),
                LavkooLeavesWidget(
                  from: reviews.startDate,
                  to: reviews.endDate,
                  onFrom: () => reviews.selectDate('start', context),
                  onTo: () => reviews.selectDate('end', context),
                ),
                if (_fault != null)
                  Text(getTranslated(_fault!, context)!,
                      style: LavkooType.note.copyWith(
                          height: 1.5,
                          color: LavkooPalette.of(context).error)),
              ]),
        ),
      );
}
