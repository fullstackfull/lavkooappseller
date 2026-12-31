import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/filter_icon_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_shelves_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// Everything the shop sells, as it stands on its shelves.
class ProductListMenuScreen extends StatefulWidget {
  final bool fromNotification;

  /// True when hosted as a dashboard tab: no PopScope (the shell owns back handling) and no back arrow in the app bar.
  final bool isTab;

  /// Where one product is to be chosen instead of opened.
  final ValueChanged<Product>? onChosen;
  const ProductListMenuScreen(
      {super.key,
      this.fromNotification = false,
      this.isTab = false,
      this.onChosen});

  @override
  State<ProductListMenuScreen> createState() => _ProductListMenuScreenState();
}

class _ProductListMenuScreenState extends State<ProductListMenuScreen> {
  final DebounceHelper _debounce = DebounceHelper(milliseconds: 500);
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProductController>()
      ..clearFilterData()
      ..getBrandList(context, LocalizationController.apiLanguageCode(context));
    // A notification can open this screen before anything has asked who the seller is; as a tab, the home page asks.
    final ProfileController profile = context.read<ProfileController>();
    if (widget.fromNotification && profile.userId == null) {
      profile.getSellerInfo();
    }
  }

  @override
  void dispose() {
    _debounce.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _leave() => widget.fromNotification
      ? Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
          (_) => false)
      : Navigator.of(context).pop();

  void _clearSearch() {
    searchController.clear();
    context.read<ProductController>().showProducts(context, searched: '');
  }

  @override
  Widget build(BuildContext context) {
    final int? sellerId =
        context.select((ProfileController profile) => profile.userId);

    return PopScope(
      canPop: widget.isTab,
      onPopInvokedWithResult: (bool didPop, _) {
        // As a tab this page stays mounted inside the dashboard; back handling belongs to the shell alone there.
        if (!widget.isTab && !didPop) _leave();
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated(
              widget.onChosen == null ? 'product_list' : 'choose_a_product',
              context),
          isBackButtonExist: !widget.isTab,
          onBackPressed: _leave,
        ),
        // The list, the search and the filters all ask for the products of one seller, so none of them is shown until the
        // seller is known.
        body: sellerId == null
            ? RefreshIndicator(
                onRefresh: context.read<ProfileController>().getSellerInfo,
                child: const OrderShimmer(),
              )
            : Column(children: <Widget>[
                _Search(
                  controller: searchController,
                  onChanged: (String words) => _debounce.run(() {
                    if (!mounted) return;
                    context
                        .read<ProductController>()
                        .showProducts(context, searched: words);
                  }),
                  onClear: _clearSearch,
                ),
                const _LetIntoTheShop(),
                Expanded(
                  child: ProductShelvesWidget(
                      onClearSearch: _clearSearch, onChosen: widget.onChosen),
                ),
              ]),
      ),
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 12),
        child: Row(children: <Widget>[
          Expanded(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (BuildContext context, TextEditingValue words, _) =>
                  CustomSearchFieldWidget(
                controller: controller,
                hint: getTranslated('search_by_product_name', context),
                prefix: Images.iconsSearch,
                iconPressed: () => onChanged(controller.text),
                onSubmit: onChanged,
                onChanged: onChanged,
                onClear: words.text.isEmpty ? null : onClear,
              ),
            ),
          ),
          const SizedBox(width: 6),
          FilterIconWidget(
            filterCount: context.select(
                (ProductController products) => products.filterModel.count),
            onTap: () => showLavkooSheet<void>(
                context, (_) => const ProductFilterBottomSheet()),
          ),
        ]),
      );
}

/// Whether the platform let a product into the shop.
class _LetIntoTheShop extends StatelessWidget {
  const _LetIntoTheShop();

  @override
  Widget build(BuildContext context) => LavkooChoicesWidget<String>(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        choices: <String, String>{
          for (final (String answer, String name) in const <(String, String)>[
            ('all', 'all'),
            ('approved', 'approved'),
            ('new_product', 'waits_for_approval'),
            ('denied', 'denied'),
          ])
            answer: getTranslated(name, context)!,
        },
        chosen: context.select((ProductController products) =>
            products.filterModel.isApproved ?? 'all'),
        onChosen: (String answer) {
          final ProductController products = context.read<ProductController>();
          products.showProducts(context,
              filter: products.filterModel.copyWith(isApproved: answer));
        },
      );
}
