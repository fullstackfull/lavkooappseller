import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/filter_icon_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/product_filter_dialog_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// Looks a product up among the requests, with the filter at its end.
class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({super.key, required this.controller});

  final TextEditingController controller;

  void _search(BuildContext context) {
    if (controller.text.isEmpty) {
      showCustomSnackBarWidget(
          getTranslated('type_something_to_search_for_products', context),
          context,
          sanckBarType: SnackBarType.warning);
      return;
    }
    context.read<RestockController>()
      ..setSearching(true)
      ..getRestockProductList(1);
  }

  void _leaveSearch(BuildContext context) {
    controller.clear();
    context.read<RestockController>()
      ..setSearching(false)
      ..getRestockProductList(1);
  }

  @override
  Widget build(BuildContext context) {
    final RestockController restock = context.watch<RestockController>();

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 12),
      child: Row(children: <Widget>[
        Expanded(
          child: CustomSearchFieldWidget(
            controller: controller,
            hint: getTranslated('search_by_product_info', context),
            prefix: Images.iconsSearch,
            iconPressed: () => _search(context),
            onSubmit: (_) => _search(context),
            onChanged: restock.setSearchText,
            onClear: restock.isSearching ? () => _leaveSearch(context) : null,
          ),
        ),
        const SizedBox(width: 6),
        FilterIconWidget(
          filterCount: restock.filterCount,
          onTap: () =>
              showLavkooSheet<void>(context, (_) => const ProductFilterDialog()),
        ),
      ]),
    );
  }
}
