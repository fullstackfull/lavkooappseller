import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_list_view_widget.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// All delivery men of the shop, found by their name.
class DeliveryManListScreen extends StatefulWidget {
  const DeliveryManListScreen({super.key});

  @override
  State<DeliveryManListScreen> createState() => _DeliveryManListScreenState();
}

class _DeliveryManListScreenState extends State<DeliveryManListScreen> {
  final TextEditingController searchController = TextEditingController();
  final DebounceHelper debounceHelper = DebounceHelper(milliseconds: 500);
  late final DeliveryManController _riders =
      context.read<DeliveryManController>();
  String _searched = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _riders.deliveryManListURI(1, '', isUpdate: true);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _search(String value) => debounceHelper.run(() {
        if (!mounted || value.trim() == _searched) return;
        setState(() => _searched = value.trim());
        _riders.deliveryManListURI(1, _searched, isUpdate: true);
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('delivery_man_list', context)),
        body: Column(children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: CustomSearchFieldWidget(
              controller: searchController,
              hint: getTranslated('search', context),
              prefix: Images.iconsSearch,
              iconPressed: () => _search(searchController.text),
              onSubmit: _search,
              onChanged: _search,
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _riders.deliveryManListURI(1, _searched),
              child: DeliveryManListViewWidget(searched: _searched),
            ),
          ),
        ]),
        bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
          FilledButton.icon(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const AddNewDeliveryManScreen())),
            icon: const Icon(Icons.person_add_alt_rounded, size: 20),
            label: Text(getTranslated('add_new_delivery_man', context)!),
          ),
        ]),
      );
}
