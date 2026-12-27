import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/screens/clearance_search_product_screen.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_offer_setup_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/delete_confiramation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/show_confirmation_bottom_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';


class ClearanceSaleScreen extends StatefulWidget {
  const ClearanceSaleScreen({super.key});

  @override
  State<ClearanceSaleScreen> createState() => _ClearanceSaleScreenState();
}

class _ClearanceSaleScreenState extends State<ClearanceSaleScreen> {

  ScrollController scrollController = ScrollController();


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Provider.of<ClearanceSaleController>(context, listen: false).getClearanceConfigData();
    });
  }

  Future<void> _turn(bool isActive) async {
    final clearanceController = Provider.of<ClearanceSaleController>(context, listen: false);

    if (isActive) {
      if (clearanceController.clearanceConfigModel?.id == null) {
        showCustomSnackBarWidget(getTranslated('please_setup_the_configuration_first', context), context, sanckBarType: SnackBarType.warning);
        return;
      }
      showLavkooSheet(context, (ctx) => const ShowConfirmationBottomSheetWidget(isActive: true));
    } else {
      await clearanceController.updateConfigStatus(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('clearance_sale', context)),
      body: Consumer<ClearanceSaleController>(
        builder: (context, clearanceController, child) {
          final products = clearanceController.clearanceSaleProductModel?.products;

          return Column(children: [
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.only(top: 4, bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  LavkooCardWidget(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: LavkooSwitchFieldWidget(
                      title: getTranslated('active_clearance_sale_offer', context)!,
                      note: getTranslated('show_your_offer_in_the_store_details', context)!,
                      value: clearanceController.clearanceConfigModel?.isActive == 1,
                      isStrong: true,
                      onChanged: _turn,
                    ),
                  ),

                  const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: ClearanceOfferSetupWidget()),

                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 4),
                    child: Row(children: [
                      Text(getTranslated('product_list', context)!, style: robotoBold.copyWith(fontSize: 16.5, color: LavkooPalette.of(context).text)),
                      if (products?.isNotEmpty ?? false) ...[
                        const SizedBox(width: 10),
                        LavkooPillWidget(text: '${clearanceController.clearanceSaleProductModel?.totalSize ?? 0}', color: LavkooPalette.of(context).primary),
                        const Spacer(),
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: LavkooPalette.of(context).error),
                          onPressed: () => showLavkooSheet(context, (_) => const DeleteConfirmationDialogWidget(null, null)),
                          child: Text(getTranslated('clear_all', context)!),
                        ),
                      ],
                    ]),
                  ),

                  if (products == null)
                    const SizedBox(height: 420, child: LavkooBonesWidget(height: 120, count: 3, padding: EdgeInsets.symmetric(horizontal: 16)))
                  else if (products.isEmpty)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 24, 16, 24),
                      child: NoDataScreen(title: 'add_product_show_in_the_clearance', scene: LavkooScene.ticket, padding: EdgeInsets.zero),
                    )
                  else
                    PaginatedListViewWidget(
                      reverse: false,
                      scrollController: scrollController,
                      totalSize: clearanceController.clearanceSaleProductModel?.totalSize ?? 0,
                      offset: clearanceController.clearanceSaleProductModel?.offset,
                      onPaginate: (int? offset) async {
                        await clearanceController.getClearanceSaleProductList(offset!);
                      },
                      itemView: ListView.builder(
                        itemCount: products.length,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (BuildContext context, int index) => ClearanceProductWidget(products: products[index], index: index),
                      ),
                    ),
                ]),
              ),
            ),
            LavkooBottomBarWidget(children: [
              FilledButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: Text(getTranslated('add_products', context)!),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_)=> const ClearanceSearchProductScreen())),
              ),
            ]),
          ]);
        },
      ),
    );
  }
}
