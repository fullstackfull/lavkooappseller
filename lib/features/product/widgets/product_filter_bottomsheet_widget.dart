import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/enums/product_type_enum.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

class ProductFilterBottomSheet extends StatefulWidget {
  const ProductFilterBottomSheet({super.key});
  
  @override
  State<ProductFilterBottomSheet> createState() => _ProductFilterBottomSheetState();
}

class _ProductFilterBottomSheetState extends State<ProductFilterBottomSheet> {
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();

  final List<String> _sortingOptions = [
    'default_recent_created',
    'show_older_first',
    'top_selling_products',
    'most_popular_products'
  ];

  @override
  void initState() {
    final ProductController productController = Provider.of<ProductController>(context, listen: false);
    productController.initFilterData(context);
    minPriceController.text = PriceConverter.amountToType(context, productController.minPrice ?? 0);
    maxPriceController.text = PriceConverter.amountToType(context, productController.maxPrice ?? 0);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    if(!isKeyboardOpen){
      _onCheckPriceRangeValidity(minPriceController, maxPriceController);
    }

    return GestureDetector(
      onTap: ()=> _onCloseKeyboard(minPriceController, maxPriceController),
      child: Consumer<ProductController>(builder: (context, productProvider, _) {

        final FilterModel filter = productProvider.filterModel;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.95),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LavkooSheetHeadWidget(title: getTranslated('filter_data', context)!),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  LavkooFilterPartWidget(title: getTranslated('sorting', context)!, children: [
                    for (int index = 0; index < _sortingOptions.length; index++)
                      ChoiceChip(
                        label: Text(getTranslated(_sortingOptions[index], context) ?? _sortingOptions[index]),
                        selected: productProvider.filterSortIndex == index,
                        onSelected: (_) => productProvider.setFilterSortIndex(index),
                      ),
                  ]),

                  LavkooFilterPartWidget(title: getTranslated('product_type', context)!, children: [
                    _choice(getTranslated('physical', context), filter.productType!.contains('physical'), (bool isChosen) {
                      isChosen ? filter.productType!.add('physical') : filter.productType!.remove('physical');
                      _onCloseKeyboard(minPriceController, maxPriceController);
                      productProvider.setSelectedProductType(type: ProductTypeEnum.physical);
                      productProvider.onClearAuthorIds();
                      productProvider.onClearPublisherIds();
                    }),
                    _choice(getTranslated('digital', context), filter.productType!.contains('digital'), (bool isChosen) {
                      isChosen ? filter.productType!.add('digital') : filter.productType!.remove('digital');
                      _onCloseKeyboard(minPriceController, maxPriceController);
                      productProvider.setSelectedProductType(type: ProductTypeEnum.digital);
                      productProvider.onClearBrandIds();
                    }),
                  ]),

                  LavkooFilterPartWidget(title: getTranslated('product_status', context)!, children: [
                    for (final (String status, String name) in [
                      ('active', getTranslated('active', context)!),
                      ('inactive', getTranslated('inactive', context)!),
                    ])
                      _choice(name, filter.status!.contains(status), (bool isChosen) => setState(() =>
                        isChosen ? filter.status!.add(status) : filter.status!.remove(status))),
                  ]),

                  if (!filter.productType!.contains('digital'))
                    LavkooFilterPartWidget(
                      title: getTranslated('brand', context)!,
                      isOpen: productProvider.brandSeeMore,
                      onMore: productProvider.toggleBrandSeeMore,
                      children: [
                        _choice(getTranslated('all', context), productProvider.selectedBrandIds.isEmpty, (_) => productProvider.onClearBrandIds()),
                        for (final brand in productProvider.brandList ?? const [])
                          if (brand.id != null)
                            _choice(brand.name, productProvider.selectedBrandIds.contains(brand.id), (_) => productProvider.onChangeBrandIds(brand.id!)),
                      ],
                    ),

                  if (!filter.productType!.contains('physical'))
                    Consumer<DigitalProductController>(builder: (context, digital, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (digital.publishingHouseList?.isNotEmpty ?? false)
                          LavkooFilterPartWidget(
                            title: getTranslated('publisher', context)!,
                            isOpen: productProvider.publishingHouseSeeMore,
                            onMore: () {
                              _onCloseKeyboard(minPriceController, maxPriceController);
                              productProvider.onTogglePublishingHouseSeeMore();
                            },
                            children: [
                              for (final house in digital.publishingHouseList!)
                                if (house.id != null)
                                  _choice(house.name, productProvider.selectedPublishingHouseIds.contains(house.id), (_) => productProvider.onChangePublisherIds(house.id!)),
                            ],
                          ),
                        if (digital.authorsList?.isNotEmpty ?? false)
                          LavkooFilterPartWidget(
                            title: getTranslated('author', context)!,
                            isOpen: productProvider.authorSeeMore,
                            onMore: () {
                              _onCloseKeyboard(minPriceController, maxPriceController);
                              productProvider.onToggleAuthorSeeMore();
                            },
                            children: [
                              for (final author in digital.authorsList!)
                                if (author.id != null)
                                  _choice(author.name, productProvider.selectedAuthorIds.contains(author.id), (_) => productProvider.onChangeAuthorIds(author.id!)),
                            ],
                          ),
                      ],
                    )),

                  Consumer<CategoryController>(builder: (context, categories, _) {
                    final List<CategoryModel> all = categories.categoryList ?? [];

                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      LavkooFilterPartWidget(
                        title: getTranslated('category', context)!,
                        isOpen: productProvider.categorySeeMore,
                        onMore: () {
                          _onCloseKeyboard(minPriceController, maxPriceController);
                          productProvider.toggleCategorySeeMore();
                        },
                        children: [
                          for (int index = 0; index < all.length; index++)
                            _choice(all[index].name, all[index].checked ?? false, (_) {
                              _onCloseKeyboard(minPriceController, maxPriceController);
                              categories.toggleCategoryChecked(index);
                            }),
                        ],
                      ),
                      // What is inside a chosen category follows it, one level at a time.
                      for (int index = 0; index < all.length; index++)
                        if ((all[index].checked ?? false) && (all[index].subCategories?.isNotEmpty ?? false)) ...[
                          LavkooFilterPartWidget(title: all[index].name ?? '', children: [
                            for (int sub = 0; sub < all[index].subCategories!.length; sub++)
                              _choice(all[index].subCategories![sub].name, all[index].subCategories![sub].checked ?? false,
                                (_) => categories.toggleSubCategoryChecked(index, sub)),
                          ]),
                          for (int sub = 0; sub < all[index].subCategories!.length; sub++)
                            if ((all[index].subCategories![sub].checked ?? false) && (all[index].subCategories![sub].subSubCategories?.isNotEmpty ?? false))
                              LavkooFilterPartWidget(title: '${all[index].name} › ${all[index].subCategories![sub].name}', children: [
                                for (int last = 0; last < all[index].subCategories![sub].subSubCategories!.length; last++)
                                  _choice(all[index].subCategories![sub].subSubCategories![last].name, all[index].subCategories![sub].subSubCategories![last].checked ?? false,
                                    (_) => categories.toggleSubSubCategoryChecked(index, sub, last)),
                              ]),
                        ],
                    ]);
                  }),
                ]),
              ),
            ),

            _ButtonWidget(minPriceController, maxPriceController)
          ]),
        );
      }),
    );
  }

  Widget _choice(String? name, bool isChosen, ValueChanged<bool> onChanged) =>
      FilterChip(label: Text(name ?? ''), selected: isChosen, onSelected: onChanged);
}

