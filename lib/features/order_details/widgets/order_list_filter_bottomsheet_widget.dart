import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_date_picker_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/validation_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';



enum FilterDateType {
  allTime('all_time'),
  today('today'),
  thisWeek('this_week'),
  thisMonth('this_month'),
  customDate('custom_date');

  final String key;
  const FilterDateType(this.key);

  static FilterDateType fromKey(String key) {
    return FilterDateType.values.firstWhere(
          (e) => e.key == key,
      orElse: () => FilterDateType.allTime,
    );
  }
}



class OrderListFilterBottomSheet extends StatefulWidget {
  const OrderListFilterBottomSheet({super.key});

  @override
  State<OrderListFilterBottomSheet> createState() => _OrderListFilterBottomSheetState();
}

class _OrderListFilterBottomSheetState extends State<OrderListFilterBottomSheet> {
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();


  final List<String> filterDateType = [
    'all_time',
    'today',
    'this_week',
    'this_month',
    'custom_date'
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
      child: Consumer<OrderController>(builder: (context, orderController, _) {
        final OrderListFilterModel filter = orderController.filterModel;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.95),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            LavkooSheetHeadWidget(title: getTranslated('filter_data', context)!),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  LavkooFilterPartWidget(title: getTranslated('date_type', context)!, children: [
                    for (final String type in filterDateType)
                      ChoiceChip(
                        label: Text(getTranslated(type, context)!),
                        selected: (filter.filterDateType ?? filterDateType[0]) == type,
                        onSelected: (_) => setState(() => filter.filterDateType = type),
                      ),
                  ]),
                  if (filter.filterDateType == 'custom_date')
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(children: [

                                  Expanded(child: CustomDatePickerWidget(
                                    prefixIcon: false,
                                    fromClearance: true,
                                    fromVacation: true,
                                    iconHintColor: true,
                                    title:  getTranslated('from', context),
                                    image: Images.reviewCalenderIcon,
                                    text: orderController.startDateFilter != null ?
                                    orderController.dateFormat.format(orderController.startDateFilter!).toString() : getTranslated('select_date', context),
                                    selectDate: () => orderController.selectFilterDate('start', context),
                                    isTitleTransparent: true,
                                  )),
                                  const SizedBox(width: Dimensions.paddingSizeSmall),

                                  Expanded(child: CustomDatePickerWidget(
                                    prefixIcon: false,
                                    fromClearance: true,
                                    fromVacation: true,
                                    iconHintColor: true,
                                    title: getTranslated('to', context),
                                    image: Images.reviewCalenderIcon,
                                    text: orderController.endDateFilter != null ?
                                    orderController.dateFormat.format(orderController.endDateFilter!).toString() : getTranslated('select_date', context),
                                    selectDate: () => orderController.selectFilterDate('end', context),
                                    isTitleTransparent: true,
                                  )),

                      ]),
                    ),

                  LavkooFilterPartWidget(title: getTranslated('show_order_for', context)!, children: [
                    _toggle('only_pos_orders', filter.onlyPosOrder, (value) => filter.onlyPosOrder = value),
                    _toggle('only_website_orders', filter.onlyWebsiteOrders, (value) => filter.onlyWebsiteOrders = value),
                  ]),

                  LavkooFilterPartWidget(title: getTranslated('edit_order_amount_settlement', context)!, children: [
                    _toggle('has_return_amount', filter.hasReturnAmount, (value) => filter.hasReturnAmount = value),
                    _toggle('has_due_amount', filter.hasDueAmount, (value) => filter.hasDueAmount = value),
                  ]),

                  if (orderController.orderType == 'all')
                    LavkooFilterPartWidget(title: getTranslated('order_status', context)!, children: [
                      for (final (String status, String name) in const [
                        ('pending', 'pending'),
                        ('confirmed', 'confirmed'),
                        ('processing', 'packaging'),
                        ('out_for_delivery', 'out_for_delivery'),
                        ('delivered', 'delivered'),
                        ('canceled', 'canceled'),
                        ('returned', 'returned'),
                        ('failed', 'failed'),
                      ])
                        FilterChip(
                          label: Text(getTranslated(name, context)!),
                          selected: filter.orderStatus.contains(status),
                          onSelected: (bool isChosen) => setState(() => isChosen
                              ? filter.orderStatus.add(status)
                              : filter.orderStatus.remove(status)),
                        ),
                    ]),

                  LavkooFilterPartWidget(title: getTranslated('payment_status', context)!, children: [
                    _toggle('paid', filter.paymentStatusPaid, (value) => filter.paymentStatusPaid = value),
                    _toggle('unpaid', filter.paymentStatusUnpaid, (value) => filter.paymentStatusUnpaid = value),
                  ]),

                  LavkooFilterPartWidget(title: getTranslated('customer', context)!, children: const []),
                  Consumer<CartController>(builder: (context, cartController, _) {
                    final String customer = cartController.searchCustomerController.text.trim();

                    return LavkooCardWidget(
                      corner: LavkooShape.input,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerSearchScreen(fromOrderFilter: true))),
                      child: Row(children: [
                        Icon(Icons.person_search_outlined, size: 20, color: LavkooPalette.of(context).primary),
                        const SizedBox(width: 10),
                        Expanded(child: Text(customer.isNotEmpty ? customer : '${getTranslated('select_customer', context)}',
                          style: robotoRegular.copyWith(color: customer.isNotEmpty ? LavkooPalette.of(context).text : LavkooPalette.of(context).mutedText))),
                        Icon(Icons.expand_more_rounded, color: LavkooPalette.of(context).mutedText),
                      ]),
                    );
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

  /// A yes-or-no part of the filter: the server reads 1 and 0.
  Widget _toggle(String name, int? value, ValueChanged<int> onChanged) => FilterChip(
        label: Text(getTranslated(name, context)!),
        selected: value == 1,
        onSelected: (bool isChosen) => setState(() => onChanged(isChosen ? 1 : 0)),
      );
}

class _ButtonWidget extends StatelessWidget {
  final TextEditingController minPriceController;
  final TextEditingController maxPriceController;

