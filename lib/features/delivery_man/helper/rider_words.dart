import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';

/// What is said of a delivery man wherever he stands.
extension RiderWords on DeliveryMan {
  String get fullName => riderName(fName, lName);

  String get fullPhone => riderPhone(countryCode, phone);

  /// How he was judged, or nothing while nobody has.
  double? get stars => double.tryParse('${rating?.firstOrNull?.average}');

  /// Every order he was ever given.
  int get ordersGiven => orders?.firstOrNull?.count ?? 0;

  bool get isWorkingNow => isOnline == 1;
}

String riderName(String? first, String? last) =>
    '${first ?? ''} ${last ?? ''}'.trim();

/// The number one calls. The server keeps the code of its country beside it, with or without its plus.
String riderPhone(String? countryCode, String? phone) {
  final String number = phone?.trim() ?? '';
  final String code = (countryCode ?? '').replaceAll('+', '').trim();

  return number.isEmpty || number.startsWith('+') || code.isEmpty
      ? number
      : '+$code$number';
}
