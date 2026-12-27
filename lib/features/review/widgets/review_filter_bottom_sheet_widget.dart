import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/widgets/review_product_filter_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';

class ReviewFilterBottomSheetWidget extends StatefulWidget {
  const ReviewFilterBottomSheetWidget({super.key});

  @override
  State<ReviewFilterBottomSheetWidget> createState() => _ReviewFilterBottomSheetWidgetState();
}

class _ReviewFilterBottomSheetWidgetState extends State<ReviewFilterBottomSheetWidget> {

  @override
  void initState() {
    Provider.of<ProductReviewController>(Get.context!,listen: false).setAllFieldSelected(true, isUpdate: false);
    super.initState();
  }

  void _filter(ProductReviewController reviewProvider) {
    if(reviewProvider.startDate == null && reviewProvider.endDate == null && reviewProvider.reviewStatusIndex == 0 && (Provider.of<CouponController>(context, listen: false).customerId ?? 0) == 0 && Provider.of<ProductReviewController>(context, listen: false).selectedProductId == 0) {
      showCustomToast(message: getTranslated('select_all_fields', context)!, context:  context, isSuccess: false);
    } else if ((reviewProvider.startDate != null &&  reviewProvider.endDate == null) || (reviewProvider.startDate == null &&  reviewProvider.endDate != null)) {
      showCustomToast(message: getTranslated('select_start_and_end_time', context)!, context:  context, isSuccess: false);
    } else if(reviewProvider.startDate != null && reviewProvider.endDate != null && !isEndDateValid(reviewProvider.startDate!, reviewProvider.endDate!)) {
      showCustomToast(message: getTranslated('end_date_should_not_before_start_date', context)!, context:  context, isSuccess: false);
    } else{
      reviewProvider.setAllFieldSelected(true);
      int?  productId = Provider.of<ProductReviewController>(context, listen: false).selectedProductId;
      final int customerId = Provider.of<CouponController>(context, listen: false).customerId ?? 0;

      reviewProvider.filterReviewList(context, productId, customerId == 0 ? null : '$customerId');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<ProductReviewController, ProductController, CouponController>(
      builder: (context, reviewProvider, productProvider, couponProvider, _) => LavkooSheetWidget(
        title: getTranslated('filter_data', context)!,
        actions: [
          OutlinedButton(
            onPressed: () {
              reviewProvider.resetReviewData();
              reviewProvider.getReviewList(context);
              Navigator.pop(context);
            },
            child: Text(getTranslated('clear_filter', context)!),
          ),
          LavkooBusyButtonWidget(
            text: getTranslated('filter', context)!,
            isBusy: reviewProvider.isLoading,
            onPressed: () => _filter(reviewProvider),
          ),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LavkooFilterPartWidget(title: getTranslated('review_status', context)!, children: [
            for (final (int index, String status) in reviewProvider.reviewStatusList.indexed)
              ChoiceChip(
                label: Text(getTranslated(index == 0 ? 'all' : status, context)!),
                selected: reviewProvider.reviewStatusName == status,
                onSelected: (_) => reviewProvider.setReviewStatusIndex(index),
              ),
          ]),
          const SizedBox(height: 18),
          if (productProvider.sellerProductModel?.products?.isNotEmpty ?? false) ...[
            LavkooTapFieldWidget(
              label: getTranslated('product', context)!,
              value: reviewProvider.selectedProductId == 0 ? null : reviewProvider.selectedProductName,
              placeholder: getTranslated('select_product', context),
              onTap: () => showLavkooSheet<void>(context, (_) => const ReviewProductFilterWidget()),
            ),
            const SizedBox(height: 14),
          ],
          LavkooTapFieldWidget(
            label: getTranslated('customer', context)!,
            value: couponProvider.searchCustomerController.text == CouponController.everyCustomer
                ? getTranslated('all_customer', context)
                : couponProvider.searchCustomerController.text.trim(),
            placeholder: getTranslated('select_customer', context),
            icon: Icons.search_rounded,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerSearchScreen(isCoupon: true))),
          ),
          const SizedBox(height: 14),
          Row(children: [
            for (final (String type, String name, DateTime? date) in [
              ('start', 'from', reviewProvider.startDate),
              ('end', 'to', reviewProvider.endDate),
            ]) ...[
              if (type == 'end') const SizedBox(width: 10),
              Expanded(
                child: LavkooTapFieldWidget(
                  label: getTranslated(name, context)!,
                  value: date == null ? null : DayNames.day(context, date),
                  placeholder: getTranslated('select_date', context),
                  icon: Icons.calendar_today_outlined,
                  onTap: () => reviewProvider.selectDate(type, context),
                ),
              ),
            ],
          ]),
        ]),
      ),
    );
  }

  bool isEndDateValid(DateTime startDate, DateTime endDate) {
    return endDate.isAfter(startDate) || endDate.isAtSameMomentAs(startDate);
  }
}
