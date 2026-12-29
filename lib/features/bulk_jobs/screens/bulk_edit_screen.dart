import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/controllers/bulk_job_controller.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/bulk_change.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_job_receipt_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/goods_to_pick_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/keys_of_a_change_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/tray_of_goods_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/what_becomes_of_them_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// Choose the products, then choose what to do to them.
///
/// Selection comes first because it is the part a seller thinks about: which
/// products, found by searching, across as many pages as it takes. What is taken
/// from the list stands on a tray at the foot, so one sees at any moment what the
/// change is for — a bulk edit that does not say how much it is about to change
/// is the one people get wrong.
class BulkEditScreen extends StatefulWidget {
  const BulkEditScreen({super.key});

  @override
  State<BulkEditScreen> createState() => _BulkEditScreenState();
}

class _BulkEditScreenState extends State<BulkEditScreen> {
  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreAtTheBottom);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _debounce.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _load({String? search, bool reload = true}) {
    if (!mounted) return;
    final BulkJobController bulk = Provider.of<BulkJobController>(context, listen: false);
    bulk.getProducts(
      sellerId: '${Provider.of<ProfileController>(context, listen: false).userId}',
      languageCode: LocalizationController.apiLanguageCode(context),
      search: search,
      reload: reload,
    );
  }

  void _loadMoreAtTheBottom() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _load(reload: false);
    }
  }

  Future<void> _openOperationSheet(String type) async {
    final BulkJobModel? job = await showLavkooSheet<BulkJobModel>(context, (_) => _BulkOperationSheet(type: type));

    if (job == null || !mounted) return;

    // Straight to the receipt. The result of a bulk change is not a snackbar —
    // it is a list of what did and did not happen.
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => BulkJobReceiptScreen(jobId: job.id, initialJob: job),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BulkJobController>(
      builder: (BuildContext context, BulkJobController bulk, _) => Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('bulk_choose_products', context)),
        body: Column(children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: CustomSearchFieldWidget(
              controller: _searchController,
              hint: getTranslated('search_by_product_name', context),
              prefix: Images.iconsSearch,
              iconPressed: () {},
              onSubmit: (_) {},
              onChanged: (value) => _debounce.run(() => _load(search: value)),
            ),
          ),
          if (bulk.products.isNotEmpty) _howManyAreShown(bulk),
          Expanded(child: bulk.products.isEmpty ? _withoutProducts(bulk) : _list(bulk)),
          LavkooGrowWidget(child: bulk.selectedCount == 0 ? null : _foot(bulk)),
        ]),
      ),
    );
  }

  Widget _howManyAreShown(BulkJobController bulk) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 2),
        child: Row(children: <Widget>[
          Expanded(
            child: Text(
              (getTranslated('bulk_shown_of', context) ?? '')
                  .replaceAll('{shown}', '${bulk.products.length}')
                  .replaceAll('{all}', '${bulk.totalSize}'),
              style: LavkooType.note.copyWith(color: LavkooPalette.of(context).mutedText),
            ),
          ),
          TextButton(onPressed: bulk.selectLoaded, child: Text(getTranslated('bulk_select_loaded', context) ?? '')),
        ]),
      );

  Widget _withoutProducts(BulkJobController bulk) {
    if (bulk.isLoadingProducts) return const LavkooBonesWidget(height: 76, count: 7, padding: EdgeInsets.all(16));
    if (bulk.whyNotRead('products') case final String why) return LavkooUnreadWidget(why: why, again: _load);

    return LavkooEmptyWidget(
      scene: bulk.search.isEmpty ? LavkooScene.shelf : LavkooScene.searchNone,
      title: getTranslated('no_product_found', context) ?? '',
      note: getTranslated(bulk.search.isEmpty ? 'bulk_no_products_yet' : 'bulk_search_found_nothing', context),
    );
  }

  Widget _list(BulkJobController bulk) => ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        itemCount: bulk.products.length + (bulk.isLoadingProducts ? 1 : 0),
        itemBuilder: (_, int index) {
          if (index >= bulk.products.length) {
            return const Padding(padding: EdgeInsets.all(20), child: Center(child: LavkooBusyMarkWidget(size: 24)));
          }
          final Product product = bulk.products[index];

          return GoodsToPickWidget(product: product, isPicked: bulk.isSelected(product.id), onTap: () => bulk.toggle(product));
        },
      );

  Widget _foot(BulkJobController bulk) => LavkooBottomBarWidget(
        isShareEven: true,
        above: TrayOfGoodsWidget(goods: bulk.selectedProducts, onPutBack: bulk.toggle, onClear: bulk.clearSelection),
        children: <Widget>[
          OutlinedButton(
            onPressed: () => _openOperationSheet('stock_update'),
            child: Text(getTranslated('bulk_change_stock', context) ?? ''),
          ),
          FilledButton(
            onPressed: () => _openOperationSheet('price_update'),
            child: Text(getTranslated('bulk_change_price', context) ?? ''),
          ),
        ],
      );
}

