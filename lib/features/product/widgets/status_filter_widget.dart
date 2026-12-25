import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';


class StatusFilterWidget extends StatefulWidget {
  final Function(int index) onFilterChanged;
  const StatusFilterWidget({super.key, required this.onFilterChanged});

  @override
  State<StatusFilterWidget> createState() => _StatusFilterWidgetState();
}

class _StatusFilterWidgetState extends State<StatusFilterWidget> {
  int _selectedIndex = 0;

  final List<String> _filterList = ['all', 'approved', 'denied', 'new_product'];

  ProductController productController = Provider.of<ProductController>(Get.context!, listen: false);


  void _callApi (String status) {
    productController.getSellerProductList(
      Provider.of<ProfileController>(context, listen: false).userId.toString(), 1,
      Provider.of<LocalizationController>(context, listen: false).locale.languageCode == 'US'?'en':
      LocalizationController.apiLanguageCode(context),'',
      filterSearchModel:  productController.filterModel.copyWith(
        reload: true,
        isApproved: status,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return LavkooChoicesWidget<int>(
      choices: <int, String>{
        for (int index = 0; index < _filterList.length; index++)
          index: getTranslated(_filterList[index], context) ?? _filterList[index],
      },
      chosen: _selectedIndex,
      onChosen: (int index) {
        setState(() => _selectedIndex = index);
        _callApi(_filterList[index]);
      },
      padding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
