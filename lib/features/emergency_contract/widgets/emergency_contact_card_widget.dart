import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/models/emergency_contact_model.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/widgets/add_emergency_contact_widget.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Somebody a delivery man may call: a large key that calls at one touch, his name and number, and
/// whether delivery men see him.
class EmergencyContactCardWidget extends StatelessWidget {
  const EmergencyContactCardWidget({super.key, this.contactList, this.index});

  final ContactList? contactList;
  final int? index;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final EmergencyContactController contacts =
        context.read<EmergencyContactController>();
    final ContactList contact = contactList!;
    final bool isShown = contact.status == 1;

    return Column(children: <Widget>[
      Row(children: <Widget>[
        LavkooRoundButtonWidget(
          icon: Icons.call_rounded,
          size: 62,
          look: isShown ? LavkooRoundLook.lamp : LavkooRoundLook.quiet,
          label: '${getTranslated('call', context)} ${contact.name ?? ''}',
          onTap: () => openOutside(context, 'tel:${contact.phone ?? ''}'),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: <Widget>[
              LavkooNameText(contact.name ?? '',
                  maxLines: 2,
                  style: LavkooType.title
                      .copyWith(fontSize: 18, color: palette.text)),
              Text(contact.phone ?? '',
                  textDirection: TextDirection.ltr,
                  style: LavkooType.figure(17,
                      weight: 400, color: palette.secondText)),
            ],
          ),
        ),
        LavkooMoreWidget(actions: <LavkooAction>[
          LavkooAction(
            icon: Icons.edit_outlined,
            name: getTranslated('edit', context)!,
            onTap: () => AddEmergencyContactWidget.show(context,
                index: index, contactList: contact),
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
      const SizedBox(height: 6),
      MergeSemantics(
        child: Row(children: <Widget>[
          const SizedBox(width: 76),
          Expanded(
            child: Text(
                getTranslated(
                    isShown
                        ? 'shown_to_delivery_men'
                        : 'hidden_from_delivery_men',
                    context)!,
                style: LavkooType.note.copyWith(
                    color: isShown ? palette.text : palette.mutedText)),
          ),
          LavkooSwitchWidget(
            isOn: isShown,
            onTurn: (bool isOn) => contacts.statusOnOffEmergencyContact(
                context, contact, isOn ? 1 : 0),
          ),
        ]),
      ),
    ]);
  }
}
