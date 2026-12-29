import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';

/// The fields of the form of a delivery man, in the order they stand.
enum RiderField {
  picture,
  firstName,
  lastName,
  phone,
  email,
  identityType,
  identityNumber,
  identityPicture,
  password,
  confirmedPassword
}

/// What is still missing or wrong of who he is, each with the word that says it.
Map<RiderField, String> faultsOfThePerson(DeliveryManController riders,
    {required bool isNew}) {
  final String email = riders.emailController.text.trim();
  final String phone = riders.phoneController.text.trim();

  return <RiderField, String>{
    if (isNew && riders.profileImage == null)
      RiderField.picture: 'profile_image_is_required',
    if (riders.firstNameController.text.trim().isEmpty)
      RiderField.firstName: 'first_name_is_required',
    if (riders.lastNameController.text.trim().isEmpty)
      RiderField.lastName: 'last_name_is_required',
    if (phone.isEmpty)
      RiderField.phone: 'phone_is_required'
    else if (phone.length < 8)
      RiderField.phone: 'phone_number_is_not_valid',
    if (email.isEmpty)
      RiderField.email: 'email_is_required'
    else if (EmailChecker.isNotValid(email))
      RiderField.email: 'email_is_ot_valid',
    if (riders.identityType == null)
      RiderField.identityType: 'select_identity_type',
    if (riders.identityNumber.text.trim().isEmpty)
      RiderField.identityNumber: 'identity_number_is_required',
    if (isNew && riders.identityImages.isEmpty)
      RiderField.identityPicture: 'identity_image_is_required',
  };
}

/// What is still missing or wrong of his way into the app. Whoever has a password keeps it by leaving
/// both fields empty.
Map<RiderField, String> faultsOfTheSignIn(DeliveryManController riders,
    {required bool isNew, required bool isStrong}) {
  final String password = riders.passwordController.text.trim();
  final String confirmed = riders.confirmPasswordController.text.trim();

  return <RiderField, String>{
    if (isNew && password.isEmpty)
      RiderField.password: 'password_is_required'
    else if (isNew && password.length < 8)
      RiderField.password: 'password_minimum_length_is_6'
    else if (password.isNotEmpty && !isStrong)
      RiderField.password: 'enter_valid_password',
    if (isNew && confirmed.isEmpty)
      RiderField.confirmedPassword: 'confirm_password_is_required'
    else if (password != confirmed)
      RiderField.confirmedPassword: 'password_is_mismatch',
  };
}
