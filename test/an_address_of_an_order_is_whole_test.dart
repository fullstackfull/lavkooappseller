import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/features/order/screens/edit_address_screen.dart';

void main() {
  String? missing(
          {String address = 'Road 12',
          String name = 'Maha',
          String number = '530002503'}) =>
      EditAddressScreen.whatIsMissing(
          address: address, name: name, number: number);

  test(
      'an address without a street, a name or a number that can be called is not written',
      () {
    expect(missing(), isNull);
    expect(missing(address: ' '), 'address_is_required');
    expect(missing(name: ''), 'enter_contact_person_name');
    expect(missing(number: ''), 'phone_is_required');
    expect(missing(number: '12'), 'phone_number_is_not_valid');
  });
}
