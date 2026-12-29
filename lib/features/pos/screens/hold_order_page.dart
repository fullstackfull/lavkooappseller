import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/hold_order_item_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// The sales put aside, as slips on a spike: the last one lies on top, and one touch goes on with any of them.
class HoldOrderScreen extends StatefulWidget {
  const HoldOrderScreen({super.key});

  @override
  State<HoldOrderScreen> createState() => _HoldOrderScreenState();
}

class _HoldOrderScreenState extends State<HoldOrderScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _wanted = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String wanted) =>
      setState(() => _wanted = wanted.trim().toLowerCase());

  bool _isWanted(TemporaryCartListModel sale) =>
      _nameOf(sale).toLowerCase().contains(_wanted);

  String _nameOf(TemporaryCartListModel sale) =>
      PosCustomerId.isWalkIn(sale.userId)
          ? getTranslated('walk_in_customer', context)!
          : sale.customerName ?? '';

  @override
  Widget build(BuildContext context) {
    final CartController till = context.watch<CartController>();
    final List<TemporaryCartListModel> held = till.customerCartList;
    final List<TemporaryCartListModel> shown =
        held.reversed.where(_isWanted).toList();

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('held_sales', context)),
      body: held.isEmpty
          ? const NoDataScreen(
              title: 'no_hold_order', scene: LavkooScene.bagEmpty)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: <Widget>[
                if (held.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: CustomSearchFieldWidget(
                      controller: _searchController,
                      hint: getTranslated('search_by_customer_name', context),
                      prefix: Images.iconsSearch,
                      iconPressed: () => FocusScope.of(context).unfocus(),
                      onChanged: _search,
                    ),
                  ),
                _HowItGoesOn(isASaleInHand: till.lines.isNotEmpty),
                for (final (int place, TemporaryCartListModel sale)
                    in shown.indexed)
                  HoldOrderItemWidget(
                    key: ObjectKey(sale),
                    customerCard: sale,
                    name: _nameOf(sale),
                    index: held.indexOf(sale),
                    isOnTop: place == 0,
                    isLast: place == shown.length - 1,
                  ),
                if (shown.isEmpty)
                  const NoDataScreen(
                      title: 'no_customer_of_this_name',
                      scene: LavkooScene.searchNone),
              ],
            ),
    );
  }
}

class _HowItGoesOn extends StatelessWidget {
  const _HowItGoesOn({required this.isASaleInHand});

  final bool isASaleInHand;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Text(
            getTranslated(
                isASaleInHand
                    ? 'go_on_with_a_sale_and_hold_this_one'
                    : 'go_on_with_a_sale',
                context)!,
            style: LavkooType.note.copyWith(
                height: 1.5, color: LavkooPalette.of(context).secondText)),
      );
}
