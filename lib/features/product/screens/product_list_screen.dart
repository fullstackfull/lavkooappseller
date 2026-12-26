import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/filter_icon_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/status_filter_widget.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_widget.dart';

class ProductListMenuScreen extends StatefulWidget {
  final bool fromNotification;

  /// True when hosted as a dashboard tab: no PopScope (the shell owns back
  /// handling) and no back arrow in the app bar.
  final bool isTab;
  const ProductListMenuScreen({super.key,  this.fromNotification = false, this.isTab = false});
  @override
  State<ProductListMenuScreen> createState() => _ProductListMenuScreenState();
}

class _ProductListMenuScreenState extends State<ProductListMenuScreen> {
  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);
  TextEditingController searchController = TextEditingController();




  void _getBrandList() {
    String languageCode = LocalizationController.apiLanguageCode(context);
    Provider.of<ProductController>(Get.context!,listen: false).getBrandList(Get.context!, languageCode);
  }


  @override
  void initState() {
    Provider.of<ProductController>(context, listen: false).clearFilterData();
    _getBrandList();
    // A notification can open this screen before anything has asked who the seller is; as a tab, the home page asks.
    final ProfileController profile = Provider.of<ProfileController>(context, listen: false);
    if (widget.fromNotification && profile.userId == null) {
      profile.getSellerInfo();
    }
    super.initState();
  }

  @override
  void dispose() {
    _debounce.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final int? sellerId = context.select((ProfileController profile) => profile.userId);

    return PopScope(
      canPop: widget.isTab,
      onPopInvokedWithResult: (didPop, _) async {
        // As a tab this widget stays mounted inside the dashboard's
        // IndexedStack; back handling belongs to the shell alone there.
        if(widget.isTab || didPop) return;
        if(widget.fromNotification) {
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(
            builder: (BuildContext context) => const DashboardScreen(),
          ), (route) => false);
        } else {
          Navigator.of(context).pop();
        }
      },

      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated('product_list', context),
          isBackButtonExist: !widget.isTab,
          onBackPressed: () {
            if(widget.fromNotification) {
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (BuildContext context) => const DashboardScreen()), (route) => false);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        // The list, the search and the filters all ask for the products of one seller, so none of them is shown until the seller is known.
        body: sellerId == null ? RefreshIndicator(
          onRefresh: Provider.of<ProfileController>(context, listen: false).getSellerInfo,
          child: const OrderShimmer(),
        ) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Consumer<ProductController>(
              builder: (context, productController, _) => Row(children: [
                Expanded(
                  child: CustomSearchFieldWidget(
                    controller: searchController,
                    hint: getTranslated('search_by_product_name', context),
                    prefix: Images.iconsSearch,
                    iconPressed: () => (){},
                    onSubmit: (text) => (){},
                    onChanged: (value)=> _debounce.run(() async {
                              productController.getSellerProductList(
                                sellerId.toString(), 1, LocalizationController.apiLanguageCode(context), value,
                                filterSearchModel: productController.filterModel.copyWith(reload: true),
                              );
                            }),
                  ),
                ),
                const SizedBox(width: 10),
                FilterIconWidget(
                  filterCount: _getFilterCount(productController.sellerProductModel),
                  onTap: productController.sellerProductModel == null ? null : () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (builder) => const ProductFilterBottomSheet(),
                  ),
                ),
              ]),
            ),
          ),
          StatusFilterWidget(onFilterChanged: (index) {}),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
            child: Consumer<ProductController>(builder: (context, productController, _) => Row(children: [
              Expanded(child: Text(
                productController.sellerProductModel?.totalSize == null
                    ? '' : '${getTranslated('products', context)}: ${productController.sellerProductModel!.totalSize}',
                style: robotoRegular.copyWith(fontSize: 13.5, color: LavkooPalette.of(context).mutedText),
              )),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StockOutProductScreen())),
                icon: const Icon(Icons.inventory_2_outlined, size: 18),
                label: Text(getTranslated('limited_stocks', context)!),
              ),
            ])),
          ),

          Expanded(child: ProductViewWidget(
           sellerId: sellerId,
           fromNotification: widget.fromNotification,
           isTab: widget.isTab,
           keyboardHeight: MediaQuery.of(context).viewInsets.bottom,
          ))

          ],
        ),
      ),
    );
  }

  int _getFilterCount(ProductModel? sellerProductModel) {
    if (sellerProductModel == null) return 0;
    final int nonNullFilterCount = [
      sellerProductModel.productType,
      sellerProductModel.maxPrice,
      sellerProductModel.endDate,
      sellerProductModel.status,
      sellerProductModel.isApproved,
      sellerProductModel.sorting,
      sellerProductModel.offerType,
    ].whereType<Object>().length;


    final int categoryCount = sellerProductModel.categoryIds?.length ?? 0;
    final int subCategoryCount = sellerProductModel.filterSubCategoryIds?.length ?? 0;
    final int subSubCategoryCount = sellerProductModel.filterSubSubCategoryIds?.length ?? 0;
    final int brandCount = sellerProductModel.brandIds?.length ?? 0;
    final int publisherCount = sellerProductModel.publishHouseIds?.length ?? 0;
    final int authorCount = sellerProductModel.authorIds?.length ?? 0;

    return nonNullFilterCount +
        categoryCount +
        subCategoryCount +
        subSubCategoryCount +
        brandCount +
        publisherCount +
        authorCount;
  }

}
