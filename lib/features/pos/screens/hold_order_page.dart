import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/hold_order_item_widget.dart';

/// The bills put aside, to be taken up again when their customer comes back.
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

  @override
  Widget build(BuildContext context) {
    return Consumer<CartController>(
      builder: (context, cartController, _) {
        final List<TemporaryCartListModel> held = cartController.customerCartList;

        return Scaffold(
          appBar: CustomAppBarWidget(title: '${getTranslated('hold_orders', context)}${held.isEmpty ? '' : ' (${held.length})'}'),
          body: held.isEmpty
              ? const NoDataScreen(title: 'no_hold_order', scene: LavkooScene.bagEmpty)
              : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  if(held.length > 1) ...[
                    CustomSearchFieldWidget(
                      controller: _searchController,
                      hint: getTranslated('search_by_customer_name', context),
                      prefix: Images.iconsSearch,
                      iconPressed: () => FocusScope.of(context).unfocus(),
                      onChanged: (String wanted) => setState(() => _wanted = wanted.trim().toLowerCase()),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(getTranslated('your_hold_orders', context)!,
                      style: robotoRegular.copyWith(fontSize: 14, color: LavkooPalette.of(context).mutedText),
                    ),
                  ),
                  for(int index = 0; index < held.length; index++)
                    if((held[index].customerName ?? '').toLowerCase().contains(_wanted))
                      HoldOrderItemWidget(customerCard: held[index], index: index),
                ]),
        );
      },
    );
  }
}
