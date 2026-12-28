import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_list_view_widget.dart';
import 'package:syriacosmeticsmanger/helper/debounce_helper.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManListScreen extends StatefulWidget {
  const DeliveryManListScreen({super.key});

  @override
  State<DeliveryManListScreen> createState() => _DeliveryManListScreenState();
}

class _DeliveryManListScreenState extends State<DeliveryManListScreen> {
  final TextEditingController searchController = TextEditingController();
  final DebounceHelper debounceHelper = DebounceHelper(milliseconds: 500);

  @override
  void initState() {
    Provider.of<DeliveryManController>(context, listen: false).deliveryManListURI(1, '');
    super.initState();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _search(String value) => debounceHelper.run(() {
        if (mounted) {
          Provider.of<DeliveryManController>(context, listen: false).deliveryManListURI(1, value, isUpdate: true);
        }
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('delivery_man_list', context)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
            onRefresh: () async {
              searchController.clear();
              await Provider.of<DeliveryManController>(context, listen: false).deliveryManListURI(1, '');
            },
            child: const DeliveryManListViewWidget(),
          ),
        ),
      ]),
      bottomNavigationBar: LavkooBottomBarWidget(children: [
        FilledButton.icon(
          onPressed: () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddNewDeliveryManScreen())),
          icon: const Icon(Icons.person_add_alt_rounded, size: 20),
          label: Text(getTranslated('add_new_delivery_man', context)!),
        ),
      ]),
    );
  }
}
