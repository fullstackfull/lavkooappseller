import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/chearance_slale_add_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_add_list_item.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_search_suggestion_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Products are found by name, each gets its discount, and all of them go into the sale at once.
class ClearanceSearchProductScreen extends StatefulWidget {
  const ClearanceSearchProductScreen({super.key});

  @override
  State<ClearanceSearchProductScreen> createState() =>
      _ClearanceSearchProductScreenState();
}

class _ClearanceSearchProductScreenState
    extends State<ClearanceSearchProductScreen> {
  bool _isAsked = false;

  void _addAll(ClearanceSaleController sale) {
    final bool isOneWrong = sale.clearanceSaleAddModel
        .any((ClearanceSaleAddModel product) => product.isWrongAmount == true);
    if (sale.clearanceConfigModel?.discountType == 'product_wise' &&
        isOneWrong) {
      setState(() => _isAsked = true);
      showCustomSnackBarWidget(
          getTranslated('some_product_contains_wrong_amount', context), context,
          isError: false, sanckBarType: SnackBarType.warning);
    } else {
      sale.clearanceSaleProductAdd();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('clearance_sale', context)),
      body: Consumer<ClearanceSaleController>(
        builder: (BuildContext context, ClearanceSaleController sale, _) {
          final List<Product> chosen = sale.selectedProductModel!;

          return Column(children: <Widget>[
            const SearchSuggestion(),
            Expanded(
              child: chosen.isEmpty
                  ? LavkooEmptyWidget(
                      scene: LavkooScene.ticket,
                      title:
                          getTranslated('clearance_choose_products', context)!)
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: <Widget>[
                        LavkooSectionTitleWidget(
                          title:
                              '${getTranslated('product_list', context)}: ${chosen.length}',
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                        ),
                        for (int index = 0; index < chosen.length; index++)
                          ClearanceAddListItem(
                              key: ValueKey<int?>(chosen[index].id),
                              product: chosen[index],
                              index: index,
                              isAsked: _isAsked),
                      ],
                    ),
            ),
            LavkooBottomBarWidget(children: <Widget>[
              OutlinedButton(
                onPressed: chosen.isEmpty ? null : sale.clearSelectedProducts,
                child: Text(getTranslated('cancel', context)!),
              ),
              LavkooBusyButtonWidget(
                text: getTranslated('add_products', context)!,
                isBusy: sale.isLoading && chosen.isNotEmpty,
                onPressed: chosen.isEmpty ? null : () => _addAll(sale),
              ),
            ]),
          ]);
        },
      ),
    );
  }
}
