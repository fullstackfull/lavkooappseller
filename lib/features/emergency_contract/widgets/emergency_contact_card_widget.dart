import 'dart:io';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/models/emergency_contact_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';

import 'package:syriacosmeticsmanger/features/emergency_contract/widgets/add_emergency_contact_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Somebody a delivery man may call: the number to press, and whether he is shown it.
class EmergencyContactCardWidget extends StatelessWidget {
  final ContactList? contactList;
  final int? index;
  const EmergencyContactCardWidget({super.key, this.contactList, this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final EmergencyContactController contacts = Provider.of<EmergencyContactController>(context, listen: false);
    final ContactList contact = contactList!;
    final bool isShown = contact.status == 1;

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(contact.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
              Text(contact.phone ?? '', textDirection: TextDirection.ltr,
                  style: robotoRegular.copyWith(fontSize: 14, height: 1.6, color: palette.mutedText)),
            ]),
          ),
          LavkooIconButtonWidget(
            icon: Icons.call_rounded,
            label: '${getTranslated('call', context)} ${contact.name ?? ''}',
            onTap: () => _launchUrl(Platform.isIOS ? 'tel://${contact.phone!}' : 'tel:${contact.phone!}'),
          ),
          LavkooMoreWidget(actions: [
            LavkooAction(
              icon: Icons.edit_outlined,
              name: getTranslated('edit', context)!,
              onTap: () => AddEmergencyContactWidget.show(context, index: index, contactList: contact),
            ),
            LavkooAction(
              icon: Icons.delete_outline_rounded,
              name: getTranslated('delete', context)!,
              isDanger: true,
              onTap: () => LavkooAskWidget.show(
                context,
                title: contact.name ?? '',
                note: getTranslated('delete_contact_note', context)!,
                action: getTranslated('delete', context)!,
                onYes: () => contacts.deleteEmergencyContact(context, contact.id),
              ),
            ),
          ]),
        ]),
        const Divider(height: 14, endIndent: 12),
        Row(children: [
          Expanded(
            child: Text(getTranslated(isShown ? 'shown_to_delivery_men' : 'hidden_from_delivery_men', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5, color: isShown ? palette.success : palette.mutedText)),
          ),
          Switch(
            value: isShown,
            onChanged: (bool value) =>
                contacts.statusOnOffEmergencyContact(context, contact.id, value ? 1 : 0, index),
          ),
          const SizedBox(width: 8),
        ]),
      ]),
    );
  }
}

Future<void> _launchUrl(String url) async {
  if (!await launchUrl(Uri.parse(url))) {
    throw Exception('Could not launch $url');
  }
}