class _ButtonWidget extends StatelessWidget {
  final TextEditingController minPriceController;
  final TextEditingController maxPriceController;

  const _ButtonWidget(this.minPriceController, this.maxPriceController);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: LavkooShape.bar(context),
      child: Consumer<ProductController>(builder: (ctx, productController, _) {
        return Row(children: [
          Expanded(child: CustomButtonWidget(
            isColor: true,
            btnTxt: '${getTranslated('clear_filter', context)}',
            backgroundColor: Theme.of(context).hintColor.withValues(alpha: .1),
            fontColor: Theme.of(context).textTheme.bodyLarge?.color,
            onTap: () async {
              if(true) {
                await productController.getSellerProductList(
                  '${Provider.of<ProfileController>(context, listen: false).userId}',
                  1, LocalizationController.apiLanguageCode(context),
                  productController.sellerProductModel?.search ?? '',
                  filterSearchModel: FilterModel(isUpdate: true, reload: true),
                );
                productController.clearFilterData();
                productController.setPriceRange(0, Provider.of<SplashController>(Get.context!, listen: false).configModel?.productMaxPriceRange ?? 0);
                productController.setFilterSortIndex(0);
                productController.setFilterIsActive(false);
                if(context.mounted) Navigator.pop(context);
              }
            },
          )),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(child: CustomButtonWidget(
            isLoading: productController.sellerProductModel == null,
            btnTxt: '${getTranslated('filter', context)}',
            backgroundColor: _canFilter(productController.sellerProductModel, context) ? Theme.of(context).primaryColor : Theme.of(context).disabledColor.withValues(alpha: 0.6),
            onTap: !_canFilter(productController.sellerProductModel, context) ? null : () async {
              final priceRange = _getPriceRange(min: productController.minPrice, max: productController.maxPrice, context: ctx);

              await productController.getSellerProductList(
                '${Provider.of<ProfileController>(context, listen: false).userId}',
                1,
                LocalizationController.apiLanguageCode(context),
                productController.sellerProductModel?.search ?? '',
                  filterSearchModel: productController.filterModel.copyWith(
                  reload: true,
                  brandIds: productController.selectedBrandIds.toList(),
                  categoryIds: _getSelectedCategoryIds(context),
                  filterSubCategoryIds: _getSelectedSubCategoryIds(context),
                  filterSubSubCategoryIds: _getSelectedSubSubCategoryIds(context),
                  isUpdate: true,
                  productType: productController.filterModel.productType,
                  minPrice: priceRange.minPrice,
                  maxPrice: priceRange.maxPrice,
                  startDate: productController.startDate,
                  endDate: productController.endDate,
                  publishingHouseIds: productController.selectedPublishingHouseIds.toList(),
                  authorIds: productController.selectedAuthorIds.toList(),
                  isApproved: productController.filterModel.isApproved,
                  status: productController.filterModel.status,
                  sorting: _getSortingValue(productController.filterSortIndex),
                )
              );
              if(context.mounted) Navigator.pop(context);
            },
          )),
        ]);
      }),
    );
  }


  String? _getSortingValue(int index) {
    switch(index) {
      case 0: return 'latest';
      case 1: return 'oldest';
      case 2: return 'top-selling';
      case 3: return 'most-favorite';
      default: return null;
    }
  }

  ({double? minPrice, double? maxPrice}) _getPriceRange({required double? min, required double? max, required BuildContext context}) {
    if((min == null || min == 0) && max == Provider.of<SplashController>(context, listen: false).configModel?.productMaxPriceRange) return (minPrice: null, maxPrice: null);
    return (minPrice: min, maxPrice: max);
  }
  List<int> _getSelectedCategoryIds(BuildContext context) {
    return (Provider.of<CategoryController>(context, listen: false).categoryList ?? [])
      .where((category) => category.checked ?? false)
      .map((category) => category.id!)
      .toList();
  }

  List<int> _getSelectedSubCategoryIds(BuildContext context) {
    List<int> selectedIds = [];

    for (var category in (Provider.of<CategoryController>(context, listen: false).categoryList ?? [])) {
      if (category.subCategories != null) {
        for (var sub in category.subCategories!) {
          if (sub.checked == true) {
            selectedIds.add(sub.id!);
          }
        }
      }
    }

    return selectedIds;
  }


  List<int> _getSelectedSubSubCategoryIds(BuildContext context) {
    List<int> selectedIds = [];

    for (var category in (Provider.of<CategoryController>(context, listen: false).categoryList ?? [])) {
      if (category.subCategories != null) {
        for (var sub in category.subCategories!) {
          if (sub.subSubCategories != null) {
            for (var subSub in sub.subSubCategories!) {
              if (subSub.checked == true) {
                selectedIds.add(subSub.id!);
              }
            }
          }
        }
      }
    }
    return selectedIds;
  }



  bool _canFilter(ProductModel? productModel, BuildContext context) {
    if (productModel == null) return false;

    final ProductController productController = Provider.of<ProductController>(context, listen: false);
    final CategoryController categoryController = Provider.of<CategoryController>(context, listen: false);

    if (!productController.isPriceRangeValid) return false;

    // NOTE: this used to start with
    //   sellerProductModel?.productType?.name != filterModel.productType
    // comparing a String? against a List<String>?, which is always true — so
    // the whole chain short-circuited and the Apply button was permanently
    // enabled. It is removed rather than "corrected" because the remaining
    // checks below already express the intended comparisons; re-adding a
    // product-type check needs a decision about what it should compare.
    return
        !_areCategoriesEqual(categoryController.categoryList, productModel.categoryIds) ||

        !areSubCategoriesEqual(categoryController.categoryList, productModel.filterSubCategoryIds) ||

        !areSubSubCategoriesEqual(categoryController.categoryList, productModel.filterSubSubCategoryIds) ||


        !_areBrandsEqual(productController.selectedBrandIds, productModel.brandIds ?? {}, productModel.productType) ||
        !_areAuthorsEqual(productController.selectedAuthorIds, productModel.authorIds ?? {}, productModel.productType) ||
        !_arePublishersEqual(productController.selectedPublishingHouseIds, productModel.publishHouseIds ?? {}, productModel.productType) ||
        !_areSortFilterEqual(productController.sellerProductModel?.filterSortBy ?? '',  _getSortingValue(productController.filterSortIndex) ?? '')

        || productController.filterSortIndex != 0 || productController.filterIsActive != null;
  }

  bool _areCategoriesEqual(List<CategoryModel>? categoryList, List<int>? currentCategoryIds) {
    final Set<int> selectedCategoryIds = (categoryList?.isEmpty ?? true) ? {} : categoryList!
        .where((category) => category.checked == true)
        .map((category) => category.id!)
        .toSet();
    final Set<int> currentCategorySet = currentCategoryIds?.toSet() ?? {};
    return selectedCategoryIds.length == currentCategorySet.length && selectedCategoryIds.containsAll(currentCategorySet);
  }

  bool areSubCategoriesEqual(
      List<CategoryModel>? categoryList,
      List<int>? currentSubIds,
      ) {
    final Set<dynamic> selectedSet = (categoryList ?? [])
      .expand((cat) => cat.subCategories ?? [])
      .where((sub) => sub.checked == true)
      .map((sub) => sub.id!)
      .toSet();

    final Set<int> currentSet = currentSubIds?.toSet() ?? {};

    return selectedSet.length == currentSet.length &&
        selectedSet.containsAll(currentSet);
  }



  bool areSubSubCategoriesEqual(
      List<CategoryModel>? categoryList,
      List<int>? currentSubSubIds,
      ) {
    final Set<dynamic> selectedSet = (categoryList ?? [])
      .expand((cat) => cat.subCategories ?? [])
      .expand((sub) => sub.subSubCategories ?? [])
      .where((subSub) => subSub.checked == true)
      .map((subSub) => subSub.id!)
      .toSet();

    final Set<int> currentSet = currentSubSubIds?.toSet() ?? {};

    return selectedSet.length == currentSet.length &&
        selectedSet.containsAll(currentSet);
  }




  bool _areAuthorsEqual(Set<int> authorIds, Set<int> currentAuthorIds, ProductTypeEnum? type) {
    if(type == ProductTypeEnum.physical) return true;
    return authorIds.length == currentAuthorIds.length && authorIds.containsAll(currentAuthorIds);
  }

  bool _arePublishersEqual(Set<int> publisherIds, Set<int> currentPublisherIds, ProductTypeEnum? type) {
    if(type == ProductTypeEnum.physical) return true;
    return publisherIds.length == currentPublisherIds.length && publisherIds.containsAll(currentPublisherIds);
  }

  bool _areBrandsEqual(Set<int> brandIds, Set<int> currentBrandIds, ProductTypeEnum? type) {
    if(type == ProductTypeEnum.digital) return true;
    return brandIds.length == currentBrandIds.length && brandIds.containsAll(currentBrandIds);
  }
}

