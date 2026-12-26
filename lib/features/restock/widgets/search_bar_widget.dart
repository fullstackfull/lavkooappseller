import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/product_filter_dialog_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';

class SearchBarWidget extends StatelessWidget {
  final bool showFilter;
  final TextEditingController controller;
  const SearchBarWidget({super.key, this.showFilter = true, required this.controller});

  void _search(BuildContext context) {
    final RestockController restockController = Provider.of<RestockController>(context, listen: false);
    if (controller.text.isEmpty) {
      showCustomSnackBarWidget(getTranslated('type_something_to_search_for_products', context), context, sanckBarType: SnackBarType.warning);
    } else {
      restockController.setSearching(true);
      restockController.getRestockProductList(1);
    }
  }

  void _leaveSearch(BuildContext context) {
    final RestockController restockController = Provider.of<RestockController>(context, listen: false);
    controller.text = '';
    restockController.setSearching(false);
    restockController.setSearchText('');
    restockController.getRestockProductList(1);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Consumer<RestockController>(
        builder: (context, restockController, child) => CustomSearchFieldWidget(
          controller: controller,
          hint: getTranslated('search_by_product_info', context)!,
          prefix: '',
          iconPressed: () => _search(context),
          onSubmit: (_) => _search(context),
          onChanged: (String text) => restockController.setSearchText(text),
          onClear: restockController.isSearching ? () => _leaveSearch(context) : null,
          isFilter: showFilter,
          filterAction: () => showLavkooSheet(context, (_) => const ProductFilterDialog(fromShop: false)),
        ),
      ),
    );
  }
}
