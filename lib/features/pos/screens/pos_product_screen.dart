import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/category_filter_botto_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/department_rail_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_cart_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_product_list_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/product_search_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// The counter: the departments at its side, their goods beside them, and the edge of the bill under the thumb.
class POSProductScreen extends StatefulWidget {
  const POSProductScreen({super.key});

  @override
  State<POSProductScreen> createState() => _POSProductScreenState();
}

class _POSProductScreenState extends State<POSProductScreen>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  late final ProductController _goods =
      Provider.of<ProductController>(context, listen: false);

  static const double _side = 16;

  /// What lies over the end of the goods.
  static const double _foot =
      Dimensions.floatingNavClearance + PosCartBarWidget.height + 16;

  /// The found goods get the room of the bill while somebody writes what to look for.
  bool _isWriting = false;

  @override
  void didChangeMetrics() {
    final bool isWriting = View.of(context).viewInsets.bottom > 0;
    if (isWriting != _isWriting) setState(() => _isWriting = isWriting);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _goods
      ..shoHideDialog(false, notify: false)
      ..getPosProductList(1, context, <String>[]);
    Provider.of<CategoryController>(context, listen: false)
      ..emptyCategoryList()
      ..getCategoryList(
          context, null, LocalizationController.apiLanguageCode(context));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  void _search(String words) {
    words.trim().isEmpty
        ? _goods.shoHideDialog(false)
        : _goods.getSearchedPosProductList(
            context, words.trim(), _goods.posSelectedCategoryIds);
  }

  void _leaveTheSearch() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _goods.shoHideDialog(false);
  }

  void _showTheGoodsOf(String? department) {
    _goods.getPosProductList(
        1, context, <String>[if (department != null) department]);
    if (_searchController.text.isNotEmpty) _search(_searchController.text);
  }

  Future<void> _readAgain() =>
      _goods.getPosProductList(1, context, _goods.posSelectedCategoryIds);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('pos', context),
          isCart: true,
          isAction: true,
          isBackButtonExist: false),
      body: Stack(children: <Widget>[
        Column(children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(_side, 4, _side, 10),
            child: _field(),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _rail(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                        start: 6, end: _side),
                    child: _goodsOnTheCounter(),
                  ),
                ),
              ],
            ),
          ),
        ]),
        if (!_isWriting)
          const Positioned(
            left: 8,
            right: 8,
            bottom: -PosCartBarWidget.farthest,
            child: PosCartBarWidget(),
          ),
      ]),
    );
  }

  Widget _field() => ListenableBuilder(
        listenable: _searchController,
        builder: (BuildContext context, _) => CustomSearchFieldWidget(
          controller: _searchController,
          hint: getTranslated('search_by_product_name', context),
          prefix: Images.iconsSearch,
          iconPressed: () => FocusScope.of(context).unfocus(),
          onChanged: _search,
          onClear: _searchController.text.isEmpty ? null : _leaveTheSearch,
          isFilter: true,
          filterAction: () => showLavkooSheet<void>(
              context, (_) => const CategoryFilterBottomSheetWidget()),
        ),
      );

  Widget _rail() => Consumer2<CategoryController, ProductController>(
        builder: (BuildContext context, CategoryController departments,
                ProductController goods, _) =>
            DepartmentRailWidget(
          departments: departments.categoryList ?? const <CategoryModel>[],
          chosen: goods.posSelectedCategoryIds,
          onChosen: _showTheGoodsOf,
          foot: _foot,
        ),
      );

  Widget _goodsOnTheCounter() => Consumer<ProductController>(
        builder: (BuildContext context, ProductController goods, _) {
          if (goods.showDialog) {
            return ProductSearchDialogWidget(
                again: () => _search(_searchController.text),
                padding: const EdgeInsets.only(bottom: _foot));
          }
          final ProductModel? page = goods.posProductModel;
          if (page == null) {
            return LavkooUnreadWidget(
              why: goods.whyNotRead(ProductController.counterGoods),
              again: _readAgain,
              waiting: const LavkooBonesWidget(
                  of: LavkooBones.niches, padding: EdgeInsets.only(top: 4)),
            );
          }

          return RefreshIndicator(
            onRefresh: _readAgain,
            child: page.products?.isEmpty ?? true
                ? _nothingHere()
                : PosProductListWidget(
                    goods: page,
                    padding: const EdgeInsets.only(top: 4, bottom: _foot)),
          );
        },
      );

  Widget _nothingHere() => ListView(children: <Widget>[
        LavkooEmptyWidget(
          scene: LavkooScene.shelf,
          sceneSize: 120,
          padding: const EdgeInsets.fromLTRB(8, 24, 8, 24),
          title: getTranslated('no_product_found', context)!,
          note: getTranslated('no_goods_in_these_categories', context),
        ),
      ]);
}