  const _ButtonWidget(this.minPriceController, this.maxPriceController);

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderController>(
      builder: (context, orderController, _) {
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
                  orderController.resetFilters(notify: true);
                  await orderController.getOrderList(context, 1, orderController.orderType, orderController.filterModel);
                },
              )),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Expanded(child: CustomButtonWidget(
                isLoading: false,
                btnTxt: '${getTranslated('filter', context)}',
                backgroundColor: (ValidationHelper.canOrderFilter(orderController.filterModel) || Provider.of<CustomerController>(context, listen: false).customerId != 0) ? Theme.of(context).primaryColor : Theme.of(context).hintColor.withValues(alpha: .5),
                onTap: !ValidationHelper.canOrderFilter(orderController.filterModel) ? null : () async {
                  int selectedCustomerId = Provider.of<CustomerController>(context, listen: false).customerId ?? -1;
                  orderController.filterModel.selectedCustomerId = selectedCustomerId == -1 ? 'all' : selectedCustomerId.toString();
                  if (orderController.filterModel.filterDateType == 'custom_date' && (orderController.startDateFilter == null || orderController.endDateFilter == null)) {
                    showCustomSnackBarWidget(getTranslated("please_select_start_and_end_date", context), context, isError: true);
                  } else if (orderController.filterModel.filterDateType == 'custom_date' &&  orderController.endDateFilter!.isBefore(orderController.startDateFilter!)) {
                    showCustomSnackBarWidget(getTranslated("end_date_should_not_before_start_date", context), context, isError: true);
                  } else {
                    await orderController.getOrderList(context, 1, orderController.orderType, orderController.filterModel);
                  }
                  if(context.mounted) Navigator.pop(context);
                },
              )),

            ]);
          }),
        );
      }
    );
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
}

void _onCloseKeyboard(TextEditingController minController, TextEditingController maxController){
  _onCheckPriceRangeValidity(minController, maxController);
  FocusManager.instance.primaryFocus?.unfocus();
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