void _onCloseKeyboard(TextEditingController minController, TextEditingController maxController){
  _onCheckPriceRangeValidity(minController, maxController);
  FocusManager.instance.primaryFocus?.unfocus();
}

bool _areSortFilterEqual(String productSort, String filterSort) {
  return  productSort == filterSort;
}

void _onCheckPriceRangeValidity(TextEditingController minController, TextEditingController maxController){
  final ProductController productController = Provider.of<ProductController>(Get.context!, listen: false);
  if(!productController.isPriceRangeValid){
    final ConfigModel? configModel = Provider.of<SplashController>(Get.context!, listen: false).configModel;
    final double systemMaxPrice = PriceConverter.convertAmount(configModel?.productMaxPriceRange ?? 1, Get.context!);
    final double tempMin = productController.invalidMinPrice ?? 0;
    final double tempMax = productController.invalidMaxPrice ?? 0;

    if(tempMin > systemMaxPrice || tempMax > systemMaxPrice){
      productController.setPriceRange(systemMaxPrice, systemMaxPrice);
      minController.text = PriceConverter.amountToType(Get.context!, systemMaxPrice);
      maxController.text = PriceConverter.amountToType(Get.context!, systemMaxPrice);
    }
    else if(tempMin > tempMax){
      productController.setPriceRange(tempMin, tempMin);
      minController.text = PriceConverter.amountToType(Get.context!, tempMin);
      maxController.text = PriceConverter.amountToType(Get.context!, tempMin);
    }
  }
}