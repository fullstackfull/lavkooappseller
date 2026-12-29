import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/models/clearnace_sale_product_model.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/screens/clearance_search_product_screen.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/screens/clearance_terms_screen.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/delete_confiramation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_window_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/show_confirmation_bottom_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The sale of the shop: its window with the awning and the terms, and beneath it every product that
/// hangs in it with its tag.
class ClearanceSaleScreen extends StatefulWidget {
  const ClearanceSaleScreen({super.key});

  @override
  State<ClearanceSaleScreen> createState() => _ClearanceSaleScreenState();
}

class _ClearanceSaleScreenState extends State<ClearanceSaleScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _load() {
    if (mounted) {
      Provider.of<ClearanceSaleController>(context, listen: false)
          .getClearanceConfigData();
    }
  }

  void _openTerms() => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) => const ClearanceTermsScreen()));

  Future<void> _turn(bool isActive) async {
    final ClearanceSaleController sale =
        Provider.of<ClearanceSaleController>(context, listen: false);
    if (!isActive) {
      await sale.updateConfigStatus(0);
    } else if (sale.clearanceConfigModel?.id == null) {
      showCustomSnackBarWidget(
          getTranslated('please_setup_the_configuration_first', context),
          context,
          sanckBarType: SnackBarType.warning);
    } else {
      showLavkooSheet<void>(context,
          (_) => const ShowConfirmationBottomSheetWidget(isActive: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('clearance_sale', context)),
      body: Consumer<ClearanceSaleController>(
        builder: (BuildContext context, ClearanceSaleController sale, _) {
          final bool isRead = sale.clearanceConfigModel != null;

          return Column(children: <Widget>[
            Expanded(
              child: isRead
                  ? ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      children: <Widget>[
                        SaleWindowWidget(
                            sale: sale, onTurn: _turn, onTerms: _openTerms),
                        _InTheSale(sale: sale, scroll: _scroll),
                      ],
                    )
                  : LavkooUnreadWidget(
                      why: sale.whyNotRead(),
                      again: _load,
                      waiting: const _Waiting()),
            ),
            LavkooBottomBarWidget(children: <Widget>[
              FilledButton.icon(
                icon: const Icon(Icons.add_rounded),
                label: Text(getTranslated('add_products', context)!),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => const ClearanceSearchProductScreen())),
              ),
            ]),
          ]);
        },
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(children: <Widget>[
          LavkooBonesWidget(of: LavkooBones.stage, height: 330),
          LavkooBonesWidget(of: LavkooBones.row, count: 3),
        ]),
      );
}

/// Every product of the sale.
class _InTheSale extends StatelessWidget {
  const _InTheSale({required this.sale, required this.scroll});

  final ClearanceSaleController sale;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final List<Products>? products =
        sale.clearanceSaleProductModel?.products;
    if (products == null) {
      return LavkooUnreadWidget(
          why: sale.whyNotRead(),
          again: () => sale.getClearanceSaleProductList(1),
          waiting: const LavkooBonesWidget(of: LavkooBones.row, count: 3));
    }
    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: LavkooEmptyWidget(
            scene: LavkooScene.ticket,
            title:
                getTranslated('add_product_show_in_the_clearance', context)!),
      );
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 10, 0),
            child: Row(children: <Widget>[
              Expanded(
                child: Text(
                    '${getTranslated('product_list', context)}: ${sale.clearanceSaleProductModel?.totalSize ?? 0}',
                    style: LavkooType.title
                        .copyWith(color: LavkooPalette.of(context).text)),
              ),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: LavkooPalette.of(context).error),
                onPressed: () => showLavkooSheet<void>(context,
                    (_) => const DeleteConfirmationDialogWidget(null, null)),
                child: Text(getTranslated('clear_all', context)!),
              ),
            ]),
          ),
          PaginatedListViewWidget(
            reverse: false,
            scrollController: scroll,
            totalSize: sale.clearanceSaleProductModel?.totalSize ?? 0,
            offset: sale.clearanceSaleProductModel?.offset,
            onPaginate: (int? offset) =>
                sale.getClearanceSaleProductList(offset!),
            itemView: Column(children: <Widget>[
              for (int index = 0; index < products.length; index++) ...<Widget>[
                if (index > 0)
                  const Divider(height: 1, indent: 20, endIndent: 20),
                ClearanceProductWidget(
                    products: products[index], index: index),
              ],
            ]),
          ),
        ]);
  }
}
