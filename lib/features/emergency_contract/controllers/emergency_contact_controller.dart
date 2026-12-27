import 'package:flutter/cupertino.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/models/emergency_contact_model.dart';
import 'package:syriacosmeticsmanger/features/emergency_contract/domain/services/emergency_contruct_service_interface.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

class EmergencyContactController extends ChangeNotifier {
  final EmergencyServiceInterface emergencyServiceInterface;
  EmergencyContactController({required this.emergencyServiceInterface});


  bool _isLoading = false;
  bool get isLoading => _isLoading;
  List<ContactList> _contactList =[];
  List<ContactList> get contactList => _contactList;
  List<ContactList> _contactSearchList =[];
  List<ContactList> get contactSearchList => _contactSearchList;
  late EmergencyContactModel _emergencyContactModel;
  late EmergencyContactModel _emergencyContactSearchModel;

  String _searched = '';
  bool _isSearchActive = false;
  bool get isSearchActive => _isSearchActive;

  /// The code of the number in the open form, which the form sets from its contact, or from the shop's country.
  String? _countryDialCode;
  String? get countryDialCode => _countryDialCode;

  void setCountryDialCode(String? dialCode) => _countryDialCode = dialCode;




  Future<void> getEmergencyContactList() async {

    _isLoading = true;
    _emergencyContactModel = await emergencyServiceInterface.getEmergencyContactList('');
    _contactList = [];
    _contactList.addAll(_emergencyContactModel.contactList!);
    _isLoading = false;
    notifyListeners();
  }

  /// Both lists again after a contact changed: the page shows the one that was searched for while a search is on.
  Future<void> _getWhatIsShown() async {
    await getEmergencyContactList();
    if (_isSearchActive) {
      await getEmergencyContactListSearch(_searched);
    }
  }



  Future<void> getEmergencyContactListSearch(String key) async {
    _searched = key;
    _isLoading = true;
    notifyListeners();
    _emergencyContactSearchModel = await emergencyServiceInterface.getEmergencyContactListSearch(key);
    _contactSearchList = [];
    _contactSearchList.addAll(_emergencyContactSearchModel.contactList!);
    _isLoading = false;
    notifyListeners();
  }



  Future<void> statusOnOffEmergencyContact(BuildContext context, ContactList contact, int status) async {

     ResponseModel responseModel = await emergencyServiceInterface.statusOnOffEmergencyContact(contact.id, status);
     if(responseModel.isSuccess){
       for (final ContactList one in <ContactList>[..._contactList, ..._contactSearchList]) {
         if (one.id == contact.id) {
           one.status = status;
         }
       }
     }
    _isLoading = false;
    notifyListeners();
  }


  Future<void> deleteEmergencyContact(BuildContext context, int? id) async {

    ResponseModel responseModel = await emergencyServiceInterface.deleteEmergencyContact(id);
    if(responseModel.isSuccess){
      _getWhatIsShown();
    }
    notifyListeners();
  }

  Future<void> addNewEmergencyContact(BuildContext context, String name, String phone,int? id, {bool isUpdate = false}) async {
    _isLoading = true;
    notifyListeners();
    ResponseModel responseModel = await emergencyServiceInterface.addNewEmergencyContact(name, phone,id, isUpdate: isUpdate);
    if(responseModel.isSuccess){
      _getWhatIsShown();
      Navigator.pop(Get.context!);
    }
    _isLoading = false;
    notifyListeners();
  }

  void toggleIsSearchActive(bool isActive, {bool isUpdate = true}) {
    _isSearchActive = isActive;
    if(isUpdate){
      notifyListeners();
    }
  }

}