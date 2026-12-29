import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/features/inventory/controllers/inventory_controller.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/models/inventory_models.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/batches_that_expire_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/stock_adjust_sheet.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/stock_movement_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/stock_on_hand_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/warehouses_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The stock of the whole shop from the menu, or of one product on the page of that product, and why every number is
/// what it is: each time something came in or went out, with what was left after it.
///
/// Warehouses and batches appear only where the marketplace runs them for this shop. An empty part would say that it
/// ought to have some.
class InventoryView extends StatefulWidget {
  const InventoryView({
    super.key,
    this.productId,
    this.productName,
    this.currentStock = 0,
    this.onCorrected,
  });

  /// Nothing for the whole shop.
  final int? productId;
  final String? productName;
  final int currentStock;

  /// The number of the product was changed here, which the page around it may show too.
  final VoidCallback? onCorrected;

  @override
  State<InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<InventoryView> {
  late final InventoryController _inventory =
      context.read<InventoryController>();

  bool get _isOfOneProduct => widget.productId != null;

  /// What the last movement left, which is newer than what the page before this one knew.
  int get _left =>
      _inventory.movements?.movements.firstOrNull?.balanceAfter ??
      widget.currentStock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await _inventory.getOverview();
    await _inventory.getMovements(
      productId: widget.productId,
      clearProduct: !_isOfOneProduct,
      clearType: true,
    );
    if (_inventory.overview?.warehousesEnabled ?? false) {
      await _inventory.getWarehouses(productId: widget.productId);
    }
    if (_inventory.overview?.batchesEnabled ?? false) {
      await _inventory.getBatches();
    }
  }

  Future<void> _correct() async {
    final bool? isCorrected = await showLavkooSheet<bool>(
      context,
      (_) => StockAdjustSheet(
        productId: widget.productId!,
        productName: widget.productName,
        currentStock: _left,
      ),
    );
    if (isCorrected ?? false) widget.onCorrected?.call();
  }

  List<ProductBatchModel> _ofThisPage(List<ProductBatchModel> batches) =>
      _isOfOneProduct
          ? batches
              .where((ProductBatchModel batch) =>
                  batch.productId == widget.productId)
              .toList()
          : batches;

  @override
  Widget build(BuildContext context) => Consumer<InventoryController>(
        builder: (BuildContext context, InventoryController inventory, _) {
          final List<StockMovementModel> movements =
              inventory.movements?.movements ?? const <StockMovementModel>[];

          return Column(children: <Widget>[
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: LazyPaginatedListView(
                  padding: const EdgeInsets.only(top: 2, bottom: 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  header: _head(inventory, movements),
                  totalSize: inventory.movements?.totalSize ?? 0,
                  offset: inventory.pageOfMovements,
                  pageSize: InventoryController.movementsAPage,
                  onPaginate: inventory.readPageOfMovements,
                  itemCount: movements.length,
                  itemBuilder: (BuildContext context, int index) =>
                      _movement(movements, index),
                ),
              ),
            ),
            if (_isOfOneProduct)
              LavkooBottomBarWidget(children: <Widget>[
                FilledButton.icon(
                  onPressed: _correct,
                  icon: const Icon(Icons.tune_rounded, size: 20),
                  label: Text(getTranslated('correct_stock', context)!),
                ),
              ]),
          ]);
        },
      );

  Widget _head(
      InventoryController inventory, List<StockMovementModel> movements) {
    final InventoryOverviewModel? overview = inventory.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_isOfOneProduct)
          StockOnHandWidget.ofProduct(
              product: widget.productId!,
              left: _left,
              limit: overview?.lowStockThreshold)
        else if (overview != null)
          StockOnHandWidget.ofShop(overview: overview),
        if (overview?.batchesEnabled ?? false) ...<Widget>[
          BatchesThatExpireWidget(
              batches: _ofThisPage(inventory.expired), isOver: true),
          BatchesThatExpireWidget(
              batches: _ofThisPage(inventory.expiringSoon), isOver: false),
        ],
        if ((overview?.warehousesEnabled ?? false) &&
            inventory.warehouses.isNotEmpty)
          WarehousesWidget(warehouses: inventory.warehouses),
        if (movements.isNotEmpty)
          LavkooSectionTitleWidget(
            title: getTranslated('stock_movements', context)!,
            note: getTranslated('latest_first', context),
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
          )
        else
          _nothing(inventory),
      ],
    );
  }

  Widget _nothing(InventoryController inventory) => inventory.isLoading ||
          inventory.movements == null && inventory.whyNotRead() == null
      ? const Padding(
          padding: EdgeInsets.only(top: 14),
          child: LavkooBonesWidget(height: 72, count: 5, of: LavkooBones.row))
      : inventory.whyNotRead() != null
          ? LavkooUnreadWidget(why: inventory.whyNotRead(), again: _load)
          : NoDataScreen(
              title: _isOfOneProduct
                  ? 'no_stock_movements_of_the_product'
                  : 'no_stock_movements_yet',
              scene: LavkooScene.bottleLow,
              padding: const EdgeInsets.only(top: 24),
            );

  Widget _movement(List<StockMovementModel> movements, int index) {
    final StockMovementModel movement = movements[index];
    final String day = DayNames.day(context, movement.createdAt);

    return StockMovementWidget(
      movement: movement,
      day: index == 0 ||
              DayNames.day(context, movements[index - 1].createdAt) != day
          ? day
          : null,
      limit: _inventory.overview?.lowStockThreshold,
      isOfOneProduct: _isOfOneProduct,
      isLast: index == movements.length - 1,
    );
  }
}
