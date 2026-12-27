import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/chearance_slale_add_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_add_list_item.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_search_suggestion_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';

class ClearanceSearchProductScreen extends StatefulWidget {
  const ClearanceSearchProductScreen({super.key});

  @override
  State<ClearanceSearchProductScreen> createState() => _ClearanceSearchProductScreenState();
}

class _ClearanceSearchProductScreenState extends State<ClearanceSearchProductScreen> {
  TextEditingController searchController = TextEditingController();
  TextEditingController skuController = TextEditingController();
  int? userId;

  @override
  void initState() {
    userId = Provider.of<ProfileController>(context, listen: false).userId;
    super.initState();
  }


  void _addAll(ClearanceSaleController clearanceSaleController) {
    bool isWrongAmount = false;
    for(ClearanceSaleAddModel product in clearanceSaleController.clearanceSaleAddModel){
      if(product.isWrongAmount == true) {
        isWrongAmount = true;
        break;
      }
    }

    if(clearanceSaleController.clearanceConfigModel?.discountType ==  'product_wise' && isWrongAmount) {
      showCustomSnackBarWidget(getTranslated('some_product_contains_wrong_amount', context), context, isError: false, sanckBarType: SnackBarType.warning);
    } else {
      clearanceSaleController.clearanceSaleProductAdd();
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('clearance_sale', context)),
      body: Consumer<ClearanceSaleController>(
        builder: (context, clearanceSaleController, child) {
          final bool isEmpty = clearanceSaleController.selectedProductModel!.isEmpty;

          return Column(children: [
            const SearchSuggestion(),

            Expanded(
              child: isEmpty
                  ? const NoDataScreen(title: 'clearance_choose_products', scene: LavkooScene.ticket)
                  : SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        LavkooSectionTitleWidget(
                          title: getTranslated('product_list', context)!,
                          trailing: LavkooPillWidget(text: '${clearanceSaleController.selectedProductModel!.length}', color: palette.primary),
                        ),
                        for (int index = 0; index < clearanceSaleController.selectedProductModel!.length; index++)
                          ClearanceAddListItem(
                            product: clearanceSaleController.selectedProductModel![index],
                            index: index,
                          ),
                      ]),
                    ),
            ),

            LavkooBottomBarWidget(children: [
              OutlinedButton(
                onPressed: isEmpty ? null : clearanceSaleController.clearSelectedProducts,
                child: Text('${getTranslated('cancel', context)}'),
              ),
              LavkooBusyButtonWidget(
                text: getTranslated('add_products', context)!,
                isBusy: clearanceSaleController.isLoading && !isEmpty,
                onPressed: isEmpty ? null : () => _addAll(clearanceSaleController),
              ),
            ]),
          ]);
        },
      ),
    );
  }
}
