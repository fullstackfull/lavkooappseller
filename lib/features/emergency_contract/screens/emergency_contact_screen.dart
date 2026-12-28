import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/widgets/add_emergency_contact_widget.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/widgets/emergency_contact_list_widget.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class EmergencyContactScreen extends StatefulWidget {
  const EmergencyContactScreen({super.key});

  @override
  State<EmergencyContactScreen> createState() => _EmergencyContactScreenState();
}

class _EmergencyContactScreenState extends State<EmergencyContactScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    final EmergencyContactController contacts = Provider.of<EmergencyContactController>(context, listen: false);
    contacts.toggleIsSearchActive(false, isUpdate: false);
    contacts.getEmergencyContactList();
    super.initState();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _search(EmergencyContactController contacts) {
    if (searchController.text.trim().isEmpty) {
      contacts.toggleIsSearchActive(false);
    } else {
      contacts.toggleIsSearchActive(true);
      contacts.getEmergencyContactListSearch(searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EmergencyContactController>(builder: (context, contacts, _) {
      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('emergency_contact', context)),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              Expanded(
                child: CustomSearchFieldWidget(
                  controller: searchController,
                  hint: getTranslated('search', context),
                  prefix: Images.iconsSearch,
                  iconPressed: () => _search(contacts),
                  onSubmit: (_) => _search(contacts),
                  onChanged: (String value) {
                    if (value.isEmpty && contacts.isSearchActive) contacts.toggleIsSearchActive(false);
                  },
                ),
              ),
              if (contacts.isSearchActive)
                IconButton(
                  tooltip: getTranslated('clear', context),
                  onPressed: () {
                    searchController.clear();
                    contacts.toggleIsSearchActive(false);
                  },
                  icon: Icon(Icons.close_rounded, color: LavkooPalette.of(context).mutedText),
                ),
            ]),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: contacts.getEmergencyContactList,
              child: const EmergencyContactListViewWidget(),
            ),
          ),
        ]),
        bottomNavigationBar: LavkooBottomBarWidget(children: [
          FilledButton.icon(
            onPressed: () => AddEmergencyContactWidget.show(context),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(getTranslated('add_contact', context)!),
          ),
        ]),
      );
    });
  }
}
