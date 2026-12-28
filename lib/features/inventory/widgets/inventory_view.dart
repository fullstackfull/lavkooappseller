import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/controllers/inventory_controller.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/models/inventory_models.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/stock_adjust_sheet.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';

/// The shop's stock, and why every number is what it is.
///
/// A view rather than a screen, because the same list is the whole shop's stock
/// from the menu and one product's history from that product's page — the same
/// records, narrowed.
///
/// The marketplace has recorded each movement all along — the change, the
/// balance it left, a reason and who made it — and the app has never shown any
/// of it. A stock level that changes for no stated reason is the kind of figure
/// people stop trusting and start keeping a spreadsheet beside.
///
/// Warehouses and batches appear only where the marketplace runs them for this
/// seller. An empty warehouse section implies they ought to have warehouses;
/// showing nothing is the truth.
class InventoryView extends StatefulWidget {
  /// Narrow everything to one product, when opened from that product.
  final int? productId;
  final String? productName;

  /// Only meaningful alongside a product: the correction sheet shows what the
  /// level will read once the change lands, and it cannot do that without
  /// knowing what it reads now.
  final int currentStock;

  const InventoryView({super.key, this.productId, this.productName, this.currentStock = 0});

  @override
  State<InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<InventoryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final InventoryController inventory = Provider.of<InventoryController>(context, listen: false);
    await inventory.getOverview();
    await inventory.getMovements(
      productId: widget.productId,
      clearProduct: widget.productId == null,
      clearType: true,
    );
    if (inventory.overview?.warehousesEnabled ?? false) {
      await inventory.getWarehouses(productId: widget.productId);
    }
    if (inventory.overview?.batchesEnabled ?? false) {
      await inventory.getBatches();
    }
  }

  Future<void> _openAdjustSheet() async {
    final InventoryController inventory = Provider.of<InventoryController>(context, listen: false);
    // The balance the ledger last recorded, when it has one — the product's own
    // column is what the seller last saw, which may be a screen old.
    final int currentStock = inventory.movements?.movements.firstOrNull?.balanceAfter ?? widget.currentStock;

    await showLavkooSheet<bool>(
      context,
      (_) => StockAdjustSheet(
        productId: widget.productId!,
        productName: widget.productName,
        currentStock: currentStock,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryController>(
      builder: (context, inventory, _) {
        final InventoryOverviewModel? overview = inventory.overview;
        final List<StockMovementModel> movements = inventory.movements?.movements ?? const [];

        return Column(children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  if (overview != null && widget.productId == null) _overview(context, overview),
                  if (widget.productId != null) _balance(context, movements.firstOrNull?.balanceAfter ?? widget.currentStock),

                  if (overview != null && overview.batchesEnabled) ...[
                    if (_ofThisPage(inventory.expired).isNotEmpty)
                      _batchSection(context, 'expired_batches', _ofThisPage(inventory.expired), until: 'expired_since', color: LavkooPalette.of(context).error),
                    if (_ofThisPage(inventory.expiringSoon).isNotEmpty)
                      _batchSection(context, 'expiring_soon', _ofThisPage(inventory.expiringSoon), color: LavkooPalette.of(context).warning),
                  ],
                  if (overview != null && overview.warehousesEnabled && inventory.warehouses.isNotEmpty) _warehouses(context, inventory),

                  if (movements.isNotEmpty)
                    LavkooGroupWidget(
                      title: getTranslated('stock_movements', context) ?? '',
                      child: Column(children: [
                        for (final (int index, StockMovementModel movement) in movements.indexed) ...[
                          if (index > 0) const Divider(height: 25),
                          _movement(context, movement),
                        ],
                      ]),
                    )
                  else if (inventory.isLoading)
                    SizedBox(height: 420, child: LavkooBonesWidget(height: 72, count: 5, padding: EdgeInsets.zero))
                  else if (inventory.whyNotRead() != null)
                    LavkooUnreadWidget(why: inventory.whyNotRead(), again: _load)
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: NoDataScreen(
                        title: widget.productId == null ? 'no_stock_movements_yet' : 'no_stock_movements_of_the_product',
                        scene: LavkooScene.bottleLow,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (widget.productId != null)
            LavkooBottomBarWidget(children: [
              FilledButton.icon(
                onPressed: _openAdjustSheet,
                icon: const Icon(Icons.tune_rounded, size: 20),
                label: Text(getTranslated('correct_stock', context) ?? ''),
              ),
            ]),
        ]);
      },
    );
  }

  /// The units on hand first, then how many products can be sold, are about to run out, and are gone.
  Widget _overview(BuildContext context, InventoryOverviewModel overview) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(getTranslated('units_on_hand', context) ?? '', style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
        Text('${overview.unitsOnHand}', style: robotoBold.copyWith(fontSize: 30, height: 1.3, color: palette.text)),
        const SizedBox(height: 14),
        Row(children: [
          _count(context, 'products', overview.products, palette.text),
          _count(context, 'running_low', overview.runningLow, overview.runningLow > 0 ? palette.warning : palette.text),
          _count(context, 'out_of_stock', overview.outOfStock, overview.outOfStock > 0 ? palette.warning : palette.text),
        ]),
        const Divider(height: 29),
        if (overview.lowStockThreshold != null)
          LavkooFactWidget(name: getTranslated('low_stock_threshold', context) ?? '', value: '${overview.lowStockThreshold}'),
        LavkooFactWidget(name: getTranslated('movements_recorded', context) ?? '', value: '${overview.movementsRecorded}'),
      ]),
    );
  }

  Widget _count(BuildContext context, String name, int count, Color color) => Expanded(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$count', style: robotoBold.copyWith(fontSize: 20, color: color)),
      Text(getTranslated(name, context) ?? name, maxLines: 2, style: robotoRegular.copyWith(fontSize: 12.5, color: LavkooPalette.of(context).mutedText)),
    ]),
  );

  Widget _balance(BuildContext context, int stock) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Expanded(child: Text(getTranslated('current_stock', context) ?? '', style: robotoMedium.copyWith(fontSize: 14.5, color: palette.mutedText))),
        Text('$stock', style: robotoBold.copyWith(fontSize: 30, height: 1.2, color: stock > 0 ? palette.text : palette.warning)),
      ]),
    );
  }

  Widget _warehouses(BuildContext context, InventoryController inventory) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooGroupWidget(
      title: getTranslated('warehouses', context) ?? '',
      child: Column(children: [
        for (final (int index, warehouse) in inventory.warehouses.indexed) ...[
          if (index > 0) const Divider(height: 25),
          Row(children: [
            Icon(Icons.warehouse_outlined, size: 22, color: palette.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(warehouse.name ?? '#${warehouse.id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
                if (warehouse.address != null && warehouse.address!.isNotEmpty)
                  Text(warehouse.address!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
              ]),
            ),
            if (warehouse.isDefault) LavkooPillWidget(text: getTranslated('default', context) ?? '', color: palette.primary),
          ]),
        ],
      ]),
    );
  }

  /// The batches of the product the page is about, or those of the whole shop where it is about none.
  List<ProductBatchModel> _ofThisPage(List<ProductBatchModel> batches) => widget.productId == null
      ? batches
      : batches.where((ProductBatchModel batch) => batch.productId == widget.productId).toList();

  Widget _batchSection(BuildContext context, String title, List<ProductBatchModel> batches, {required Color color, String until = 'expires'}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNoticeWidget(
      margin: const EdgeInsets.only(bottom: 12),
      icon: Icons.event_busy_outlined,
      color: color,
      title: getTranslated(title, context) ?? '',
      child: Column(children: [
        for (final ProductBatchModel batch in batches)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(batch.batchNumber ?? '#${batch.id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
                  if (batch.expiryDate != null)
                    Text('${getTranslated(until, context) ?? ''} ${DateConverter.isoStringToLocalDateOnly(batch.expiryDate!)}', style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
                ]),
              ),
              Text('${batch.quantity}', style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
            ]),
          ),
      ]),
    );
  }

  /// The reasons the shop picks from have words of their own; the reason of a return comes as it was written.
  String _reasonInWords(String reason) {
    final String key = 'reason_$reason';
    final String told = getTranslated(key, context)!;

    return told == key ? reason : told;
  }

  Widget _movement(BuildContext context, StockMovementModel movement) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color color = movement.isIncrease ? palette.success : palette.warning;
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText);
    final String about = [
      if (movement.reason != null) _reasonInWords(movement.reason!),
      if (movement.note != null && movement.note!.isNotEmpty) getTranslated(movement.note, context)!,
      if (movement.createdByType != null) getTranslated(movement.createdByType!, context) ?? movement.createdByType!,
    ].join(' · ');

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(movement.isIncrease ? Icons.south_west_rounded : Icons.north_east_rounded, size: 20, color: color),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated('movement_${movement.type}', context) ?? movement.type, style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
          if (about.isNotEmpty) Text(about, maxLines: 2, overflow: TextOverflow.ellipsis, style: quiet),
          if (movement.createdAt != null) Text(DateConverter.isoStringToLocalDateAndTime(movement.createdAt!), style: quiet),
        ]),
      ),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(movement.isIncrease ? '+${movement.qtyChange}' : '${movement.qtyChange}',
            textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 16, color: color)),
        if (movement.balanceAfter != null)
          Text('${getTranslated('balance_after', context)} ${movement.balanceAfter}', style: quiet),
      ]),
    ]);
  }
}