/// The change itself: a way and a value, and before it is sent what becomes of the first few products by it.
///
/// Ways are offered rather than assumed because a seller running a seasonal
/// adjustment thinks in percent and a seller correcting a supplier change thinks
/// in money. Offering only one of the two turns the other into a spreadsheet
/// exercise, which is what a bulk tool exists to remove.
class _BulkOperationSheet extends StatefulWidget {
  final String type;
  const _BulkOperationSheet({required this.type});

  @override
  State<_BulkOperationSheet> createState() => _BulkOperationSheetState();
}

class _BulkOperationSheetState extends State<_BulkOperationSheet> {
  static const List<String> _priceModes = ['set', 'increase_percent', 'decrease_percent', 'increase_amount', 'decrease_amount'];
  static const List<String> _percentModes = ['increase_percent', 'decrease_percent'];
  static const List<String> _stockModes = ['set', 'increase', 'decrease'];

  final TextEditingController _valueController = TextEditingController();
  late String _mode = widget.type == 'price_update' ? _priceModes.first : _stockModes.first;

  /// What is wrong with the value, or why the platform would not take the change.
  String? _fault;

  bool get _isPrice => widget.type == 'price_update';
  bool get _isMoney => _isPrice && !_percentModes.contains(_mode);

  num? get _value => num.tryParse(_valueController.text.trim());

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _submit(BulkJobController bulk) async {
    final num? value = _value;
    if (value == null || value < 0) {
      setState(() => _fault = getTranslated('bulk_type_a_value', context));
      return;
    }

    final BulkJobModel? job = _isPrice
        ? await bulk.submitPriceUpdate(mode: _mode, value: value, onRefused: _refused)
        : await bulk.submitStockUpdate(mode: _mode, value: value.toInt(), onRefused: _refused);

    if (!mounted || job == null) return;
    Navigator.of(context).pop(job);
  }

  void _refused(String why) {
    if (mounted) setState(() => _fault = why);
  }

  void _turnTo(String mode) => setState(() {
        _mode = mode;
        _fault = null;
      });

  @override
  Widget build(BuildContext context) {
    final BulkJobController bulk = Provider.of<BulkJobController>(context);
    final num? value = _value;
    final BulkChange? change = value == null ? null : BulkChange(isPrice: _isPrice, mode: _mode, value: value);
    final int unchanged = change?.leaves(bulk.selectedProducts) ?? 0;

    return LavkooSheetWidget(
      title: getTranslated(_isPrice ? 'bulk_change_price' : 'bulk_change_stock', context) ?? '',
      above: unchanged == 0
          ? null
          : Text(
              '${getTranslated('bulk_will_stay', context)}: $unchanged',
              style: LavkooType.small.copyWith(color: LavkooPalette.of(context).warning),
            ),
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated('apply', context) ?? '',
          isBusy: bulk.isSubmitting,
          onPressed: () => _submit(bulk),
        ),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text('${getTranslated('bulk_products_will_change', context) ?? ''}: ${bulk.selectedCount}',
            style: LavkooType.note.copyWith(color: LavkooPalette.of(context).mutedText)),
        const SizedBox(height: 14),
        KeysOfAChangeWidget(
          modes: _isPrice ? _priceModes : _stockModes,
          chosen: _mode,
          onChosen: _turnTo,
          currencyMark: _isPrice ? PriceConverter.currencyMark(context) : '',
        ),
        const SizedBox(height: 18),
        _valueField(),
        if (change != null) WhatBecomesOfThemWidget(goods: bulk.selectedProducts, change: change),
      ]),
    );
  }

  Widget _valueField() {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooFieldWidget(
      name: getTranslated(_isMoney ? 'bulk_value_amount' : _isPrice ? 'bulk_value_percent' : 'bulk_value_pieces', context) ?? '',
      fault: _fault,
      child: TextField(
        controller: _valueController,
        keyboardType: TextInputType.numberWithOptions(decimal: _isPrice),
        inputFormatters: _isMoney
            ? MarketMoney.inputFormatters(
                outsideMarket: [MoneyInputFormatter(decimals: PriceConverter.decimalsToType(context))])
            : [FilteringTextInputFormatter.allow(_isPrice ? RegExp(r'^\d*\.?\d{0,2}') : RegExp(r'^\d*'))],
        style: LavkooType.figure(30, weight: 350, color: palette.text),
        onChanged: (_) => setState(() => _fault = null),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          hintText: '0',
          hintStyle: LavkooType.figure(30, weight: 350, color: palette.strongBorder),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          suffixText: _isMoney ? PriceConverter.currencyMark(context) : _isPrice ? '%' : null,
          suffixStyle: LavkooType.figure(17, weight: 500, color: palette.mutedText),
        ),
      ),
    );
  }
}
