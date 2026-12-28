import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stepper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/edit%20_product_bottomsheet.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_choice.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The goods of the shop, to be put into an order: found by their name, added with one touch, and where they come in shades
/// or sizes these are asked for first.
class EditProductSearchSuggestion extends StatefulWidget {
  const EditProductSearchSuggestion({super.key, required this.orderId});

  final int orderId;

  @override
  State<EditProductSearchSuggestion> createState() =>
      _EditProductSearchSuggestionState();
}

class _EditProductSearchSuggestionState
    extends State<EditProductSearchSuggestion> {
  static const int _aPage = 20;

  final TextEditingController searchController = TextEditingController();
  late final OrderEditController _order = context.read<OrderEditController>();
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _find());
  }

  @override
  void dispose() {
    _typing?.cancel();
    _order.emptySearchListAddList();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _find([int page = 1]) => _order.getSearchProductList(
      '${context.read<ProfileController>().userId}',
      '${widget.orderId}',
      page,
      LocalizationController.apiLanguageCode(context),
      searchController.text.trim());

  void _findSoon() {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), _find);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .84,
        child: Column(children: <Widget>[
          LavkooSheetHeadWidget(title: getTranslated('add_product', context)!),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: CustomSearchFieldWidget(
              controller: searchController,
              hint: getTranslated('search_products', context),
              prefix: '',
              iconPressed: _find,
              onChanged: (_) => _findSoon(),
              onSubmit: (_) => _find(),
              onClear: searchController.text.isEmpty
                  ? null
                  : () {
                      searchController.clear();
                      _find();
                    },
            ),
          ),
          Expanded(child: _found(context.watch<OrderEditController>())),
        ]),
      );

  Widget _found(OrderEditController order) {
    final ProductModel? found = order.sellerProductModel;
    final List<Product> products = <Product>[
      for (final Product product in found?.products ?? const <Product>[])
        if (product.requestStatus == 1) product,
    ];

    if (found == null) {
      return LavkooUnreadWidget(
        why: order.whyNotRead(),
        again: _find,
        waiting: const LavkooBonesWidget(
            of: LavkooBones.row,
            count: 6,
            padding: EdgeInsets.symmetric(horizontal: 16)),
      );
    }
    if (products.isEmpty) {
      return SingleChildScrollView(
        child: LavkooEmptyWidget(
          scene: LavkooScene.searchNone,
          title: getTranslated('no_product_found', context)!,
        ),
      );
    }
    return LazyPaginatedListView(
      totalSize: found.totalSize,
      offset: found.offset,
      pageSize: _aPage,
      padding: EdgeInsets.only(
          bottom: 16 + MediaQuery.paddingOf(context).bottom,
          left: 4,
          right: 4),
      itemCount: products.length,
      onPaginate: _find,
      itemBuilder: (_, int index) =>
          _FoundProduct(product: products[index], order: order),
    );
  }
}

class _FoundProduct extends StatelessWidget {
  const _FoundProduct({required this.product, required this.order});

  final Product product;
  final OrderEditController order;

  bool get _isDigital => product.productType == 'digital';
  bool get _hasChoices => product.variation?.isNotEmpty ?? false;

  @override
  Widget build(BuildContext context) {
    final ({double? start, double? end}) range =
        ProductHelper.getProductPriceRange(product);
    final bool isDearer = (range.end ?? 0) > (range.start ?? 0);
    final ProductPrice price = ProductPrice.of(context, product,
        unitPrice: isDearer ? range.start : null);
    final ProductChoice only = ProductChoice.of(product).first;
    final int first = product.minimumOrderQty ?? 1;
    final bool isGone = !_isDigital && !_hasChoices && only.stock < first;

    return Opacity(
      opacity: _isDigital || isGone ? .55 : 1,
      child: LavkooProductRowWidget(
        url: product.thumbnailFullUrl?.path ?? '',
        name: product.name ?? '',
        brand: product.brand?.name,
        note: _isDigital
            ? getTranslated('digital_product_not_allowed', context)
            : isGone
                ? getTranslated('out_of_stock', context)
                : '${getTranslated('current_stock', context)}: ${product.currentStock ?? 0}',
        figure: price.now,
        isFigureUnderTheWords: true,
        underFigure: isDearer
            ? Text(getTranslated('and_up', context)!,
                style: LavkooType.small
                    .copyWith(color: LavkooPalette.of(context).mutedText))
            : price.before == null
                ? null
                : LavkooPriceBeforeText(price.before!),
        trailing: _isDigital || isGone
            ? null
            : _hasChoices
                ? LavkooRoundButtonWidget(
                    icon: Icons.tune_rounded,
                    label: getTranslated('variation', context)!,
                    onTap: () => _choose(context),
                  )
                : _take(context, only, first),
        onTap: _hasChoices && !_isDigital ? () => _choose(context) : null,
      ),
    );
  }

  Widget _take(BuildContext context, ProductChoice only, int first) {
    final int taken = order.quantityOf(product, only);

    return taken == 0
        ? LavkooRoundButtonWidget(
            icon: Icons.add_rounded,
            label: getTranslated('add_to_order', context)!,
            onTap: () => order.addToCart(product, only, first),
          )
        : LavkooStepperWidget(
            quantity: taken,
            least: 0,
            most: only.stock,
            size: 44,
            onChanged: (int quantity) => order.addToCart(
                product, only, quantity < first ? 0 : quantity),
          );
  }

  void _choose(BuildContext context) => showLavkooSheet<void>(
      context, (_) => EditProductCartBottomSheetWidget(product: product));
}
