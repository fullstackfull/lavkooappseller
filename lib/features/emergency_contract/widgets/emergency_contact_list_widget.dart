import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';

import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/widgets/emergency_contact_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class EmergencyContactListViewWidget extends StatelessWidget {
  const EmergencyContactListViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<EmergencyContactController>(builder: (context, contacts, _) {
      final shown = contacts.isSearchActive ? contacts.contactSearchList : contacts.contactList;

      if (contacts.isLoading) {
        return const SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          child: LavkooBonesWidget(height: 92, count: 6, padding: EdgeInsets.fromLTRB(16, 4, 16, 16)),
        );
      }
      if (shown.isEmpty) {
        return LavkooEmptyWidget(
          scene: contacts.isSearchActive ? LavkooScene.searchNone : LavkooScene.bell,
          title: getTranslated(contacts.isSearchActive ? 'no_contact_matches' : 'no_contact_yet', context)!,
          note: contacts.isSearchActive ? null : getTranslated('no_contact_yet_note', context),
        );
      }

      return ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: shown.length,
        itemBuilder: (_, int index) =>
            EmergencyContactCardWidget(contactList: shown[index], index: index).animateListEntrance(index),
      );
    });
  }
}
