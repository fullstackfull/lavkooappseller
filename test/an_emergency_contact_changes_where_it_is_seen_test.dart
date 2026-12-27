import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/controllers/emergency_contact_controller.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/models/emergency_contact_model.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/services/emergency_contruct_service_interface.dart';

class _Contacts implements EmergencyServiceInterface {
  final List<ContactList> kept = <ContactList>[
    ContactList(id: 1, name: 'Day desk', phone: '+9661', status: 1),
    ContactList(id: 2, name: 'Night desk', phone: '+9662', status: 1),
  ];

  List<ContactList> _named(String part) => <ContactList>[
        for (final ContactList one in kept)
          if (one.name!.contains(part))
            ContactList(
                id: one.id,
                name: one.name,
                phone: one.phone,
                status: one.status),
      ];

  @override
  Future<dynamic> getEmergencyContactList(String? key) async =>
      EmergencyContactModel(contactList: _named(''));

  @override
  Future<dynamic> getEmergencyContactListSearch(String? key) async =>
      EmergencyContactModel(contactList: _named(key!));

  @override
  Future<dynamic> addNewEmergencyContact(String name, String phone, int? id,
      {bool isUpdate = false}) async {
    kept.firstWhere((ContactList one) => one.id == id).name = name;
    return ResponseModel(true, '');
  }

  @override
  Future<dynamic> deleteEmergencyContact(int? id) async {
    kept.removeWhere((ContactList one) => one.id == id);
    return ResponseModel(true, '');
  }

  @override
  Future<dynamic> statusOnOffEmergencyContact(int? id, int status) async =>
      ResponseModel(true, '');
}

void main() {
  testWidgets(
      'what is done to a contact that was searched for is done to that contact, and is seen at once',
      (WidgetTester tester) async {
    await tester.pumpWidget(
        MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()));
    final BuildContext context = tester.element(find.byType(SizedBox).first);
    final EmergencyContactController contacts =
        EmergencyContactController(emergencyServiceInterface: _Contacts());
    await contacts.getEmergencyContactList();
    contacts.toggleIsSearchActive(true);
    await contacts.getEmergencyContactListSearch('Night');

    await contacts.statusOnOffEmergencyContact(
        context, contacts.contactSearchList.single, 0);
    expect(contacts.contactSearchList.single.status, 0);
    expect(
        contacts.contactList.map((ContactList one) => one.status), <int>[1, 0]);

    navigatorKey.currentState!
        .push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
    await contacts.addNewEmergencyContact(context, 'Night desk 2', '+9662', 2,
        isUpdate: true);
    await tester.pumpAndSettle();
    expect(contacts.contactSearchList.single.name, 'Night desk 2');

    await contacts.deleteEmergencyContact(context, 2);
    await tester.pumpAndSettle();
    expect(contacts.contactSearchList, isEmpty);
    expect(contacts.contactList.single.name, 'Day desk');
  });
}
